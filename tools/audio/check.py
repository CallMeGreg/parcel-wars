"""Checks the finished files, not the code that made them.

    check.py          everything; ends with an error if anything is wrong

What is checked: every name the game asks for, files against manifest and back, formats, lengths, whole bars, equal stems, loop seams,
true peaks and loudness of what is really played together, the beat, phone speakers, DC and edges of the effects, their place over the
music, and the total size.
"""
import json
import sys
from pathlib import Path

import numpy as np
import pyloudnorm
import soundfile as sf
from scipy import signal

sys.path.insert(0, str(Path(__file__).parent))
from synth.dsp import SR, hp, punch, to_db, true_peak_db

OUT = Path(__file__).resolve().parents[2] / "game/assets/audio"
ZONES = ("first", "express", "night", "dead")
LAYERS = ("base", "heat", "chaos")
# name: shortest and longest length in seconds, loudness in LUFS. The fight is louder than the shop, and a boss louder than the fight.
LOOPS = {"title": (45, 70, -18), "depot": (60, 80, -20), "boss": (35, 50, -14.8), "boss_final": (40, 55, -14.5)}
WAVE = (24, 30)
MIXES = {"base": -16.5, "base+heat": -14.8, "all": -13}  # what can be heard of a wave's stems at once
SHORT = {"win_wave": (1.5, 3), "lose": (3, 5), "victory": (12, 20), "boss_intro": (2, 3.2)}
STINGS = ("win_wave", "lose", "boss_intro")  # short pieces that are also listed among the effects
EFFECTS = """shot*4 hit*4 pop*5 clink*3 miss*2 lost*3 hat_lost*2 join*3 gate_up gate gate_them box_hit*4 open*2 unclaimed courier delivered denied stolen
    dropped boom_small*3 boom_big*2 coin*3 coin_got*3 throw*2 land*2 snipe*2 beam rocket*2 burn freeze gold door honk*3 roller warn last_stand shove
    revive*2 doll*2 drum*2 copter boss_step*2 boss_roar*2 boss_hurt*3 boss_phase boss_fall forklift_charge truck_horn carrier_beam thief slam
    chaos_ready chaos_start chaos_end chaos_slow tap*2 back stamp*2 tape*2 paper*2 cash*2 no buy sell shuffle slot*2 punch card_full reward count
    unlock star go""".split()
TOTAL_MB = 12.0  # of 1024 * 1024 bytes

problems, lines = [], []


def expect(ok, text):
    if not ok:
        problems.append(text)
    return ok


def load(file):
    x, rate = sf.read(OUT / file, always_2d=True)
    expect(rate == SR, f"{file}: {rate} Hz")
    return x.T


def lufs(x):
    x = np.atleast_2d(x)
    return pyloudnorm.Meter(SR).integrated_loudness((x if len(x) == 2 else np.concatenate([x, x])).T)


