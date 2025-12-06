import unittest
import sys
import os
import tempfile
from unittest.mock import patch
from PyQt5.QtWidgets import QApplication
from PyQt5.QtGui import QTextDocument

from main_window import MainWindow
from settings_dialog import SettingsDialog
from syntax_highlighters import PythonSyntaxHighlighter

# Ensure QApplication exists
app = QApplication.instance()
if not app:
    app = QApplication(sys.argv)

class TestGUIComponents(unittest.TestCase):
    def setUp(self):
        self.window = MainWindow()

    def tearDown(self):
        self.window.close()

    def test_mainwindow_init(self):
        self.assertEqual(self.window.windowTitle(), "Python -> Verilog Converter")
        self.assertIsNotNone(self.window.py_edit)

    def test_load_example(self):
        self.window.load_example(0)
        text = self.window.py_edit.toPlainText()
        self.assertIn("def add(a, b):", text)

    def test_settings_dialog(self):
        dlg = SettingsDialog(parent=None, width=16, frac=8, timeout=500)
        self.assertEqual(dlg.spin_width.value(), 16)
        self.assertEqual(dlg.spin_frac.value(), 8)
        dlg.spin_width.setValue(64)
        w, f, t = dlg.get_values()
        self.assertEqual(w, 64)

    def test_syntax_highlighter(self):
        doc = QTextDocument()
        highlighter = PythonSyntaxHighlighter(doc)
        doc.setPlainText("def test(): return 1")
        self.assertEqual(highlighter.document(), doc)

    @patch('PyQt5.QtWidgets.QFileDialog.getOpenFileName')
    def test_load_py_file(self, mock_open):
        with tempfile.NamedTemporaryFile(mode='w', suffix='.py', delete=False) as tmp:
            tmp.write("def loaded_func(): pass")
            tmp_name = tmp.name
        try:
            mock_open.return_value = (tmp_name, "Python (*.py)")
            self.window.load_py_file()
            self.assertIn("def loaded_func():", self.window.py_edit.toPlainText())
        finally:
            os.remove(tmp_name)
