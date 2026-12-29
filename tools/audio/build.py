"""Builds the soundtrack and all sound effects of Parcel Wars from nothing but arithmetic.

    build.py                      everything
    build.py music [name ...]     all music, or some pieces (title depot wave_first ... boss_final jingles)
    build.py sfx [name ...]       all effects, or some of them

The same source always gives the same bytes. The manifest is brought up to date for whatever was built.
"""
import importlib
import json
import os
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

for lib in ("OMP", "OPENBLAS", "VECLIB_MAXIMUM", "MKL"):
    os.environ.setdefault(f"{lib}_NUM_THREADS", "1")
sys.path.insert(0, str(Path(__file__).parent))

import sfx
from synth.dsp import SR, write_ogg, write_wav

OUT = Path(__file__).resolve().parents[2] / "game/assets/audio"
MANIFEST = OUT / "manifest.json"

PIECES = ["title", "depot", "wave_first", "wave_express", "wave_night", "wave_dead", "boss", "boss_final", "win_wave", "lose", "victory",
    "boss_intro"]
JINGLES = PIECES[8:]
STINGS = ["win_wave", "lose", "boss_intro"]  # played over whatever is running, so they are listed among the effects as well
# Vorbis quality: more for what is heard in calm moments, less for the urgent layers that play under a lot of noise
QUALITY = {"title": 4.5, "depot": 4.5, "base": 4.0, "heat": 3.5, "chaos": 3.5}
LONG = 0.95  # effects longer than this many seconds are stored as Ogg


def build_piece(name):
    start = time.time()
    source = importlib.import_module("music." + ("jingles" if name in JINGLES else name))
    song, stems = getattr(source, name if name in JINGLES else "build")()
    entries = {}
    for stem, x in stems.items():
        key = name if len(stems) == 1 else f"{name}_{stem}"
        write_ogg(OUT / f"music/{key}.ogg", x, QUALITY.get(name, QUALITY[stem]))
        entries[key] = {"file": f"music/{key}.ogg", "bpm": song.bpm, "loop": song.loop, "seconds": round(x.shape[1] / SR, 5), "gain_db": 0}
        if song.loop:
            entries[key]["bars"] = song.bars
        if len(stems) > 1:  # both halves can open a wave
            entries[key]["starts"] = [0, round(x.shape[1] / SR / 2, 5)]
    return name, entries, f"{', '.join(song.report)}   ({time.time() - start:.0f} s)"


def build_effect(name):
    e = sfx.EFFECTS[name]
    takes, gain = sfx.render(name)
    files = []
    for i, x in enumerate(takes):
        kind = "ogg" if len(x) / SR > LONG and not (e.loop and len(x) / SR < 1.6) else "wav"
        file = f"sfx/{name}_{i + 1}.{kind}" if e.takes > 1 else f"sfx/{name}.{kind}"
        if kind == "ogg":
            write_ogg(OUT / file, x, 5.0)
        else:
            write_wav(OUT / file, x)
        files.append(file)
    entry = {"files": files, "gain_db": round(gain, 1), "max": e.most, "pitch": e.pitch}
    return name, entry | ({"loop": True} if e.loop else {})


def main(args):
    what, names = (args[0], args[1:]) if args else ("all", [])
    if what not in ("all", "music", "sfx"):
        sys.exit(__doc__)
    (OUT / "music").mkdir(parents=True, exist_ok=True)
    (OUT / "sfx").mkdir(exist_ok=True)
    old = json.loads(MANIFEST.read_text()) if MANIFEST.exists() else {"music": {}, "sfx": {}}
    pieces = [p for n in names for p in (JINGLES if n == "jingles" else [n])] or PIECES if what != "sfx" else []
    effects = (names or list(sfx.EFFECTS)) if what != "music" else []
    for n in [p for p in pieces if p not in PIECES] + [e for e in effects if e not in sfx.EFFECTS]:
        sys.exit(f"unknown: {n}")
    with ProcessPoolExecutor(max(1, min(6, (os.cpu_count() or 2) - 2))) as pool:
        for name, entries, report in pool.map(build_piece, pieces):
            old["music"].update(entries)
            print(f"{name:13s} {report}", flush=True)
        for name, entry in pool.map(build_effect, effects, chunksize=4):
            old["sfx"][name] = entry
    if effects:
        print(f"{len(effects)} effects, {sum(len(old['sfx'][e]['files']) for e in effects)} files")
    order = [k for p in PIECES for k in (p, f"{p}_base", f"{p}_heat", f"{p}_chaos")]
    manifest = {"music": {k: old["music"][k] for k in order if k in old["music"]},
                "sfx": {k: old["sfx"][k] for k in sfx.EFFECTS if k in old["sfx"]}}
    for k in STINGS:
        if k in manifest["music"]:
            manifest["sfx"][k] = {"files": [manifest["music"][k]["file"]], "gain_db": 0, "max": 1, "pitch": 0}
    wanted = {e["file"] for e in manifest["music"].values()} | {f for e in manifest["sfx"].values() for f in e["files"]}
    for path in [*OUT.glob("music/*.*"), *OUT.glob("sfx/*.*")]:  # drop files of effects that were renamed or changed format
        rel = path.relative_to(OUT).as_posix()
        if path.suffix in (".ogg", ".wav") and rel not in wanted:
            path.unlink()
    lines = [f'    {json.dumps(k)}: {json.dumps(v)}' for k, v in manifest["music"].items()], [f'    {json.dumps(k)}: {json.dumps(v)}'
        for k, v in manifest["sfx"].items()]
    MANIFEST.write_text('{\n  "music": {\n' + ",\n".join(lines[0]) + '\n  },\n  "sfx": {\n' + ",\n".join(lines[1]) + "\n  }\n}\n")
    print(f"{sum((OUT / f).stat().st_size for f in wanted) / 2 ** 20:.2f} MB in {OUT}")


if __name__ == "__main__":
    main(sys.argv[1:])
