import ast
import math

class PythonToVerilogFSM(ast.NodeVisitor):
    def __init__(self, func_name, width=32, frac=16):
        self.func_name = func_name
        self.width = width
        self.frac = frac
        
        self.inputs = []
        self.outputs = []
        self.regs = set()
        self.internal_regs_map = {} # Map input args to internal regs (e.g. a -> r_a)
        
        self.states = ["IDLE", "DONE"]
        self.current_state_idx = 0 
        self.state_logic = {} 
        
        self.modules = [] 
        self.module_counter = 0
        self.temp_counter = 0
        self.has_loops = False
        
    def add_state(self, base_name="STATE"):
        name = f"{base_name}_{len(self.states)}"
        self.states.insert(len(self.states)-1, name) 
        self.state_logic[name] = []
        return name

    def emit(self, state, code):
        if state not in self.state_logic:
            self.state_logic[state] = []
        self.state_logic[state].append(code)
        
    def force_next_state(self):
        """Creates a new state to ensure sequential execution of logic."""
        next_state = self.add_state("STEP")
        self.emit(self.current_state, f"state <= {next_state};")
        self.current_state = next_state

    def get_temp_reg(self):
        name = f"t_{self.temp_counter}"
        self.temp_counter += 1
        self.regs.add(name)
        return name

    def is_complex_math(self, node):
        """Check if expression requires a hardware module (Mult/Div/Sqrt)."""
        if isinstance(node, ast.BinOp) and isinstance(node.op, (ast.Mult, ast.Div)):
            return True
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id == 'sqrt':
            return True
        return False

    def decompose_expr(self, node, setup_stmts):
        """
        Recursively decomposes an expression.
        If a node is a complex operation (Mult/Div/Sqrt), creates a temporary variable,
        adds an assignment to setup_stmts, and returns the temp variable node.
        Otherwise, returns a new node with decomposed children.
        """
        if self.is_complex_math(node):
            # Create temp var
            tmp = self.get_temp_reg()
            # Decompose operands first
            new_node = self.decompose_recursive(node, setup_stmts)
            # Add assignment: tmp = new_node
            assign = ast.Assign(targets=[ast.Name(id=tmp, ctx=ast.Store())], value=new_node)
            setup_stmts.append(assign)
            return ast.Name(id=tmp, ctx=ast.Load())
        else:
            return self.decompose_recursive(node, setup_stmts)

    def decompose_recursive(self, node, setup_stmts):
        """Helper to recurse through AST nodes."""
        if isinstance(node, ast.BinOp):
            left = self.decompose_expr(node.left, setup_stmts)
            right = self.decompose_expr(node.right, setup_stmts)
            return ast.BinOp(left=left, op=node.op, right=right)
        elif isinstance(node, ast.UnaryOp):
            operand = self.decompose_expr(node.operand, setup_stmts)
            return ast.UnaryOp(op=node.op, operand=operand)
        elif isinstance(node, ast.Call):
            args = [self.decompose_expr(arg, setup_stmts) for arg in node.args]
            return ast.Call(func=node.func, args=args, keywords=node.keywords)
        elif isinstance(node, ast.Compare):
            left = self.decompose_expr(node.left, setup_stmts)
            comparators = [self.decompose_expr(c, setup_stmts) for c in node.comparators]
            return ast.Compare(left=left, ops=node.ops, comparators=comparators)
        # Base cases: Name, Constant return as is
        return node

    def visit_FunctionDef(self, node):
        self.func_name = node.name
        
        # Map inputs to internal registers to allow modification
        for arg in node.args.args:
            self.inputs.append(arg.arg)
            internal_name = f"r_{arg.arg}"
            self.internal_regs_map[arg.arg] = internal_name
            self.regs.add(internal_name)

        capture_state = self.add_state("CAPTURE")
        exec_state = self.add_state("EXEC_START")
        
        # IDLE State Logic - Changed control signals to ap_* to avoid collision with 'start' var
        self.emit("IDLE", "ap_busy <= 0;")
        self.emit("IDLE", "ap_done <= 0;")
        self.emit("IDLE", f"if (ap_start) begin ap_busy <= 1; state <= {capture_state}; end")
        
        # CAPTURE State Logic (Latch inputs safely)
        for inp in self.inputs:
            self.emit(capture_state, f"{self.internal_regs_map[inp]} <= {inp};")
        self.emit(capture_state, f"state <= {exec_state};")
        
        self.current_state = exec_state
        
        for stmt in node.body:
            self.visit(stmt)
            
        self.emit(self.current_state, "state <= DONE;")
        self.emit("DONE", "ap_done <= 1; ap_busy <= 0; state <= IDLE;")

    def visit_Assign(self, node):
        target = node.targets[0].id
        target = self.internal_regs_map.get(target, target)
        self.regs.add(target)
        
        # Detect complex math at top level to prevent recursion loop
        if self.is_complex_math(node.value):
            setup_stmts = []
            # Decompose operands but NOT the top-level operation to avoid infinite loop
            new_value = self.decompose_recursive(node.value, setup_stmts)
            
            for stmt in setup_stmts:
                self.visit(stmt)
                
            self.handle_complex_math(target, new_value)
        else:
            setup_stmts = []
            simple_value = self.decompose_expr(node.value, setup_stmts)
            
            for stmt in setup_stmts:
                self.visit(stmt)
                
            expr = self.parse_expr(simple_value)
            self.emit(self.current_state, f"{target} <= {expr};")
            
        # Force a state transition for sequential consistency
        self.force_next_state()

    def visit_AugAssign(self, node):
        target = node.target.id
        target_reg = self.internal_regs_map.get(target, target)
        
        # Expand AugAssign to Assign: target = target op value
        dummy_val = ast.BinOp(left=ast.Name(id=target_reg, ctx=ast.Load()), op=node.op, right=node.value)
        
        if self.is_complex_math(dummy_val):
             setup_stmts = []
             new_val = self.decompose_recursive(dummy_val, setup_stmts)
             for stmt in setup_stmts: self.visit(stmt)
             self.handle_complex_math(target_reg, new_val)
        else:
            setup_stmts = []
            simple_value = self.decompose_expr(dummy_val, setup_stmts)
            
            for stmt in setup_stmts:
                self.visit(stmt)
                
            expr = self.parse_expr(simple_value)
            self.emit(self.current_state, f"{target_reg} <= {expr};")
        
        self.force_next_state()

    def visit_Return(self, node):
        if isinstance(node.value, ast.Tuple):
            for i, elt in enumerate(node.value.elts):
                out_name = f"res_{i}"
                if out_name not in self.outputs: self.outputs.append(out_name)
                
                setup_stmts = []
                simple_elt = self.decompose_expr(elt, setup_stmts)
                
                for stmt in setup_stmts:
                    self.visit(stmt)
                    
                if self.is_complex_math(simple_elt):
                    temp = self.get_temp_reg()
                    self.handle_complex_math(temp, simple_elt)
                    self.emit(self.current_state, f"{out_name} <= {temp};")
                else:
                    expr = self.parse_expr(simple_elt)
                    self.emit(self.current_state, f"{out_name} <= {expr};")
        elif node.value:
            out_name = "res"
            if out_name not in self.outputs: self.outputs.append(out_name)
            
            setup_stmts = []
            simple_val = self.decompose_expr(node.value, setup_stmts)
            
            for stmt in setup_stmts:
                self.visit(stmt)
                
            if self.is_complex_math(simple_val):
                temp = self.get_temp_reg()
                self.handle_complex_math(temp, simple_val)
                self.emit(self.current_state, f"{out_name} <= {temp};")
            else:
                expr = self.parse_expr(simple_val)
                self.emit(self.current_state, f"{out_name} <= {expr};")

        self.emit(self.current_state, "state <= DONE;")

    def visit_While(self, node):
        """Support for while loops."""
        self.has_loops = True
        head_state = self.add_state("WHILE_HEAD")
        body_state = self.add_state("WHILE_BODY")
        exit_state = self.add_state("WHILE_EXIT")
        
        # Transition from current state to HEAD
        self.emit(self.current_state, f"state <= {head_state};")
        
        # HEAD: Evaluate condition
        self.current_state = head_state
        
        setup_stmts = []
        simple_test = self.decompose_expr(node.test, setup_stmts)
        # Execute any complex math required for the condition in the HEAD state logic sequence
        for stmt in setup_stmts:
            self.visit(stmt)
        
        cond = self.parse_expr(simple_test)
        self.emit(self.current_state, f"if ({cond}) state <= {body_state};")
        self.emit(self.current_state, f"else state <= {exit_state};")
        
        # BODY: Execute statements
        self.current_state = body_state
        for stmt in node.body:
            self.visit(stmt)
            
        # Logic inside body might have changed state (e.g. nested if), 
        # so we emit the loop-back on the *resulting* current state
        # Check if body terminated (return), if not, jump back to HEAD
        current_logic = self.state_logic.get(self.current_state, [])
        has_done = any("state <= DONE" in line for line in current_logic)
        
        if not has_done:
            self.emit(self.current_state, f"state <= {head_state};")
        
        # CONTINUE logic
        self.current_state = exit_state

    def visit_For(self, node):
        """Support for 'for i in range(start, stop, step)' loops."""
        self.has_loops = True
        if not isinstance(node.iter, ast.Call) or node.iter.func.id != 'range':
            raise NotImplementedError("Only 'for i in range(...)' loops are supported.")
            
        target_var = node.target.id
        target_reg = self.internal_regs_map.get(target_var, target_var)
        self.regs.add(target_reg)
        
        args = node.iter.args
        start_node = ast.Constant(value=0)
        step_node = ast.Constant(value=1)
        
        if len(args) == 1:
            stop_node = args[0]
        elif len(args) == 2:
            start_node = args[0]
            stop_node = args[1]
        elif len(args) == 3:
            start_node = args[0]
            stop_node = args[1]
            step_node = args[2]
        else:
            raise ValueError("Invalid range arguments")

        # 1. Initialization (assign start to target)
        setup_stmts = []
        simple_start = self.decompose_expr(start_node, setup_stmts)
        for stmt in setup_stmts: self.visit(stmt)
        start_val = self.parse_expr(simple_start)
        self.emit(self.current_state, f"{target_reg} <= {start_val};")
        
        head_state = self.add_state("FOR_HEAD")
        body_state = self.add_state("FOR_BODY")
        incr_state = self.add_state("FOR_INCR")
        exit_state = self.add_state("FOR_EXIT")
        
        self.emit(self.current_state, f"state <= {head_state};")
        
        # 2. Condition Check
        self.current_state = head_state
        setup_stmts = []
        simple_stop = self.decompose_expr(stop_node, setup_stmts)
        for stmt in setup_stmts: self.visit(stmt)
        stop_val = self.parse_expr(simple_stop)
        
        # Assuming positive step for < check, standard Python range behavior
        self.emit(self.current_state, f"if ({target_reg} < {stop_val}) state <= {body_state};")
        self.emit(self.current_state, f"else state <= {exit_state};")
        
        # 3. Body
        self.current_state = body_state
        for stmt in node.body:
            self.visit(stmt)

        # Handle flow if body didn't return
        current_logic = self.state_logic.get(self.current_state, [])
        has_done = any("state <= DONE" in line for line in current_logic)
        if not has_done:
            self.emit(self.current_state, f"state <= {incr_state};")
            
        # 4. Increment
        self.current_state = incr_state
        setup_stmts = []
        simple_step = self.decompose_expr(step_node, setup_stmts)
        for stmt in setup_stmts: self.visit(stmt)
        step_val = self.parse_expr(simple_step)
        self.emit(self.current_state, f"{target_reg} <= {target_reg} + {step_val};")
        self.emit(self.current_state, f"state <= {head_state};")
        
        # 5. Exit
        self.current_state = exit_state

    def handle_complex_math(self, target, value):
        mod_type = ""
        mod_inst_name = f"math_unit_{self.module_counter}"
        self.module_counter += 1
        
        op_ports = {}
        
        if isinstance(value, ast.Call): # Sqrt
            mod_type = "fixed_point_sqrt"
            in_a = self.parse_expr(value.args[0])
            op_ports = {
                "clk": "clk", "reset_n": "reset_n",
                "valid_in": f"{mod_inst_name}_start",
                "radicand": in_a,
                "root": f"{mod_inst_name}_res",
                "valid_out": f"{mod_inst_name}_done"
            }
        else: # Mult or Div
            in_a = self.parse_expr(value.left)
            in_b = self.parse_expr(value.right)
            if isinstance(value.op, ast.Mult):
                mod_type = "fixed_point_multiplier"
                op_ports = {
                    "clk": "clk", "reset_n": "reset_n",
                    "valid_in": f"{mod_inst_name}_start",
                    "multiplicand": in_a, "multiplier": in_b,
                    "product": f"{mod_inst_name}_res",
                    "valid_out": f"{mod_inst_name}_done"
                }
            elif isinstance(value.op, ast.Div):
                mod_type = "fixed_point_divider"
                op_ports = {
                    "clk": "clk", "reset_n": "reset_n",
                    "valid_in": f"{mod_inst_name}_start",
                    "dividend": in_a, "divisor": in_b,
                    "quotient": f"{mod_inst_name}_res",
                    "valid_out": f"{mod_inst_name}_done"
                }

        self.modules.append({"type": mod_type, "name": mod_inst_name, "ports": op_ports})

        self.emit(self.current_state, f"{mod_inst_name}_start <= 1;")
        wait_state = self.add_state("WAIT_OP")
        self.emit(self.current_state, f"state <= {wait_state};")
        self.current_state = wait_state
        
        self.emit(self.current_state, f"{mod_inst_name}_start <= 0;")
        self.emit(self.current_state, f"if ({mod_inst_name}_done) begin")
        self.emit(self.current_state, f"    {target} <= {mod_inst_name}_res;")
        next_state = self.add_state("NEXT")
        self.emit(self.current_state, f"    state <= {next_state};")
        self.emit(self.current_state, "end")
        self.current_state = next_state

    def visit_If(self, node):
        setup_stmts = []
        simple_test = self.decompose_expr(node.test, setup_stmts)
        
        for stmt in setup_stmts:
            self.visit(stmt)
            
        cond = self.parse_expr(simple_test)
        if_true_start = self.add_state("IF_TRUE")
        if_false_start = self.add_state("IF_FALSE") if node.orelse else None
        join_state = self.add_state("IF_JOIN")
        
        self.emit(self.current_state, f"if ({cond}) state <= {if_true_start};")
        if node.orelse:
            self.emit(self.current_state, f"else state <= {if_false_start};")
        else:
            self.emit(self.current_state, f"else state <= {join_state};")
            
        # True Branch
        self.current_state = if_true_start
        for stmt in node.body:
            self.visit(stmt)
            
        # Check if branch terminated (e.g. Return), don't overwrite state if so
        current_logic = self.state_logic.get(self.current_state, [])
        has_done = any("state <= DONE" in line for line in current_logic)
        
        if not has_done:
            self.emit(self.current_state, f"state <= {join_state};")
        
        # False Branch
        if node.orelse:
            self.current_state = if_false_start
            for stmt in node.orelse:
                self.visit(stmt)
            
            current_logic = self.state_logic.get(self.current_state, [])
            has_done = any("state <= DONE" in line for line in current_logic)
            
            if not has_done:
                self.emit(self.current_state, f"state <= {join_state};")
            
        self.current_state = join_state

    def parse_expr(self, node, scale_const=True):
        if isinstance(node, ast.Name):
            return self.internal_regs_map.get(node.id, node.id)
        
        elif isinstance(node, ast.Constant): 
             if scale_const and isinstance(node.value, (int, float)):
                 return str(int(node.value * (1 << self.frac)))
             return str(int(node.value))
             
        elif isinstance(node, ast.BinOp):
            is_shift = isinstance(node.op, (ast.LShift, ast.RShift))
            left = self.parse_expr(node.left)
            right = self.parse_expr(node.right, scale_const=not is_shift)
            op = self.map_op(node.op)
            return f"({left} {op} {right})"
            
        elif isinstance(node, ast.Compare):
            left = self.parse_expr(node.left)
            right = self.parse_expr(node.comparators[0])
            op = self.map_cmp_op(node.ops[0])
            return f"({left} {op} {right})"
            
        elif isinstance(node, ast.UnaryOp) and isinstance(node.op, ast.USub):
             return f"-{self.parse_expr(node.operand, scale_const=scale_const)}"
             
        return "0"

    def map_op(self, op):
        if isinstance(op, ast.Add): return "+"
        if isinstance(op, ast.Sub): return "-"
        if isinstance(op, ast.BitAnd): return "&"
        if isinstance(op, ast.BitOr): return "|"
        if isinstance(op, ast.BitXor): return "^"
        if isinstance(op, ast.LShift): return "<<<" 
        if isinstance(op, ast.RShift): return ">>>" 
        return "+"

    def map_cmp_op(self, op):
        if isinstance(op, ast.Eq): return "=="
        if isinstance(op, ast.NotEq): return "!="
        if isinstance(op, ast.Lt): return "<"
        if isinstance(op, ast.LtE): return "<="
        if isinstance(op, ast.Gt): return ">"
        if isinstance(op, ast.GtE): return ">="
        return "=="

    def get_primitive_stats(self, mod_type):
        """Estimate resources and latency for primitives."""
        w = self.width
        f = self.frac
        
        regs = 0
        wires = 0 # Internal wires estimate
        latency = 0
        
        if "multiplier" in mod_type:
            # Regs: acc(2W), mcand(W), mplier(W), count(log2(W)), product(W), flags(3)
            regs = 2*w + 2*w + int(math.ceil(math.log2(w))) + 4
            # Wires: mcand_ext(2W), rounded(2W), misc
            wires = 4*w + 10
            latency = w
            
        elif "divider" in mod_type:
            # Regs: rem, shifted_divd, quot (W+F), divs(W), quotient(W), count, flags
            ext = w + f
            regs = 3*ext + 2*w + int(math.ceil(math.log2(ext))) + 6
            wires = 2*ext + 10
            latency = w + f
            
        elif "sqrt" in mod_type:
            # Regs: rem, root_acc, rad_shift (2W), root(W), count, flags
            ext = 2*w
            regs = 3*ext + w + int(math.ceil(math.log2(w))) + 5
            wires = 2*ext + 10
            latency = w
            
        return regs, wires, latency

    def get_verilog(self):
        module_name = self.func_name + "_vl"
        
        lines = []
        lines.append(f"`default_nettype none")
        lines.append(f"module {module_name} #(")
        lines.append(f"    parameter WIDTH = {self.width}, parameter FRAC_BITS = {self.frac}")
        lines.append(")(\n    input wire clk,\n    input wire reset_n,\n    input wire ap_start,\n    output reg ap_busy,\n    output reg ap_done,")
        
        for inp in self.inputs:
            lines.append(f"    input wire signed [WIDTH-1:0] {inp},")
            
        unique_outputs = []
        seen = set()
        for o in self.outputs:
            if o not in seen:
                unique_outputs.append(o)
                seen.add(o)
                
        for i, outp in enumerate(unique_outputs):
            comma = "," if i < len(unique_outputs)-1 else ""
            lines.append(f"    output reg signed [WIDTH-1:0] {outp}{comma}")
        lines.append(");")
        
        lines.append("\n    // Internal Registers")
        real_regs = [r for r in self.regs if r not in self.inputs and r not in self.outputs]
        for reg in real_regs:
            lines.append(f"    reg signed [WIDTH-1:0] {reg};")

        lines.append("\n    // State Machine")
        lines.append(f"    typedef enum logic [{max(4, (len(self.states)-1).bit_length())}-1:0] {{")
        lines.append("        " + ", ".join(self.states))
        lines.append("    } state_t;")
        lines.append("    state_t state;")

        lines.append("\n    // Sub-module Signals")
        for mod in self.modules:
            lines.append(f"    reg {mod['name']}_start; wire {mod['name']}_done;")
            lines.append(f"    wire signed [WIDTH-1:0] {mod['name']}_res;")

        lines.append("\n    // Module Instances")
        for mod in self.modules:
            lines.append(f"    {mod['type']} #(.WIDTH(WIDTH), .FRAC_BITS(FRAC_BITS)) {mod['name']} (")
            ports = [f".{k}({v})" for k,v in mod['ports'].items()]
            if "multiplier" in mod['type'] or "sqrt" in mod['type'] or "divider" in mod['type']:
                 ports.append(".overflow()")
            if "sqrt" in mod['type']: ports.append(".invalid()")
            if "divider" in mod['type']: ports.append(".div_by_zero()")
            lines.append("        " + ", ".join(ports))
            lines.append("    );")

        lines.append("\n    always @(posedge clk or negedge reset_n) begin")
        lines.append("        if (!reset_n) begin")
        lines.append("            state <= IDLE;")
        lines.append("            ap_busy <= 0;")
        lines.append("            ap_done <= 0;")
        for mod in self.modules:
            lines.append(f"            {mod['name']}_start <= 0;")
        for reg in real_regs:
            lines.append(f"            {reg} <= 0;")
        for outp in unique_outputs:
            lines.append(f"            {outp} <= 0;")
        lines.append("        end else begin")
        lines.append("            case (state)")
        
        for state in self.states:
            if state in self.state_logic:
                lines.append(f"                {state}: begin")
                for l in self.state_logic[state]:
                    lines.append(f"                    {l}")
                lines.append("                end")
                
        lines.append("            endcase")
        lines.append("        end")
        lines.append("    end")
        lines.append("endmodule")

        # --- Statistics Reporting ---
        state_bits = max(4, (len(self.states)-1).bit_length())
        
        # Base Registers
        reg_bits = (len(real_regs) * self.width) + \
                   (len(unique_outputs) * self.width) + \
                   state_bits + \
                   2 + \
                   len(self.modules)

        # Base Wires
        wire_bits = (len(self.inputs) * self.width) + \
                    3 + \
                    len(self.modules) + \
                    (len(self.modules) * self.width)

        # Latency
        if self.has_loops:
            latency_val = -1 # Unknown
        else:
            latency_val = len(self.states) - 1

        # Add Primitives Stats
        for mod in self.modules:
            p_regs, p_wires, p_lat = self.get_primitive_stats(mod['type'])
            reg_bits += p_regs
            wire_bits += p_wires
            if latency_val != -1:
                latency_val += p_lat

        if latency_val == -1:
            latency_str = "Unknown (Loops detected)"
        else:
            latency_str = f"{latency_val} cycles"

        stats_str = (
            f"--------------------------------------------------\n"
            f"Statistics for Module: {module_name}\n"
            f"  Registers: {reg_bits} bits\n"
            f"  Wires:     {wire_bits} bits\n"
            f"  Latency:   {latency_str}\n"
            f"--------------------------------------------------"
        )

        return "\n".join(lines), module_name, stats_str
