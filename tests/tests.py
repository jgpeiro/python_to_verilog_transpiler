# Run with: python tests.py -v

import unittest
import sys
import os

# Add the current directory to path so imports work
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

# Import test modules
from test_helper_functions import TestHelperFunctions
from test_python_to_verilog_fsm import TestPythonToVerilogFSM
from test_gui_components import TestGUIComponents
from test_integration_50_programs import TestIntegration50Programs

if __name__ == "__main__":
    unittest.main()