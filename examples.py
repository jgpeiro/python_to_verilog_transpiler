EXAMPLES = {
    "01. Simple Add": (
        "def add(a, b):\n    return a + b",
        "def test():\n    assert add(10, 5) == 15\n    assert add(-5, 5) == 0\n    assert add(100, 200) == 300\n    assert add(0, 0) == 0\n    assert add(-10, -20) == -30"
    ),
    "02. Subtraction": (
        "def sub(a, b):\n    return a - b",
        "def test():\n    assert sub(10, 5) == 5\n    assert sub(5, 10) == -5\n    assert sub(100, 50) == 50\n    assert sub(0, 10) == -10\n    assert sub(-5, -10) == 5"
    ),
    "03. Multiplication": (
        "def mult(a, b):\n    return a * b",
        "def test():\n    assert mult(3, 4) == 12\n    assert mult(-3, 4) == -12\n    assert mult(5, 5) == 25\n    assert mult(0, 100) == 0\n    assert mult(10, -2) == -20"
    ),
    "04. Division": (
        "def div(a, b):\n    return a / b",
        "def test():\n    assert div(20, 4) == 5\n    assert div(5, 2) == 2.5\n    assert div(100, 10) == 10\n    assert div(7, 2) == 3.5\n    assert div(15, 3) == 5"
    ),
    "05. Bitwise AND": (
        "def bit_and(a, b):\n    return a & b",
        "def test():\n    assert bit_and(12, 10) == 8\n    assert bit_and(15, 7) == 7\n    assert bit_and(255, 128) == 128\n    assert bit_and(0, 100) == 0\n    assert bit_and(63, 31) == 31"
    ),
    "06. Bitwise OR": (
        "def bit_or(a, b):\n    return a | b",
        "def test():\n    assert bit_or(12, 10) == 14\n    assert bit_or(8, 4) == 12\n    assert bit_or(1, 2) == 3\n    assert bit_or(0, 15) == 15\n    assert bit_or(16, 8) == 24"
    ),
    "07. If/Else Simple": (
        "def check_pos(a):\n    if a > 0:\n        return 1\n    else:\n        return 0",
        "def test():\n    assert check_pos(10) == 1\n    assert check_pos(-5) == 0\n    assert check_pos(0) == 0\n    assert check_pos(1) == 1\n    assert check_pos(-1) == 0"
    ),
    "08. Max of 3": (
        "def max3(a, b, c):\n    m = a\n    if b > m:\n        m = b\n    if c > m:\n        m = c\n    return m",
        "def test():\n    assert max3(1, 5, 3) == 5\n    assert max3(10, 2, 8) == 10\n    assert max3(3, 3, 3) == 3\n    assert max3(1, 2, 10) == 10\n    assert max3(15, 10, 5) == 15"
    ),
    "09. Clamp Value": (
        "def clamp(val, low, high):\n    if val < low:\n        return low\n    if val > high:\n        return high\n    return val",
        "def test():\n    assert clamp(5, 0, 10) == 5\n    assert clamp(-5, 0, 10) == 0\n    assert clamp(15, 0, 10) == 10\n    assert clamp(0, 0, 10) == 0\n    assert clamp(10, 0, 10) == 10"
    ),
    "10. Linear Interpolation": (
        "def lerp(a, b, t):\n    return a + (b - a) * t",
        "def test():\n    assert lerp(0, 10, 0.5) == 5\n    assert lerp(0, 10, 0.25) == 2.5\n    assert lerp(0, 100, 0.1) == 10\n    assert lerp(10, 20, 0.5) == 15\n    assert lerp(0, 10, 1) == 10"
    ),
    "11. While Loop Countdown": (
        "def countdown(start):\n    res = 0\n    while start > 0:\n        res = res + 1\n        start = start - 1\n    return res",
        "def test():\n    assert countdown(5) == 5\n    assert countdown(10) == 10\n    assert countdown(0) == 0\n    assert countdown(1) == 1\n    assert countdown(20) == 20"
    ),
    "12. Factorial (While)": (
        "def factorial(n):\n    res = 1\n    i = 1\n    while i <= n:\n        res = res * i\n        i = i + 1\n    return res",
        "def test():\n    assert factorial(5) == 120\n    assert factorial(3) == 6\n    assert factorial(4) == 24\n    assert factorial(1) == 1\n    assert factorial(6) == 720"
    ),
    "13. GCD (Euclidean)": (
        "def gcd(a, b):\n    while b != 0:\n        if a > b:\n            a = a - b\n        else:\n            b = b - a\n    return a",
        "def test():\n    assert gcd(48, 18) == 6\n    assert gcd(100, 50) == 50\n    assert gcd(17, 13) == 1\n    assert gcd(21, 14) == 7\n    assert gcd(60, 24) == 12"
    ),
    "14. For Loop Sum": (
        "def sum_range(n):\n    res = 0\n    for i in range(n):\n        res = res + i\n    return res",
        "def test():\n    assert sum_range(5) == 10\n    assert sum_range(10) == 45\n    assert sum_range(0) == 0\n    assert sum_range(1) == 0\n    assert sum_range(6) == 15"
    ),
    "15. For Loop Step": (
        "def count_step(limit):\n    res = 0\n    for i in range(0, limit, 2):\n        res = res + 1\n    return res",
        "def test():\n    assert count_step(10) == 5\n    assert count_step(20) == 10\n    assert count_step(0) == 0\n    assert count_step(5) == 3\n    assert count_step(1) == 1"
    ),
    "16. Nested Loops": (
        "def nested(n):\n    res = 0\n    for i in range(n):\n        for j in range(n):\n            res = res + 1\n    return res",
        "def test():\n    assert nested(3) == 9\n    assert nested(4) == 16\n    assert nested(0) == 0\n    assert nested(1) == 1\n    assert nested(5) == 25"
    ),
    "17. Square Root": (
        "def calc_hypot(a, b):\n    return sqrt(a*a + b*b)",
        "def test():\n    assert calc_hypot(3, 4) == 5\n    assert calc_hypot(5, 12) == 13\n    assert calc_hypot(8, 15) == 17\n    assert calc_hypot(0, 5) == 5\n    assert calc_hypot(6, 8) == 10"
    ),
    "18. Quadratic Formula (Part)": (
        "def quad_disc(a, b, c):\n    return sqrt(b*b - 4*a*c)",
        "def test():\n    assert quad_disc(1, 5, 6) == 1\n    assert quad_disc(1, 7, 10) == 3\n    assert quad_disc(2, 8, 6) == 4\n    assert quad_disc(1, 6, 5) == 4\n    assert quad_disc(1, 4, 3) == 2"
    ),
    "19. Complex Logic (Abs Diff)": (
        "def abs_diff(a, b):\n    diff = a - b\n    if diff < 0:\n        return -diff\n    return diff",
        "def test():\n    assert abs_diff(10, 20) == 10\n    assert abs_diff(20, 10) == 10\n    assert abs_diff(5, 5) == 0\n    assert abs_diff(100, 50) == 50\n    assert abs_diff(-10, 5) == 15"
    ),
    "20. Simple Filter": (
        "def filter(curr, prev):\n    return (curr >> 1) + (prev >> 1)",
        "def test():\n    assert filter(10, 20) == 15\n    assert filter(8, 16) == 12\n    assert filter(4, 4) == 4\n    assert filter(100, 50) == 75\n    assert filter(0, 10) == 5"
    ),
    "21. Iterative Power": (
        "def power(base, exp):\n    res = 1\n    i = 0\n    while i < exp:\n        res = res * base\n        i = i + 1\n    return res",
        "def test():\n    assert power(2, 3) == 8\n    assert power(3, 2) == 9\n    assert power(5, 0) == 1\n    assert power(2, 5) == 32\n    assert power(10, 2) == 100"
    ),
    "22. Fibonacci (Iterative)": (
        "def fib(n):\n    if n <= 1:\n        return n\n    a = 0\n    b = 1\n    i = 2\n    while i <= n:\n        temp = a + b\n        a = b\n        b = temp\n        i = i + 1\n    return b",
        "def test():\n    assert fib(0) == 0\n    assert fib(1) == 1\n    assert fib(5) == 5\n    assert fib(7) == 13\n    assert fib(10) == 55"
    ),
    "23. Digital Filter (IIR-like)": (
        "def iir_filter(x, y_prev, alpha):\n    return alpha * x + (1 - alpha) * y_prev",
        "def test():\n    assert iir_filter(10, 0, 0.5) == 5\n    assert iir_filter(8, 4, 0.25) == 5\n    assert iir_filter(100, 50, 0.1) == 55\n    assert iir_filter(20, 10, 0.75) == 17.5\n    assert iir_filter(0, 10, 0.5) == 5"
    ),
    "24. Min of Array Sum": (
        "def min_sum(a, b, c, d):\n    min_val = a\n    if b < min_val:\n        min_val = b\n    if c < min_val:\n        min_val = c\n    if d < min_val:\n        min_val = d\n    total = a + b + c + d\n    return total - min_val",
        "def test():\n    assert min_sum(1, 2, 3, 4) == 9\n    assert min_sum(5, 5, 5, 5) == 15\n    assert min_sum(10, 1, 8, 3) == 21\n    assert min_sum(0, 5, 10, 15) == 30\n    assert min_sum(2, 3, 1, 4) == 9"
    ),
    "25. Polynomial Evaluation": (
        "def poly(x, a, b, c):\n    return a * x * x + b * x + c",
        "def test():\n    assert poly(2, 1, 2, 3) == 11\n    assert poly(0, 1, 2, 3) == 3\n    assert poly(1, 2, 3, 4) == 9\n    assert poly(3, 1, 0, 0) == 9\n    assert poly(2, 2, -1, 5) == 11"
    ),
    "26. Range Check with Flags": (
        "def range_check(val, low, high):\n    flag = 0\n    if val >= low:\n        flag = flag | 1\n    if val <= high:\n        flag = flag | 2\n    if flag == 3:\n        return 1\n    return 0",
        "def test():\n    assert range_check(5, 0, 10) == 1\n    assert range_check(-1, 0, 10) == 0\n    assert range_check(11, 0, 10) == 0\n    assert range_check(0, 0, 10) == 1\n    assert range_check(10, 0, 10) == 1"
    ),
    "27. Saturating Arithmetic": (
        "def saturate_add(a, b, limit):\n    sum_val = a + b\n    if sum_val > limit:\n        return limit\n    if sum_val < 0:\n        return 0\n    return sum_val",
        "def test():\n    assert saturate_add(5, 3, 10) == 8\n    assert saturate_add(8, 5, 10) == 10\n    assert saturate_add(-5, 3, 10) == 0\n    assert saturate_add(10, 10, 15) == 15\n    assert saturate_add(0, 0, 10) == 0"
    ),
    "28. Distance Squared": (
        "def dist_sq(x1, y1, x2, y2):\n    dx = x2 - x1\n    dy = y2 - y1\n    return dx * dx + dy * dy",
        "def test():\n    assert dist_sq(0, 0, 3, 4) == 25\n    assert dist_sq(1, 1, 4, 5) == 25\n    assert dist_sq(0, 0, 0, 0) == 0\n    assert dist_sq(2, 3, 5, 7) == 25\n    assert dist_sq(10, 10, 13, 14) == 25"
    ),
    "29. Weighted Average": (
        "def weighted_avg(v1, w1, v2, w2):\n    total_weight = w1 + w2\n    if total_weight == 0:\n        return 0\n    weighted_sum = v1 * w1 + v2 * w2\n    return weighted_sum / total_weight",
        "def test():\n    assert weighted_avg(10, 1, 20, 1) == 15\n    assert weighted_avg(10, 3, 20, 1) == 12.5\n    assert weighted_avg(100, 2, 50, 2) == 75\n    assert weighted_avg(5, 5, 15, 5) == 10\n    assert weighted_avg(0, 1, 10, 1) == 5"
    ),
    "30. Multi-Stage Pipeline": (
        "def pipeline(x, scale, offset, limit):\n    stage1 = x * scale\n    stage2 = stage1 + offset\n    stage3 = stage2 >> 2\n    if stage3 > limit:\n        return limit\n    return stage3",
        "def test():\n    assert pipeline(4, 2, 8, 10) == 4\n    assert pipeline(10, 3, 10, 20) == 10\n    assert pipeline(8, 4, 0, 100) == 8\n    assert pipeline(16, 1, 0, 5) == 4\n    assert pipeline(5, 5, 15, 15) == 10"
    )
}
