import ast
import logging

def parse_test_function(test_code, target_func_name):
    cases = []
    try:
        tree = ast.parse(test_code)
        test_func = None
        for node in tree.body:
            if isinstance(node, ast.FunctionDef) and node.name == "test":
                test_func = node
                break
        
        if not test_func: return []

        for stmt in test_func.body:
            if isinstance(stmt, ast.Assert) and isinstance(stmt.test, ast.Compare):
                left = stmt.test.left
                if isinstance(left, ast.Call) and isinstance(left.func, ast.Name) and left.func.id == target_func_name:
                    args = [ast.literal_eval(a) for a in left.args]
                    expected = ast.literal_eval(stmt.test.comparators[0])
                    msg = ast.literal_eval(stmt.msg) if stmt.msg else "Test Case"
                    cases.append((args, expected, msg))
    except Exception as e:
        logging.error(f"Error parsing test cases: {e}")
    return cases

def generate_tb_from_cases(func_name, module_name, args_names, test_cases, width=32, frac=16, timeout=10000):
    out_count = 1
    if test_cases and isinstance(test_cases[0][1], tuple):
        out_count = len(test_cases[0][1])
    
    out_names = [f"res_{i}" if out_count > 1 else "res" for i in range(out_count)]

    tb = []
    tb.append("`timescale 1ns/1ps")
    tb.append(f"module tb_{func_name};")
    tb.append(f"    parameter WIDTH={width}; parameter FRAC_BITS={frac};")
    tb.append("    reg clk, reset_n, ap_start; wire ap_busy, ap_done;")
    tb.append("    integer pass_count, fail_count;")
    
    for arg in args_names: tb.append(f"    reg signed [WIDTH-1:0] {arg};")
    for out in out_names: tb.append(f"    wire signed [WIDTH-1:0] {out};")
    
    tb.append("\n    // Real types for test stimulus")
    for arg in args_names: tb.append(f"    real r_{arg};")
    
    tb.append(f"    {module_name} dut (.clk(clk), .reset_n(reset_n), .ap_start(ap_start), .ap_busy(ap_busy), .ap_done(ap_done),")
    tb.append("        " + ", ".join([f".{a}({a})" for a in args_names]) + ",")
    tb.append("        " + ", ".join([f".{o}({o})" for o in out_names]))
    tb.append("    );")
    
    tb.append("    initial begin clk=0; forever #5 clk=~clk; end")
    
    # Safety Timeout
    tb.append(f"    initial begin #{timeout} $display(\"ERROR: Safety Timeout Reached\"); $finish; end")

    tb.append("    initial begin")
    tb.append(f"        $dumpfile(\"output/vcd/{func_name}.vcd\"); $dumpvars(0, tb_{func_name});")
    tb.append("        reset_n=0; ap_start=0; #20; reset_n=1; #20;")
    tb.append("        pass_count = 0; fail_count = 0;")
    
    tb.append(f"        $display(\"\\n==========================================================\");")
    tb.append(f"        $display(\"Running Testbench for {func_name} (Fixed Point {width}.{frac})\");")
    tb.append(f"        $display(\"==========================================================\\n\");")

    for args, expected, msg in test_cases:
        tb.append(f"        // Test: {msg}")
        tb.append(f"        $display(\"Test Case: {msg}\");")
        tb.append("        @(posedge clk);")
        
        for i, val in enumerate(args):
            tb.append(f"        r_{args_names[i]} = {val};")
            tb.append(f"        {args_names[i]} = to_fixed(r_{args_names[i]});")
        
        display_args = ", ".join([f"{a}=%0.4f" for a in args_names])
        display_vals = ", ".join([f"to_real({a})" for a in args_names])
        tb.append(f"        $display(\"  Inputs:   {display_args}\", {display_vals});")

        tb.append("        ap_start = 1;")
        tb.append("        @(posedge clk); ap_start = 0;")
        tb.append("        wait(ap_done);")
        tb.append("        #5;")
        
        expected_list = expected if isinstance(expected, tuple) else (expected,)
        all_pass_check = []
        
        for i, exp_val in enumerate(expected_list):
            out_net = out_names[i]
            tb.append(f"        $display(\"  Output {i}: Exp=%0.4f, Got=%0.4f\", {exp_val}, to_real({out_net}));")
            cond = f"(abs_real(to_real({out_net}) - {exp_val}) < 0.1)" 
            all_pass_check.append(cond)
            
        total_cond = " && ".join(all_pass_check)
        tb.append(f"        if ({total_cond}) begin")
        tb.append(f"            $display(\"  Result: [PASS]\\n\");")
        tb.append(f"            pass_count = pass_count + 1;")
        tb.append(f"        end else begin")
        tb.append(f"            $display(\"  Result: [FAIL]\\n\");")
        tb.append(f"            fail_count = fail_count + 1;")
        tb.append(f"        end")
        tb.append("        @(posedge clk);")
        tb.append("") # Blank line for readability
        
    tb.append("        $display(\"\\n==========================================================\");")
    tb.append("        $display(\"SUMMARY: %0d Passed, %0d Failed\", pass_count, fail_count);")
    tb.append("        if (fail_count == 0) $display(\"RESULT: [PASS]\");")
    tb.append("        else $display(\"RESULT: [FAIL]\");")
    tb.append("        $display(\"==========================================================\\n\");")
    tb.append("        $finish;")
    tb.append("    end")
    
    tb.append("\n    // Helper Functions")
    tb.append("    function integer to_fixed; input real val; begin")
    tb.append("        to_fixed = val * (2.0**FRAC_BITS);")
    tb.append("    end endfunction")

    tb.append("    function real to_real; input integer val; begin")
    tb.append("        to_real = $itor(val) / (2.0**FRAC_BITS);")
    tb.append("    end endfunction")

    tb.append("    function real to_real_signed; input integer val; begin")
    tb.append("        to_real_signed = $itor($signed(val)) / (2.0**FRAC_BITS);")
    tb.append("    end endfunction")

    tb.append("    function real abs_real; input real val; begin")
    tb.append("        abs_real = (val < 0) ? -val : val;")
    tb.append("    end endfunction")

    tb.append("endmodule")
    return "\n".join(tb)