def seam(x):
    """The way from the last sample back to the first. Returns the step across the seam against the largest step in the 5 ms around it
    (a click would stand alone, far above 1; a drum on the first beat brings its neighbours along), and how unusual the change of the
    short-term spectrum across the seam is for this piece (percentile)."""
    m = x.mean(0)
    n, near = len(m), SR // 200
    step = np.abs(np.diff(hp(np.concatenate([m[-SR:], m[:SR]]), 3000)))[SR - near:SR + near]
    here = step[near - 2:near + 1].max()
    around = max(np.delete(step, slice(near - 2, near + 1)).max(), 2e-3)  # what is smaller, -54 dB, is no click in quiet music either
    size = 1024

    def shape(at):
        s = np.abs(np.fft.rfft(m[(np.arange(size) + at) % n] * np.hanning(size))) ** 2
        return 10 * np.log10(np.add.reduceat(s, np.unique(np.geomspace(2, size // 2 - 1, 18).astype(int))) + 1e-9)

    jump = lambda at: np.abs(shape(at) - shape(at - size)).mean()
    others = [jump(int(a)) for a in np.linspace(size, n - size, 400)]
    return here / around, (np.array(others) < jump(0)).mean() * 100


def beat_error(x, bpm):
    """Where the onsets are that belong to the quarter notes: the median distance in milliseconds."""
    s = np.abs(signal.stft(np.concatenate([x[:, -SR:], x, x[:, :SR]], axis=1).mean(0), SR, nperseg=512, noverlap=512 - 64, boundary=None)[2])
    rise = np.maximum(0, np.diff(np.log1p(60 * s), axis=1)).sum(0)
    t = (np.arange(len(rise)) * 64 + 256 + 64) / SR - 1
    off = []
    for beat in np.arange(0, x.shape[1] / SR - .01, 60 / bpm):
        near = np.abs(t - beat) < .045
        w = np.maximum(0, rise[near] - np.median(rise)) ** 2
        if w.sum() > 0:
            off.append(((t[near] - beat) * w).sum() / w.sum())
    return float(np.median(off) * 1000)


def check_music(entries):
    names = [*LOOPS, *SHORT, *(f"wave_{z}_{s}" for z in ZONES for s in LAYERS)]
    expect(set(names) == set(entries), f"music names differ: {set(names) ^ set(entries)}")
    audio = {}
    for name in names:
        if name not in entries or not expect((OUT / entries[name]["file"]).exists(), f"{name}: no file"):
            continue
        e, info = entries[name], sf.info(OUT / entries[name]["file"])
        expect(info.format == "OGG" and info.subtype == "VORBIS" and info.channels == 2 and info.samplerate == SR,
            f"{name}: {info.format} {info.subtype} {info.channels} ch")
        audio[name] = x = load(e["file"])
        expect(abs(x.shape[1] / SR - e["seconds"]) < 1e-4, f"{name}: {x.shape[1] / SR:.5f} s, manifest says {e['seconds']}")
        expect(e["loop"] == (name not in SHORT), f"{name}: loop flag")
        if e["loop"]:
            bars = x.shape[1] / (SR * 240 / e["bpm"])
            expect(abs(bars - round(bars)) * SR * 240 / e["bpm"] < .5, f"{name}: {bars:.5f} bars")
    for name in [*LOOPS, *(f"wave_{z}_base" for z in ZONES)]:
        if name in audio:
            low, high, target = LOOPS.get(name, (*WAVE, MIXES["base"]))
            together(name, audio[name], target, low, high, entries[name]["bpm"], seam(audio[name]))
    for z in ZONES:
        x = [audio.get(f"wave_{z}_{s}") for s in LAYERS]
        if any(y is None for y in x) or not expect(len({y.shape for y in x}) == 1, f"wave_{z}: stems differ in length"):
            continue
        for s, y in zip(LAYERS[1:], x[1:]):
            a, b = seam(y)
            expect(a < 1.5 and b < 99.6, f"wave_{z}_{s}: seam {a:.2f} {b:.1f}")
        bpm = entries[f"wave_{z}_base"]["bpm"]
        together(f"wave_{z} base+heat", x[0] + x[1], MIXES["base+heat"], *WAVE, bpm, seam(x[0] + x[1]))
        together(f"wave_{z} all", x[0] + x[1] + x[2], MIXES["all"], *WAVE, bpm, seam(sum(x)))
        expect(true_peak_db(x[0] + x[2]) < -1, f"wave_{z}: base+chaos peaks at {true_peak_db(x[0] + x[2]):.1f}")
    for name, (low, high) in SHORT.items():
        if name in audio:
            x = audio[name]
            expect(np.abs(x[:, -20:]).max() < .003, f"{name}: does not end in silence")
            together(name, x, None, low, high, None, None)
    return audio


def together(name, x, target, low, high, bpm, join):
    """What the player hears at once: one line of the table."""
    seconds, loud, peak, phone = x.shape[1] / SR, lufs(x), true_peak_db(x), lufs(hp(x, 250, 4))
    line = f"{name:26s}{seconds:7.2f} s {loud:6.1f} LUFS {peak:6.1f} dBTP   phone {phone - loud:5.1f} LU   mono {lufs(x.mean(0)) - loud:5.1f} LU"
    expect(low <= seconds <= high, f"{name}: {seconds:.1f} s long")
    expect(peak < -1, f"{name}: true peak {peak:.2f} dBTP")
    expect(phone - loud > -4, f"{name}: loses {loud - phone:.1f} LU on a phone")
    expect(abs(x.mean()) < .002, f"{name}: DC {x.mean():.4f}")
    if target is not None:
        expect(abs(loud - target) < .5, f"{name}: {loud:.1f} LUFS instead of {target}")
    if join:
        line += f"   seam {join[0]:4.2f} {join[1]:5.1f} %"
        expect(join[0] < 1.5 and join[1] < 99.6, f"{name}: seam {join[0]:.2f} {join[1]:.1f}")
    if bpm and bpm >= 120:  # the slower ones lean back on purpose
        off = beat_error(x, bpm)
        line += f"   beat {off:+5.1f} ms"
        expect(abs(off) < 14, f"{name}: {off:.1f} ms off the beat")
    lines.append(line)


def check_effects(entries, audio):
    wanted = {e.partition("*")[0]: int(e.partition("*")[2] or 1) for e in EFFECTS}
    expect(set(wanted) | set(STINGS) == set(entries), f"effect names differ: {(set(wanted) | set(STINGS)) ^ set(entries)}")
    for name in STINGS:
        expect(entries.get(name, {}).get("files") == [f"music/{name}.ogg"], f"{name}: not listed among the effects")
    music = lufs(audio["wave_first_base"]) if "wave_first_base" in audio else MIXES["base"]
    for name, takes in wanted.items():
        e = entries.get(name)
        if not e:
            continue
        expect(len(e["files"]) == takes, f"{name}: {len(e['files'])} variants instead of {takes}")
        expect({"gain_db", "max", "pitch"} <= set(e), f"{name}: fields missing")
        sizes, places = [], []
        for file in e["files"]:
            if not expect((OUT / file).exists(), f"{file}: missing"):
                continue
            info, x = sf.info(OUT / file), load(file)[0]
            expect(info.channels == 1, f"{file}: not mono")
            wav = info.format == "WAV" and info.subtype == "PCM_16"
            expect(wav or (info.format == "OGG" and info.duration > .9), f"{file}: {info.format} {info.subtype}, {info.duration:.2f} s")
            expect(info.duration <= 1.6 or not wav, f"{file}: {info.duration:.2f} s as WAV")
            expect(abs(x.mean()) < .002, f"{file}: DC {x.mean():.4f}")
            if e.get("loop"):
                a, b = seam(np.stack([x, x]))
                expect(a < 1.5 and b < 99.6, f"{file}: seam {a:.2f} {b:.1f}")
            else:
                edge = max(abs(x[0]), abs(x[-1])) / np.abs(x).max()
                expect(edge < .02, f"{file}: starts or ends with a step of {edge:.3f}")
            peak = float(to_db(np.abs(x).max()))
            expect(peak <= -.5, f"{file}: peak {peak:.1f} dBFS")
            expect(peak + e["gain_db"] <= -.3, f"{file}: would peak at {peak + e['gain_db']:.1f} dBFS in the game")
            sizes.append(info.duration), places.append(punch(x) + e["gain_db"])
        level = np.mean(places)
        lines.append(f"{name:18s}{takes} x {np.mean(sizes):4.2f} s   gain {e['gain_db']:6.1f} dB   "
                     f"plays at {level:6.1f} dB, {level - music:+5.1f} against the music")
        expect(np.ptp(places) < 1.5, f"{name}: variants differ by {np.ptp(places):.1f} dB")
        if name in ("shot", "hit"):
            expect(level < music - 8, f"{name}: too loud over the music")
            expect(max(sizes) < .08, f"{name}: too long for twelve a second")


def main():
    manifest = json.loads((OUT / "manifest.json").read_text())
    audio = check_music(manifest["music"])
    lines.append("")
    check_effects(manifest["sfx"], audio)
    listed = {e["file"] for e in manifest["music"].values()} | {f for e in manifest["sfx"].values() for f in e["files"]}
    found = {p.relative_to(OUT).as_posix() for p in OUT.rglob("*") if p.is_file() and p.suffix not in (".import", ".uid")
        and p.name != ".DS_Store"} - {"manifest.json"}
    expect(listed == found, f"files and manifest differ: {sorted(listed ^ found)[:8]}")
    size = sum((OUT / f).stat().st_size for f in found) / 2 ** 20
    expect(size <= TOTAL_MB, f"{size:.2f} MB is too much")
    print("\n".join(lines))
    print(f"\n{len(listed)} files, {size:.2f} MB")
    if problems:
        print(f"\n{len(problems)} PROBLEMS\n  " + "\n  ".join(problems))
        return 1
    print("All checks passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
