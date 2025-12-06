from PyQt5.QtWidgets import QDialog, QFormLayout, QSpinBox, QDialogButtonBox

class SettingsDialog(QDialog):
    def __init__(self, parent=None, width=32, frac=16, timeout=10000):
        super().__init__(parent)
        self.setWindowTitle("Configuration")
        self.layout = QFormLayout(self)
        
        self.spin_width = QSpinBox()
        self.spin_width.setRange(8, 128)
        self.spin_width.setValue(width)
        self.layout.addRow("Bit Width:", self.spin_width)
        
        self.spin_frac = QSpinBox()
        self.spin_frac.setRange(0, 64)
        self.spin_frac.setValue(frac)
        self.layout.addRow("Fractional Bits:", self.spin_frac)
        
        self.spin_timeout = QSpinBox()
        self.spin_timeout.setRange(100, 1000000)
        self.spin_timeout.setSingleStep(1000)
        self.spin_timeout.setValue(timeout)
        self.layout.addRow("Safety Timeout (ns):", self.spin_timeout)
        
        self.buttons = QDialogButtonBox(QDialogButtonBox.Ok | QDialogButtonBox.Cancel)
        self.buttons.accepted.connect(self.accept)
        self.buttons.rejected.connect(self.reject)
        self.layout.addRow(self.buttons)

    def get_values(self):
        return self.spin_width.value(), self.spin_frac.value(), self.spin_timeout.value()
