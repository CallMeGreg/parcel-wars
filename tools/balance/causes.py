#!/usr/bin/env python3
"""What decides whether a wave is survived? Fits the chance of falling to the size of the squad, its firepower and the harm on their belt.

    tools/balance/causes.py runs.json [first wave]     runs.json comes from balance.py --json

Each number says how much the odds of falling change from a low (25 %) to a high (75 %) value of that cause, all else being equal.
"""
import json, sys
import numpy as np
from scipy.optimize import minimize

runs = [r for group in json.load(open(sys.argv[1])).values() for r in group]
first = int(sys.argv[2]) if len(sys.argv) > 2 else 11
for lo, hi in [(first, 14), (15, 15), (16, 19), (20, 20)]:
    X, y = [], []
    for r in runs:
        for row in r["rows"]:
            if lo <= row[0] <= hi:
                X.append([row[1], row[10], row[11], row[0]])
                y.append(1.0 if row[2] == 0 else 0.0)
    X, y = np.array(X, float), np.array(y)
    if len(y) < 40 or y.sum() < 5:
        print(f"waves {lo}-{hi}: too few ({len(y)} played, {int(y.sum())} fell)")
        continue
    mean, sd = X.mean(0), X.std(0) + 1e-9
    Z = np.c_[np.ones(len(y)), (X - mean) / sd]
    f = lambda b: np.sum(np.logaddexp(0, Z @ b) - y * (Z @ b)) + 0.05 * np.sum(b[1:] ** 2)
    b = minimize(f, np.zeros(Z.shape[1])).x
    span = (np.quantile(X, .75, axis=0) - np.quantile(X, .25, axis=0)) / sd
    odds = np.exp(b[1:] * span)
    print(f"waves {lo:2d}-{hi:2d}: {len(y):5d} played, {100 * y.mean():4.1f}% fell   odds from low to high:  people x{odds[0]:.2f}   firepower x{odds[1]:.2f}   "
          f"their belt x{odds[2]:.2f}   (their belt: {np.quantile(X[:, 2], .25):.0f} to {np.quantile(X[:, 2], .75):.0f})")
