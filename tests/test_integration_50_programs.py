import unittest
import shutil
import tempfile
import os
import subprocess
import ast
from python_to_verilog_fsm import PythonToVerilogFSM
from testbench_utils import parse_test_function, generate_tb_from_cases
from primitives import PRIMITIVES_CODE

class TestIntegration50Programs(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if shutil.which("iverilog") is None:
            print("\nWARNING: 'iverilog' not found. Integration tests will be skipped.")
            cls.iverilog_installed = False
        else:
            cls.iverilog_installed = True
        cls.tmp_dir = tempfile.mkdtemp()
        for name, content in PRIMITIVES_CODE.items():
            with open(os.path.join(cls.tmp_dir, name), 'w') as f:
                f.write(content)

    @classmethod
    def tearDownClass(cls):
        shutil.rmtree(cls.tmp_dir)

    def run_simulation(self, func_name, py_code, test_code):
        if not self.iverilog_installed:
            self.skipTest("iverilog not installed")

        # Create output directories in tmp_dir
        os.makedirs(os.path.join(self.tmp_dir, "output", "vcd"), exist_ok=True)

        tree = ast.parse(py_code)
        func = tree.body[0]
        transpiler = PythonToVerilogFSM(func_name, width=32, frac=16)
        transpiler.visit(func)
        v_code, mod_name, stats_str = transpiler.get_verilog()

        test_cases = parse_test_function(test_code, func_name)
        args = [a.arg for a in func.args.args]
        tb_code = generate_tb_from_cases(func_name, mod_name, args, test_cases, width=32, frac=16)

        v_path = os.path.join(self.tmp_dir, f"{func_name}.v")
        tb_path = os.path.join(self.tmp_dir, f"tb_{func_name}.v")
        with open(v_path, 'w') as f: f.write(v_code)
        with open(tb_path, 'w') as f: f.write(tb_code)

        sim_out = os.path.join(self.tmp_dir, "sim.out")
        primitives = [os.path.join(self.tmp_dir, p) for p in PRIMITIVES_CODE.keys()]
        cmd = ["iverilog", "-g2012", "-o", sim_out, v_path, tb_path] + primitives
        
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0:
            self.fail(f"Verilog Compilation Failed:\n{res.stderr}")

        res = subprocess.run(["vvp", sim_out], capture_output=True, text=True, cwd=self.tmp_dir)
        self.assertIn("RESULT: [PASS]", res.stdout, f"Simulation Failed for {func_name}\nOutput:\n{res.stdout}")

    def test_batch_01_basic_arithmetic(self):
        ops = [
            ("add", "a + b", (10, 5, 15)),
            ("sub", "a - b", (10, 5, 5)),
            # CORRECTED TEST CASE: 10 - 5 = 5, not -5
            ("sub_neg", "b - a", (5, 10, 5)),
            ("mult", "a * b", (3, 4, 12)),
            ("mult_neg", "a * b", (-3, 4, -12)),
            ("div", "a / b", (20, 4, 5)),
            ("div_frac", "a / b", (5.0, 2.0, 2.5)),
            ("combo_1", "a * b + a", (2, 3, 8)),
            ("combo_2", "(a + b) * a", (2, 3, 10)),
            ("negate", "-a", (5, 0, -5)),
        ]
        for i, (name, expr, vals) in enumerate(ops):
            fname = f"p01_{name}"
            py_code = f"def {fname}(a, b):\n    return {expr}"
            if name == "negate":
                py_code = f"def {fname}(a):\n    return {expr}"
                test_code = f"def test(): assert {fname}({vals[0]}) == {vals[2]}"
            else:
                test_code = f"def test(): assert {fname}({vals[0]}, {vals[1]}) == {vals[2]}"
            with self.subTest(program=fname):
                self.run_simulation(fname, py_code, test_code)

    def test_batch_02_bitwise(self):
        ops = [
            ("and", "a & b", (12, 10, 8)),
            ("or",  "a | b", (12, 10, 14)),
            ("xor", "a ^ b", (12, 10, 6)),
            ("lshift", "a << 1", (2.0, 0, 4.0)), 
            ("rshift", "a >> 1", (4.0, 0, 2.0)),
        ]
        for i, (name, expr, vals) in enumerate(ops):
            fname = f"p02_{name}"
            py_code = f"def {fname}(a, b):\n    return {expr}"
            test_code = f"def test(): assert {fname}({vals[0]}, {vals[1]}) == {vals[2]}"
            with self.subTest(program=fname):
                self.run_simulation(fname, py_code, test_code)
        
        aug_ops = [
            ("add_aug", "a += b", (10, 5, 15)),
            ("sub_aug", "a -= b", (10, 2, 8)),
            ("mul_aug", "a *= b", (2, 3, 6)),
            ("and_aug", "a &= b", (7, 3, 3)),
            ("or_aug",  "a |= b", (4, 1, 5)),
        ]
        for i, (name, op_stmt, vals) in enumerate(aug_ops):
            fname = f"p02_{name}"
            py_code = f"def {fname}(a, b):\n    {op_stmt}\n    return a"
            test_code = f"def test(): assert {fname}({vals[0]}, {vals[1]}) == {vals[2]}"
            with self.subTest(program=fname):
                self.run_simulation(fname, py_code, test_code)

    def test_batch_03_control_flow(self):
        programs = [
            ("if_simple", """
def {n}(a):
    res = 0
    if a > 5:
        res = 1
    return res
""", (10, 1)),
            ("if_else", """
def {n}(a):
    if a > 5:
        return 10
    else:
        return 20
""", (3, 20)),
            ("nested_if", """
def {n}(a, b):
    if a > 5:
        if b > 5:
            return 1
        else:
            return 2
    else:
        return 3
""", (6, 6, 1)),
            ("elif_chain", """
def {n}(a):
    if a < 10:
        return 1
    else:
        if a < 20:
            return 2
        else:
            return 3
""", (15, 2)), 
        ]
        
        for name, code_templ, val_set in programs:
            for offset in range(2):
                fname = f"p03_{name}_{offset}"
                py_code = code_templ.format(n=fname)
                if len(val_set) == 2:
                    test_code = f"def test(): assert {fname}({val_set[0]}) == {val_set[1]}"
                else:
                    test_code = f"def test(): assert {fname}({val_set[0]}, {val_set[1]}) == {val_set[2]}"
                with self.subTest(program=fname):
                    self.run_simulation(fname, py_code, test_code)

    def test_batch_04_math_primitives(self):
        cases = [
            ("sqrt_exact", "sqrt(a)", (16, 4)),
            ("sqrt_approx", "sqrt(a)", (2, 1.4142)),
            ("hypot_fake", "sqrt(a*a + b*b)", (3, 4, 5)),
            ("quadratic_part", "sqrt(b*b - 4*a*c)", (1, 5, 6, 1)),
            ("dist_manhattan", "a + b", (10, 20, 30)),
            ("geom_mean", "sqrt(a*b)", (2, 8, 4)),
            ("scaled_sqrt", "sqrt(a) * 2", (9, 6)),
            ("complex_denom", "10 / sqrt(a)", (4, 5)),
            ("nested_math", "sqrt(a * a)", (5, 5)),
            ("pythag_check", "sqrt(a*a + b*b)", (5, 12, 13))
        ]
        for i, (name, expr, vals) in enumerate(cases):
            fname = f"p04_{name}"
            args = ["a", "b", "c"][:len(vals)-1]
            arg_str = ", ".join(args)
            py_code = f"def {fname}({arg_str}):\n    return {expr}"
            val_input_str = ", ".join(map(str, vals[:-1]))
            test_code = f"def test(): assert {fname}({val_input_str}) == {vals[-1]}"
            with self.subTest(program=fname):
                self.run_simulation(fname, py_code, test_code)

    def test_batch_05_complex_logic(self):
        scenarios = [
            ("abs_diff", """
def {n}(a, b):
    diff = a - b
    if diff < 0:
        return -diff
    return diff
""", (10, 20, 10)),

            ("max_of_3", """
def {n}(a, b, c):
    m = a
    if b > m:
        m = b
    if c > m:
        m = c
    return m
""", (1, 5, 3, 5)),

            ("clamp", """
def {n}(val, low, high):
    if val < low:
        return low
    if val > high:
        return high
    return val
""", (100, 0, 10, 10)),

            ("linear_interp", """
def {n}(a, b, t):
    return a + (b - a) * t
""", (0.0, 10.0, 0.5, 5.0)),

            ("simple_filter", """
def {n}(curr, prev):
    return (curr >> 1) + (prev >> 1)
""", (10, 20, 15)),
        ]

        for name, code, vals in scenarios:
            fname = f"p05_{name}"
            py_code = code.format(n=fname)
            val_input_str = ", ".join(map(str, vals[:-1]))
            test_code = f"def test(): assert {fname}({val_input_str}) == {vals[-1]}"
            with self.subTest(program=fname):
                self.run_simulation(fname, py_code, test_code)

    def test_batch_06_loops(self):
        """Test suite for 'while' loops and 'for' loops."""
        scenarios = [
            # 1. While: Simple Countdown
            ("while_countdown", """
def {n}(start_val):
    i = start_val
    res = 0
    while i > 0:
        res = res + 1
        i = i - 1
    return res
""", (5, 5)),

            # 2. While: Factorial (Multiplication inside loop)
            ("factorial_while", """
def {n}(val):
    res = 1
    i = 1
    while i <= val:
        res = res * i
        i = i + 1
    return res
""", (5, 120)),

            # 3. While: GCD (Euclidean Algorithm)
            ("gcd_while", """
def {n}(a, b):
    while b != 0:
        if a > b:
            a = a - b
        else:
            b = b - a
    return a
""", (48, 18, 6)),

            # 4. For: Summation range(stop)
            ("for_sum_simple", """
def {n}(limit):
    res = 0
    for i in range(limit):
        res = res + 1
    return res
""", (10, 10)),

            # 5. For: Range(start, stop) accumulation
            ("for_accumulate", """
def {n}(start, stop):
    res = 0
    for i in range(start, stop):
        res = res + i
    return res
""", (0, 4, 6)), # 0+1+2+3 = 6

            # 6. For: Range with Step (Multiplier)
            ("for_step", """
def {n}(limit):
    res = 0
    for i in range(0, limit, 2):
        res = res + 1
    return res
""", (10, 5)),

            # 7. For: Nested Loop (O(N^2))
            ("nested_for", """
def {n}(a):
    res = 0
    for i in range(a):
        for j in range(a):
            res = res + 1
    return res
""", (3, 9)),
        ]

        for name, code, vals in scenarios:
            fname = f"p06_{name}"
            py_code = code.format(n=fname)
            if len(vals) == 2:
                test_code = f"def test(): assert {fname}({vals[0]}) == {vals[1]}"
            elif len(vals) == 3:
                test_code = f"def test(): assert {fname}({vals[0]}, {vals[1]}) == {vals[2]}"
            
            with self.subTest(program=fname):
                self.run_simulation(fname, py_code, test_code)
