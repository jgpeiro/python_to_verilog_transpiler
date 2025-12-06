import re
from PyQt5.QtGui import QSyntaxHighlighter, QTextCharFormat, QColor, QFont

class PythonSyntaxHighlighter(QSyntaxHighlighter):
    def __init__(self, doc):
        super().__init__(doc)
        self.rules = []
        # Keywords
        kw_fmt = QTextCharFormat()
        kw_fmt.setForeground(QColor("#569cd6")) # Blue
        kw_fmt.setFontWeight(QFont.Bold)
        kws = ["def", "return", "if", "else", "elif", "while", "for", "import", "from", "assert", "in"]
        self.rules.append((r"\b(" + "|".join(kws) + r")\b", kw_fmt))
        
        # Strings
        str_fmt = QTextCharFormat()
        str_fmt.setForeground(QColor("#ce9178")) # Orange
        self.rules.append((r"'.*?'", str_fmt))
        self.rules.append((r'".*?"', str_fmt))
        
        # Functions
        func_fmt = QTextCharFormat()
        func_fmt.setForeground(QColor("#dcdcaa")) # Yellowish
        self.rules.append((r"\b[A-Za-z0-9_]+(?=\()", func_fmt))

    def highlightBlock(self, text):
        for pat, fmt in self.rules:
            for m in re.finditer(pat, text): self.setFormat(m.start(), m.end()-m.start(), fmt)

class ConversionLogSyntaxHighlighter(QSyntaxHighlighter):
    def __init__(self, doc):
        super().__init__(doc)
        self.rules = []
        
        # Status messages (success)
        success_fmt = QTextCharFormat()
        success_fmt.setForeground(QColor("#4ec9b0")) # Teal/Bright Green
        success_fmt.setFontWeight(QFont.Bold)
        self.rules.append((r"Compilation successful\.", success_fmt))
        self.rules.append((r"Simulation complete\.", success_fmt))
        
        # Section headers
        header_fmt = QTextCharFormat()
        header_fmt.setForeground(QColor("#569cd6")) # Blue
        header_fmt.setFontWeight(QFont.Bold)
        self.rules.append((r"^Loaded example:.*$", header_fmt))
        self.rules.append((r"^Starting conversion process\.\.\.$", header_fmt))
        
        # Action verbs
        action_fmt = QTextCharFormat()
        action_fmt.setForeground(QColor("#dcdcaa")) # Yellowish
        self.rules.append((r"^(Transpiling|Executing|Running|Generated)", action_fmt))
        
        # Function names and parameters
        func_fmt = QTextCharFormat()
        func_fmt.setForeground(QColor("#c586c0")) # Purple
        self.rules.append((r"function: \w+", func_fmt))
        self.rules.append((r"\(W=\d+, F=\d+\)", func_fmt))
        
        # File paths
        path_fmt = QTextCharFormat()
        path_fmt.setForeground(QColor("#ce9178")) # Orange
        self.rules.append((r"output/[^\s]+", path_fmt))
        
        # Numbers
        num_fmt = QTextCharFormat()
        num_fmt.setForeground(QColor("#b5cea8")) # Light Green
        self.rules.append((r"\b\d+\b", num_fmt))
        
        # Commands (iverilog, etc.)
        cmd_fmt = QTextCharFormat()
        cmd_fmt.setForeground(QColor("#4ec9b0")) # Teal
        self.rules.append((r"\biverilog\b", cmd_fmt))
        
        # Flags
        flag_fmt = QTextCharFormat()
        flag_fmt.setForeground(QColor("#9cdcfe")) # Light Blue
        self.rules.append((r"-[a-z]\d+", flag_fmt))
        self.rules.append((r"-o\b", flag_fmt))

    def highlightBlock(self, text):
        for pat, fmt in self.rules:
            for m in re.finditer(pat, text): 
                self.setFormat(m.start(), m.end()-m.start(), fmt)

class VerilogSyntaxHighlighter(QSyntaxHighlighter):
    def __init__(self, doc):
        super().__init__(doc)
        self.rules = []
        # Keywords
        kw_fmt = QTextCharFormat()
        kw_fmt.setForeground(QColor("#c586c0")) # Purple
        kw_fmt.setFontWeight(QFont.Bold)
        kws = ["module", "endmodule", "input", "output", "reg", "wire", "parameter", 
               "always", "begin", "end", "if", "else", "case", "endcase", "default", 
               "posedge", "negedge", "initial", "assign", "function", "endfunction",
               "wait", "integer", "real", "default", "timescale", "forever"]
        self.rules.append((r"\b(" + "|".join(kws) + r")\b", kw_fmt))
        
        # System Tasks
        sys_fmt = QTextCharFormat()
        sys_fmt.setForeground(QColor("#569cd6")) # Blue
        self.rules.append((r"\$[a-zA-Z0-9_]+", sys_fmt))
        
        # Comments
        com_fmt = QTextCharFormat()
        com_fmt.setForeground(QColor("#6a9955")) # Green
        self.rules.append((r"//.*", com_fmt))
        
        # Numbers
        num_fmt = QTextCharFormat()
        num_fmt.setForeground(QColor("#b5cea8")) # Light Green
        self.rules.append((r"\b\d+\b", num_fmt))
        self.rules.append((r"\d+'[bdh][0-9a-fA-F]+", num_fmt))

        # Strings
        str_fmt = QTextCharFormat()
        str_fmt.setForeground(QColor("#ce9178")) # Orange
        self.rules.append((r"'.*?'", str_fmt))
        self.rules.append((r'".*?"', str_fmt))

    def highlightBlock(self, text):
        for pat, fmt in self.rules:
            for m in re.finditer(pat, text): self.setFormat(m.start(), m.end()-m.start(), fmt)

class IcarusSyntaxHighlighter(QSyntaxHighlighter):
    def __init__(self, doc):
        super().__init__(doc)
        self.rules = []
        
        # PASS
        pass_fmt = QTextCharFormat()
        pass_fmt.setForeground(QColor("#4ec9b0")) # Teal/Bright Green
        pass_fmt.setFontWeight(QFont.Bold)
        self.rules.append((r"\[PASS\]", pass_fmt))
        self.rules.append((r"\[SUCCESS\]", pass_fmt))
        
        # FAIL
        fail_fmt = QTextCharFormat()
        fail_fmt.setForeground(QColor("#f44747")) # Red
        fail_fmt.setFontWeight(QFont.Bold)
        self.rules.append((r"\[FAIL\]", fail_fmt))
        self.rules.append((r"\[FAILURE\]", fail_fmt))
        self.rules.append((r"ERROR:", fail_fmt))

        # Info Headers
        head_fmt = QTextCharFormat()
        head_fmt.setForeground(QColor("#569cd6")) # Blue
        self.rules.append((r"Test Case:", head_fmt))
        self.rules.append((r"Inputs:", head_fmt))
        self.rules.append((r"Output \d+:", head_fmt))
        self.rules.append((r"Result:", head_fmt))
        self.rules.append((r"RESULT:", head_fmt))
        self.rules.append((r"Final Summary", head_fmt))
        self.rules.append((r"SUMMARY", head_fmt))

        # Numbers
        num_fmt = QTextCharFormat()
        num_fmt.setForeground(QColor("#b5cea8")) # Light Green
        self.rules.append((r"\b\d+\b", num_fmt))
        self.rules.append((r"\d+'[bdh][0-9a-fA-F]+", num_fmt))

    def highlightBlock(self, text):
        for pat, fmt in self.rules:
            for m in re.finditer(pat, text): self.setFormat(m.start(), m.end()-m.start(), fmt)
