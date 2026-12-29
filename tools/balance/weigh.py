#!/usr/bin/env python3
"""Weighs every parcel on both belts at three points of a run: how many people more or fewer are left after a wave with it.

    tools/balance/weigh.py [--runs 24] [--copies 0] [--waves 8,13,18] [--ids coffee,hats]

The numbers are per copy; --copies 0 stacks as many as a parcel holds at that point. Positive numbers are good for the player. A parcel that is +8 for you and -2 for them is one to take; one that is +1 and +6 is one to leave.
"""
import argparse, json, re, subprocess
from concurrent.futures import ThreadPoolExecutor
from balance import GODOT, ROOT


def weigh(wave, side, ids, copies, runs, extra=""):
    cmd = [GODOT, "--headless", "--path", str(ROOT / "game"), "--quit-after", "300", "-s", "tests/weigh.gd", "--", f"--wave={wave}",
           f"--side={side}", f"--ids={','.join(ids)}", f"--copies={copies}", f"--runs={runs}", f"--extra={extra}"]
    done = subprocess.run(cmd, capture_output=True, text=True)
    if "SCRIPT ERROR" in done.stdout + done.stderr:
        print((done.stdout + done.stderr)[:2000])
    return [json.loads(l[7:]) for l in done.stdout.splitlines() if l.startswith("WEIGHT ")]


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--runs", type=int, default=24)
    ap.add_argument("--copies", type=int, default=0)
    ap.add_argument("--waves", default="8,13,18")
    ap.add_argument("--ids", default="")
    a = ap.parse_args()
    content = (ROOT / "game/src/core/content.gd").read_text()
    table = content[content.index("const PARCELS"):content.index("## What arrives")]
    ids = a.ids.split(",") if a.ids else [i for i in re.findall(r"^\t(\w+) = \{name", table, re.M) if i not in ("sticker", "mirror", "ticking", "chain", "empty")]
    waves = [int(w) for w in a.waves.split(",")]
    jobs = [(w, s, chunk) for w in waves for s in ("you", "them") for chunk in [["none"]] + [ids[i:i + 4] for i in range(0, len(ids), 4)]]
    with ThreadPoolExecutor(8) as pool:
        rows = [r for part in pool.map(lambda j: weigh(*j, a.copies, a.runs), jobs) for r in part]
    got = {(r["id"], r["side"], r["wave"]): r for r in rows}
    print(f"{a.runs} waves each. Without it: " + ", ".join(f"wave {w}: {got[('none', 'you', w)]['left']:.1f} left, {100 * got[('none', 'you', w)]['won']:.0f}% survive" for w in waves))
    print(f"{'':12s}" + "".join(f"   you {w:2d}  them {w:2d}" for w in waves))
    for i in ids:
        line = f"{i:12s}"
        for w in waves:
            for s in ("you", "them"):
                r = got.get((i, s, w))
                line += f"  {(r['left'] - got[('none', s, w)]['left']) / r['copies']:+6.1f}" if r else "       ?"
        print(line)
