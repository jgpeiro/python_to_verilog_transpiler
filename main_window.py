import sys
import ast
import os
import subprocess
import logging
from PyQt5.QtWidgets import (QMainWindow, QWidget, QVBoxLayout, 
                             QHBoxLayout, QTextEdit, QSplitter, 
                             QPushButton, QGroupBox, QFileDialog, QComboBox)
from PyQt5.QtCore import Qt
from PyQt5.QtGui import QFont, QTextCursor

from python_to_verilog_fsm import PythonToVerilogFSM
from testbench_utils import parse_test_function, generate_tb_from_cases, generate_gtkw_file
from syntax_highlighters import PythonSyntaxHighlighter, ConversionLogSyntaxHighlighter, VerilogSyntaxHighlighter, IcarusSyntaxHighlighter
from examples import EXAMPLES
from primitives import PRIMITIVES_CODE
from settings_dialog import SettingsDialog

class MainWindow(QMainWindow):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Python -> Verilog Converter")
        self.resize(1400, 950)
        self.setStyleSheet("""
            QMainWindow { background-color: #2b2b2b; }
            QLabel { color: #fff; font-weight: bold; }
            QPushButton { background-color: #444; color: white; border: 1px solid #555; padding: 5px; }
            QPushButton:hover { background-color: #555; }
            QGroupBox { color: white; border: 1px solid #555; margin-top: 10px; }
            QGroupBox::title { subcontrol-origin: margin; left: 10px; padding: 0 3px 0 3px; }
        """)
        
        self.cfg_width = 32
        self.cfg_frac = 16
        self.cfg_timeout = 100000
        
        self.init_logging()
        self.init_ui()

    def init_logging(self):
        self.logger = logging.getLogger("App")
        self.logger.setLevel(logging.INFO)

    def log(self, message):
        self.log_edit.append(message)
        self.logger.info(message)

    def init_ui(self):
        main_wid = QWidget()
        self.setCentralWidget(main_wid)
        layout = QVBoxLayout(main_wid)
        
        top_bar = QHBoxLayout()
        
        ex_group = QGroupBox("Examples")
        ex_layout = QHBoxLayout()
        
        self.ex_combo = QComboBox()
        self.ex_combo.addItems(list(EXAMPLES.keys()))
        self.ex_combo.currentIndexChanged.connect(self.load_example)
        ex_layout.addWidget(self.ex_combo)
        
        ex_group.setLayout(ex_layout)
        top_bar.addWidget(ex_group)
        
        file_group = QGroupBox("Actions")
        file_layout = QHBoxLayout()
        
        btn_settings = QPushButton("Settings")
        btn_settings.clicked.connect(self.open_settings)
        file_layout.addWidget(btn_settings)

        btn_load_py = QPushButton("Load .py")
        btn_load_py.clicked.connect(self.load_py_file)
        file_layout.addWidget(btn_load_py)

        btn_save_v = QPushButton("Save Output")
        btn_save_v.clicked.connect(self.save_verilog_file)
        file_layout.addWidget(btn_save_v)
        
        file_group.setLayout(file_layout)
        top_bar.addWidget(file_group)
        
        layout.addLayout(top_bar)

        top_splitter = QSplitter(Qt.Horizontal)
        
        self.py_edit = QTextEdit()
        self.py_edit.setFont(QFont("Consolas", 11))
        self.py_edit.setStyleSheet("background: #1e1e1e; color: #ddd; border: 1px solid #444;")
        self.py_edit.setPlaceholderText("Python Implementation")
        self.py_highlighter = PythonSyntaxHighlighter(self.py_edit.document())
        top_splitter.addWidget(self.py_edit)
        
        self.test_edit = QTextEdit()
        self.test_edit.setFont(QFont("Consolas", 11))
        self.test_edit.setStyleSheet("background: #1e1e1e; color: #aaddff; border: 1px solid #444;")
        self.test_edit.setPlaceholderText("def test():\n    assert func(...) == ...")
        self.test_highlighter = PythonSyntaxHighlighter(self.test_edit.document())
        top_splitter.addWidget(self.test_edit)
        
        layout.addWidget(top_splitter, stretch=3)
        
        mid_split = QSplitter(Qt.Horizontal)
        self.v_edit = QTextEdit()
        self.v_edit.setFont(QFont("Consolas", 10))
        self.v_edit.setStyleSheet("background: #1e1e1e; color: #d4d4d4;")
        self.v_edit.setReadOnly(True)
        self.v_edit.setPlaceholderText("Generated Verilog Module")
        self.v_highlighter = VerilogSyntaxHighlighter(self.v_edit.document())
        
        self.tb_edit = QTextEdit()
        self.tb_edit.setFont(QFont("Consolas", 10))
        self.tb_edit.setStyleSheet("background: #1e1e1e; color: #dca;")
        self.tb_edit.setReadOnly(True)
        self.tb_edit.setPlaceholderText("Generated Testbench")
        self.tb_highlighter = VerilogSyntaxHighlighter(self.tb_edit.document())
        
        mid_split.addWidget(self.v_edit)
        mid_split.addWidget(self.tb_edit)
        layout.addWidget(mid_split, stretch=3)
        
        log_split = QSplitter(Qt.Horizontal)
        
        self.log_edit = QTextEdit()
        self.log_edit.setFont(QFont("Consolas", 9))
        self.log_edit.setStyleSheet("background: #222; color: #aaa;")
        self.log_edit.setReadOnly(True)
        self.log_edit.setPlaceholderText("Application Log...")
        self.log_highlighter = ConversionLogSyntaxHighlighter(self.log_edit.document())
        
        self.sim_out = QTextEdit()
        self.sim_out.setFont(QFont("Consolas", 10))
        self.sim_out.setStyleSheet("background: black; color: #cccccc;")
        self.sim_out.setReadOnly(True)
        self.sim_out.setPlaceholderText("Simulation Terminal Output...")
        self.sim_highlighter = IcarusSyntaxHighlighter(self.sim_out.document())
        
        log_split.addWidget(self.log_edit)
        log_split.addWidget(self.sim_out)
        layout.addWidget(log_split, stretch=2)
        
        btn_layout = QHBoxLayout()
        
        self.btn_run = QPushButton("CONVERT & SIMULATE")
        self.btn_run.setStyleSheet("background: #007acc; font-weight: bold; padding: 12px; font-size: 14px;")
        self.btn_run.clicked.connect(self.run)
        btn_layout.addWidget(self.btn_run)

        self.btn_wave = QPushButton("LAUNCH GTKWAVE")
        self.btn_wave.setStyleSheet("background: #d65a18; font-weight: bold; padding: 12px; font-size: 14px;")
        self.btn_wave.clicked.connect(self.launch_wave)
        self.btn_wave.setEnabled(False)
        btn_layout.addWidget(self.btn_wave)
        
        layout.addLayout(btn_layout)
        
        self.load_example(0)

    def open_settings(self):
        dlg = SettingsDialog(self, self.cfg_width, self.cfg_frac, self.cfg_timeout)
        if dlg.exec_():
            self.cfg_width, self.cfg_frac, self.cfg_timeout = dlg.get_values()
            self.log(f"Settings updated: Width={self.cfg_width}, Frac={self.cfg_frac}, Timeout={self.cfg_timeout}")

    def load_example(self, idx):
        key = self.ex_combo.itemText(idx)
        code, test = EXAMPLES[key]
        self.py_edit.setText(code.replace("\\n", "\n"))
        self.test_edit.setText(test.replace("\\n", "\n"))
        self.log(f"Loaded example: {key}")
        # Run the conversion
        self.run()

    def load_py_file(self):
        fname, _ = QFileDialog.getOpenFileName(self, 'Load Python File', '.', "Python (*.py)")
        if fname:
            with open(fname, 'r') as f: self.py_edit.setText(f.read())
            self.log(f"Loaded python file: {fname}")

    def save_verilog_file(self):
        if not self.v_edit.toPlainText(): return
        os.makedirs("output/verilog", exist_ok=True)
        fname, _ = QFileDialog.getSaveFileName(self, 'Save Verilog', 'output/verilog/module.v', "Verilog (*.v)")
        if fname:
            with open(fname, 'w') as f: f.write(self.v_edit.toPlainText())
            base = os.path.splitext(fname)[0]
            with open(base + "_tb.v", 'w') as f: f.write(self.tb_edit.toPlainText())
            self.log(f"Saved Verilog to {fname} and TB to {base}_tb.v")

    def run(self):
        self.log("Starting conversion process...")
        self.sim_out.setText("Compiling and Running...")
        self.btn_wave.setEnabled(False)
        
        code = self.py_edit.toPlainText()
        test_code = self.test_edit.toPlainText()
        
        try:
            tree = ast.parse(code)
            func_nodes = [n for n in tree.body if isinstance(n, ast.FunctionDef)]
            if not func_nodes:
                raise Exception("No function definition found in source.")
            func = func_nodes[0]
            
            self.log(f"Transpiling function: {func.name} (W={self.cfg_width}, F={self.cfg_frac})")
            
            transpiler = PythonToVerilogFSM(func.name, width=self.cfg_width, frac=self.cfg_frac)
            transpiler.visit(func)
            v_code, module_name, stats_str = transpiler.get_verilog()
            self.v_edit.setText(v_code)
            self.log(stats_str)
            
            test_cases = parse_test_function(test_code, func.name)
            if not test_cases:
                self.log("Warning: No valid test cases found.")
                self.sim_out.setText("No tests to run.")
                return
                
            self.log(f"Found {len(test_cases)} test cases.")
            
            args_names = [a.arg for a in func.args.args]
            tb_code = generate_tb_from_cases(func.name, module_name, args_names, test_cases, 
                                           width=self.cfg_width, frac=self.cfg_frac, timeout=self.cfg_timeout)
            self.tb_edit.setText(tb_code)
            
            self.simulate(func.name, module_name, v_code, tb_code, args_names, transpiler.outputs)
            
        except Exception as e:
            err_msg = f"Error: {str(e)}"
            self.sim_out.setText(err_msg)
            self.log(err_msg)

    def simulate(self, func_name, module_name, v_src, tb_src, inputs, outputs):
        os.makedirs("output/verilog", exist_ok=True)
        os.makedirs("output/vcd", exist_ok=True)
        
        files = [f"output/verilog/{func_name}.v", f"output/verilog/tb_{func_name}.v"]
        with open(files[0], 'w') as f: f.write(v_src)
        with open(files[1], 'w') as f: f.write(tb_src)
        
        for fname, content in PRIMITIVES_CODE.items():
            path = f"output/verilog/{fname}"
            with open(path, 'w') as f: f.write(content)
            if path not in files: files.append(path)
            
        cmd = ["iverilog", "-g2012", "-o", "output/sim.out"] + files
        self.log(f"Executing: {' '.join(cmd)}")
        
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0:
            self.sim_out.setText(f"Compilation Failed:\n{res.stderr}")
            self.log("Compilation failed.")
            return
            
        self.log("Compilation successful. Running simulation...")
        res = subprocess.run(["vvp", "output/sim.out"], capture_output=True, text=True)
        self.sim_out.setText(res.stdout)
        self.sim_out.moveCursor(QTextCursor.End)    
        self.log("Simulation complete.")
        
        gtkw_filename = f"output/vcd/{func_name}_waves.gtkw"
        generate_gtkw_file(func_name, inputs, outputs, self.cfg_frac, gtkw_filename)
        self.current_gtkw = gtkw_filename
        self.btn_wave.setEnabled(True)
        self.log(f"Generated wave file: {gtkw_filename}")

    def launch_wave(self):
        if hasattr(self, 'current_gtkw'):
            self.log(f"Launching GTKWave with {self.current_gtkw}")
            subprocess.Popen(["gtkwave", self.current_gtkw])
