"""Compares tests/bin/scipy_cases against SciPy (or NumPy/stdlib where SciPy has no equivalent)."""

import math
import subprocess
import sys

import numpy as np
from scipy.optimize import brentq, minimize_scalar

out = subprocess.run(["tests/bin/scipy_cases"], capture_output=True, text=True, check=True).stdout
ada = dict(line.split() for line in out.splitlines())

primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]
root = brentq(lambda x: math.cos(x) - x, 0.0, 1.0, xtol=1e-15)
x = minimize_scalar(lambda x: (10 * x - 373) ** 2, bounds=(-100, 100), method="bounded").x
bowl_min = min((math.floor(x), math.ceil(x)), key=lambda n: (10 * n - 373) ** 2)

checks = {
    "binary_search": int(ada["binary_search"]) == np.searchsorted(primes, 19) + 1,
    "integer_sqrt": int(ada["integer_sqrt"]) == math.isqrt(2_000_000_000),
    "ternary_search": int(ada["ternary_search"]) == bowl_min,
    "bisection": float(ada["bisection_lo"]) - 1e-15 <= root <= float(ada["bisection_hi"]) + 1e-15,
}

for name, ok in checks.items():
    print(("ok   " if ok else "FAIL ") + name)
sys.exit(0 if all(checks.values()) else 1)
