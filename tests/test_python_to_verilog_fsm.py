import unittest
import ast
from python_to_verilog_fsm import PythonToVerilogFSM

class TestPythonToVerilogFSM(unittest.TestCase):
    def transpile(self, py_code, func_name="func"):
        tree = ast.parse(py_code)
        func = tree.body[0]
        transpiler = PythonToVerilogFSM(func_name)
        transpiler.visit(func)
        return transpiler.get_verilog()[:2]

    def test_visit_function_def(self):
        code = "def my_func(a, b):\n    return a"
        verilog, name = self.transpile(code, "my_func")
        self.assertEqual(name, "my_func_vl")
        self.assertIn("input wire signed [WIDTH-1:0] a", verilog)
        self.assertIn("ap_start", verilog)
        # Logic check: Input 'a' is captured into 'r_a'
        self.assertIn("r_a <= a;", verilog)

    def test_visit_assign_and_math(self):
        code = "def func(a):\n    b = a + 10\n    return b"
        verilog, _ = self.transpile(code)
        # Check for use of internal register r_a
        self.assertIn("b <= (r_a + 655360)", verilog) 

    def test_visit_if_else(self):
        code = """
def func(a):
    if a > 0:
        return 1
    else:
        return 0
"""
        verilog, _ = self.transpile(code)
        # Check condition uses internal register r_a
        self.assertIn("if ((r_a > 0))", verilog)
        self.assertIn("state <= IF_TRUE", verilog)
        self.assertIn("state <= IF_FALSE", verilog)

    def test_complex_math_instantiation(self):
        code = "def func(a, b):\n    return a * b"
        verilog, _ = self.transpile(code)
        self.assertIn("fixed_point_multiplier", verilog)
        self.assertIn("math_unit_0", verilog)
