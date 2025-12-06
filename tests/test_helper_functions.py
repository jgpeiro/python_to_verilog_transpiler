import unittest
import testbench_utils as dut
import os
import tempfile

class TestHelperFunctions(unittest.TestCase):
    def test_parse_test_function(self):
        code = """
def test():
    assert my_func(1, 2) == 3, "Simple Add"
    assert my_func(0, 0) == 0
"""
        cases = dut.parse_test_function(code, "my_func")
        self.assertEqual(len(cases), 2)
        self.assertEqual(cases[0][0], [1, 2])
        self.assertEqual(cases[0][1], 3)
        self.assertEqual(cases[0][2], "Simple Add")

    def test_generate_tb_from_cases(self):
        cases = [([10, 5], 15, "Add")]
        tb_code = dut.generate_tb_from_cases(
            func_name="add",
            module_name="add_vl",
            args_names=["a", "b"],
            test_cases=cases,
            width=32,
            frac=16
        )
        self.assertIn("module tb_add;", tb_code)
        self.assertIn("add_vl dut", tb_code)
        self.assertIn("to_fixed", tb_code)
        self.assertIn("initial begin", tb_code)
        self.assertIn("ap_start", tb_code)  # Check for new signal names
        self.assertIn("integer pass_count, fail_count;", tb_code)
        self.assertIn("pass_count = pass_count + 1;", tb_code)

    def test_generate_gtkw_file(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            fname = os.path.join(tmpdir, "test.gtkw")
            dut.generate_gtkw_file("mod", ["in1"], ["out1"], 16, fname)
            self.assertTrue(os.path.exists(fname))
            with open(fname, 'r') as f:
                content = f.read()
                self.assertIn("[fpshift_count] 16", content)
                self.assertIn("tb_mod.dut.in1", content)
                self.assertIn("ap_start", content)