def generate_gtkw_file(module_name, args_names, out_names, frac_bits, filename="signals.gtkw"):
    COLOR_YELLOW = 3
    COLOR_GREEN = 4
    COLOR_ORANGE = 2
    
    lines = []
    lines.append("[*]")
    lines.append(f"[*] Generated by Py2Verilog Studio")
    lines.append("[*]")
    lines.append(f"[dumpfile] \"output/vcd/{module_name}.vcd\"")
    lines.append(f"[savefile] \"{filename}\"")
    lines.append("[timestart] 0")
    lines.append("[size] 1200 800")
    lines.append("[pos] -1 -1")
    lines.append("")
    
    lines.append(f"[treeopen] tb_{module_name}.")
    lines.append(f"[treeopen] tb_{module_name}.dut.")
    
    lines.append("-Control Signals")
    ctrl_signals = ["clk", "reset_n", "ap_start", "ap_busy", "ap_done"]
    for sig in ctrl_signals:
        lines.append(f"[color] {COLOR_YELLOW}")
        lines.append(f"tb_{module_name}.dut.{sig}")
    
    lines.append("-")
    lines.append("-Data Inputs")
    for arg in args_names:
        lines.append(f"[fpshift_count] {frac_bits}")
        lines.append(f"[color] {COLOR_GREEN}")
        lines.append(f"tb_{module_name}.dut.{arg}[31:0]")
        
    lines.append("-")
    lines.append("-Data Outputs")
    for out in out_names:
        lines.append(f"[fpshift_count] {frac_bits}")
        lines.append(f"[color] {COLOR_ORANGE}")
        lines.append(f"tb_{module_name}.dut.{out}[31:0]")
        
    with open(filename, 'w') as f:
        f.write("\n".join(lines))
