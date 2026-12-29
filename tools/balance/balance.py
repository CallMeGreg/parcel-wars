#!/usr/bin/env python3
"""Plays many runs with bots and prints what happened. The bots use the game's own simulation.

    tools/balance/balance.py                          the standard table: who gets how far
    tools/balance/balance.py --runs 200 mind=both     one group, wave by wave
    tools/balance/balance.py --json out.json          keep the raw runs

Options of a group (mind=, hands=, stamps=, tier=, captain=, chaos=, guided=, late=) are explained in game/tests/balance.gd.
"""
import argparse, json, os, pathlib, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

ROOT = pathlib.Path(__file__).resolve().parents[2]
GODOT = os.environ.get("GODOT") or str(pathlib.Path.home() / "Library/Caches/parcel-wars/Godot.app/Contents/MacOS/Godot")
GROUPS = [
    ("first run, picks at random", "mind=random hands=0.35 stamps=0 tier=0 guided=1"),
    ("good hands, no stamps, own belt only", "mind=self hands=0.8 stamps=0 tier=2"),
    ("good hands, full album, own belt only", "mind=self hands=0.8 stamps=3 tier=6"),
    ("good hands, full album, both belts", "mind=both hands=0.8 stamps=3 tier=6"),
]


def play(options, runs, workers=8, seed=1):
    share = [runs // workers + (1 if i < runs % workers else 0) for i in range(workers)]
    jobs, at = [], seed
    for n in share:
        if n:
            jobs.append((at, n))
            at += n

    def job(j):
        # --quit-after: a script error would otherwise leave the process waiting for ever
        cmd = [GODOT, "--headless", "--path", str(ROOT / "game"), "--quit-after", "300", "-s", "tests/balance.gd", "--"]
        cmd += [f"--{o}" for o in options.split()] + [f"--seed={j[0]}", f"--runs={j[1]}"]
        done = subprocess.run(cmd, capture_output=True, text=True)
        out = done.stdout
        for line in (out + done.stderr).splitlines():
            if "SCRIPT ERROR" in line or "WARNING" in line:
                print("   ", line, file=sys.stderr)
        return [json.loads(l[4:]) for l in out.splitlines() if l.startswith("RUN ")]

    with ThreadPoolExecutor(workers) as pool:
        return [r for part in pool.map(job, jobs) for r in part]


def quantile(values, q):
    values = sorted(values)
    return values[min(int(q * len(values)), len(values) - 1)] if values else 0


def summary(name, runs):
    reach = [r["wave"] for r in runs]
    wins = sum(r["won"] for r in runs)
    print(f"{name:42s} n={len(runs):4d}  wins {100 * wins / max(len(runs), 1):5.1f}%   falls at wave: "
          f"10% {quantile(reach, .1):2d}  half {quantile(reach, .5):2d}  90% {quantile(reach, .9):2d}")


def waves(runs):
    print("wave  alive  fell   people before>after   lost  kills  secs  coins  signed theirs denied  arms  harm")
    for w in range(1, 21):
        rows = [row for r in runs for row in r["rows"] if row[0] == w]
        if not rows:
            break
        fell = sum(1 for r in runs if r["wave"] == w and not r["won"])
        m = lambda i: sum(row[i] for row in rows) / len(rows)
        print(f"{w:4d}  {len(rows):5d}  {100 * fell / len(rows):4.0f}%   {m(1):6.1f} > {m(2):5.1f}        {m(4):5.1f}  {m(3):5.0f}  {m(5):4.0f}  {m(6):5.1f}   "
              f"{m(7):4.2f}   {m(8):4.2f}   {m(9):4.2f}  {m(10):5.2f} {m(11):5.1f}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--runs", type=int, default=80)
    ap.add_argument("--workers", type=int, default=8)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--json")
    ap.add_argument("group", nargs="*")
    a = ap.parse_args()
    kept = {}
    for name, options in ([(" ".join(a.group), " ".join(a.group))] if a.group else GROUPS):
        runs = play(options, a.runs, a.workers, a.seed)
        summary(name, runs)
        if a.group:
            waves(runs)
        kept[name] = runs
    if a.json:
        pathlib.Path(a.json).write_text(json.dumps(kept))
