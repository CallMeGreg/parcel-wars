"""Wave music for Overnight: neon, rain, and everybody chasing everybody. A late police series with a drum line. G dorian, 144 BPM."""
from synth import drums as d
from synth import tones as t
from synth.score import Song, bass_line, echo, melody, pool, shift, snare_voice, tenor_line

from .theme import MINOR_RIFF, MINOR_RIFF_2, SECTION, chug

THEME = """G4:3 D4:3 >Bb4:8.n r:2 | D5:4 Bb4:2 A4:2 G4:2 >B4:2 A4:4 | A4:3 E4:3 >C5:8.n r:2 | E5:4 C5:2 Bb4:2 A4:2 F#4:2 G4:4 |
    G4:3 D4:3 >Bb4:8.n r:2 | D5:4 Bb4:2 A4:2 Bb4:2 D5:2 >F5:4 | Eb5:3 C5:3 >G5:6 Eb5:4 | D5:4 B4:2 Bb4:2 A4:2 F#4:2 G4:4"""
# Gm9 | Gm D7 | C9 | C9 D7 Gm | Gm9 | Bb Bb7 | Cm7 | D7 Gm

STREET = """r:4 G4:2 Bb4:2 D5:8 | F5:4 D5:4 Bb4:6 r:2 | r:4 F#4:2 A4:2 C5:8 | F5:4 C5:4 A4:6 r:2 | r:4 Eb4:2 G4:2 Bb4:8 | D5:4 Bb4:4 G4:6 r:2 |
    C5:6 Bb4:2 A4:4 Eb5:4 | D5:10 r:6"""
# Ebmaj9 | Ebmaj9 | D7#9 | D7#9 | Cm9 | Cm9 | Am7b5 | D7#9

LINE = """>G1:3 G2:1 r:2 F2:1 G2:1 r:2 Bb1:1 B1:1 >C2:2 D2:1 F2:1 | >G1:3 G2:1 r:2 F2:1 G2:1 >D2:3 D3:1 r:1 C3:1 A2:1 F#2:1 |
    >C2:3 C3:1 r:2 Bb2:1 C3:1 r:2 G1:1 A1:1 >Bb1:2 B1:1 C2:1 |
    >C2:3 C3:1 r:2 Bb2:1 C3:1 >D2:3 F#2:1 >G1:2 r:1 F1:1 | >G1:3 G2:1 r:2 F2:1 G2:1 r:2 Bb1:1 B1:1 >C2:2 D2:1 F2:1 |
    >Bb1:3 Bb2:1 r:2 F2:1 Bb2:1 >Bb1:3 Ab2:1 r:1 F2:1 D2:1 Bb1:1 |
    >Eb2:3 Eb3:1 r:2 Bb2:1 Eb3:1 >C2:3 C3:1 r:1 G2:1 Eb2:1 C2:1 | >D2:3 D3:1 r:2 C3:1 D3:1 >D2:3 F#2:1 >G1:2 r:2 |
    >Eb2:2 r:4 Eb2:1 Eb3:1./ r:2 Bb1:2 D2:2 Eb2:2 | >Eb2:2 r:4 Eb2:1 Eb3:1./ r:2 G2:1 F2:1 Eb2:2 Eb2:2 |
    >D2:2 r:4 D2:1 D3:1./ r:2 A1:2 C2:2 D2:2 | >D2:2 r:4 D2:1 D3:1./ r:2 F#2:1 A2:1 C3:2 D3:2 |
    >C2:2 r:4 C2:1 C3:1./ r:2 G1:2 Bb1:2 C2:2 | >C2:2 r:4 C2:1 C3:1./ r:2 Eb2:1 D2:1 C2:2 Bb1:2 | >A1:2 r:4 A1:1 A2:1./ r:2 Eb2:2 G2:2 A2:2 |
    >D2:2 r:2 D2:2 r:2 >D2:1 r:1 F#2:1 A2:1 C3:1 D3:1 F3:1 F#3:1"""

CHORDS = {"Gm9": "F3+A3+Bb3+D4", "D7": "F#3+C4+F4", "D9": "F#3+C4+E4", "C9": "E3+Bb3+D4", "Bb": "F3+A3+C4+D4", "Bb7": "Ab3+C4+D4+F4",
    "Cm7": "G3+Bb3+Eb4", "Eb9": "G3+Bb3+D4+F4",
          "Cm9": "Eb3+G3+Bb3+D4", "Am7b5": "G3+C4+Eb4", "Gm": "G3+Bb3+D4"}
FORM = "Gm9/Gm9 Gm9/D9 C9/C9 C9/D9 Gm9/Gm9 Bb/Bb7 Eb9/Cm7 D9/Gm Eb9/Eb9 Eb9/Eb9 D9/D9 D7/D7 Cm7/Cm7 Cm9/Cm9 Am7b5/Am7b5 D7/D7"
ROOTS = "G2 G2/D2 C3 C3/C3/D3/G2 G2 Bb2 Eb3/C3 D3/D3/D3/G2 Eb3 Eb3 D3 D3 C3 C3 A2o D3"


def comp(shape, bars=FORM):
    return " | ".join(shape.format(a=CHORDS[a], b=CHORDS[b]) for a, b in (bar.split("/") for bar in bars.split()))


CLAV = {"Gm9": "G3 Bb3 D4 F4", "D7": "F#3 A3 C4 F4", "D9": "F#3 A3 C4 E4", "C9": "G3 Bb3 C4 E4", "Bb": "F3 A3 Bb3 D4", "Bb7": "F3 Ab3 Bb3 D4",
    "Cm7": "G3 Bb3 C4 Eb4", "Eb9": "G3 Bb3 D4 F4", "Cm9": "G3 Bb3 C4 Eb4",
        "Am7b5": "G3 A3 C4 Eb4", "Gm": "G3 Bb3 D4 G4"}


def clav_part(bars=FORM):
    """Two hands on a clavinet: a chord tone on the pushes, the left hand mutes in between."""
    out = []
    for i, bar in enumerate(bars.split()):
        a, b = (CLAV[c].split() for c in bar.split("/"))
        out.append(f"r:2 {a[2]}+{a[3]}:1 {a[0]}:1.m r:1 {a[1]}:1.m >{a[2]}+{a[3]}:1 r:1 {b[0]}:1.m {b[0]}:1.m >{b[2]}+{b[3]}:1 r:1 {b[1]}:1.m " +
                   (f"{b[2]}:1 {b[3]}:1 r:1" if i % 2 else f"r:1 {b[2]}+{b[3]}:1 {b[0]}:1.m"))
    return " | ".join(out)


BRASS = """r:14 >F4+Bb4+D5:2.f | r:6 F4+Bb4+D5:1 r:3 >F#4+A4+E5:4.f r:2 | r:14 >E4+Bb4+D5:2.f |
    r:6 E4+Bb4+D5:1 r:1 >F#4+A4+E5:2 r:2 >G4+Bb4+D5:2 r:2 | r:14 >F4+Bb4+D5:2.f |
    >F4+A4+D5:1 r:1 F4+A4+D5:1 r:5 F4+Ab4+D5:7.c r:1 | >G4+Bb4+Eb5:2 r:4 >G4+Bb4+Eb5:2 >G4+Bb4+Eb5:2 r:4 >G4+Bb4+Eb5:2 |
    >F#4+A4+E5:1 r:1 F#4+A4+E5:1 r:1 F#4+A4+E5:2 r:2 F#4+A4+E5:2 r:2 >G4+Bb4+D5:3.f r:1 |
    G4+Bb4+D5:15.c r:1 | >G4+Bb4+D5:2.f r:4 G4+Bb4+D5:1 r:9 | F#4+A4+C5:15.c r:1 | >F#4+C5+F5:2.f r:4 F#4+C5+F5:1 r:9 | Eb4+G4+Bb4:15.c r:1 |
    >G4+Bb4+D5:2.f r:4 G4+Bb4+D5:1 r:9 |
    >G4+C5+Eb5:3 r:1 >G4+C5+Eb5:1 G4+C5+Eb5:1 r:2 G4+C5+Eb5:7.c r:1 | >F#4+C5+F5:2 r:2 >F#4+C5+F5:2 r:2 >F#4+C5+F5:7.d r:1"""

STRINGS = """r:8 G5:1 A5:1 Bb5:1 C6:1 D6:4 | r:8 A5:1 Bb5:1 C6:1 D6:1 E6:4 | r:8 G5:1 A5:1 Bb5:1 C6:1 E6:4 | r:8 F#5:1 A5:1 C6:1 D6:1 G6:4 |
    r:8 G5:1 A5:1 Bb5:1 C6:1 D6:4 |
    r:8 Ab5:1 Bb5:1 C6:1 D6:1 F6:4 | r:8 G5:1 Bb5:1 C6:1 D6:1 Eb6:4 | r:8 F#5:1 A5:1 C6:1 F6:1 D6:4 |
    Bb5:1 C6:1 D6:1 F6:1 G6:4 F6:1 D6:1 C6:1 Bb5:1 G5:4 | Bb5:1 C6:1 D6:1 F6:1 G6:4 F6:1 D6:1 Bb5:1 G5:1 F5:4 |
    A5:1 C6:1 D6:1 F6:1 F#6:4 F6:1 D6:1 C6:1 A5:1 F#5:4 | A5:1 C6:1 D6:1 F6:1 A6:4 F6:1 D6:1 C6:1 A5:1 D6:4 |
    G5:1 Bb5:1 C6:1 D6:1 Eb6:4 D6:1 C6:1 Bb5:1 G5:1 Eb5:4 | G5:1 Bb5:1 C6:1 D6:1 G6:4 D6:1 C6:1 Bb5:1 G5:1 Bb5:4 |
    A5:1 C6:1 Eb6:1 G6:1 C7:4 G6:1 Eb6:1 C6:1 A5:1 G5:4 | F#5:1 A5:1 C6:1 D6:1 F6:1 F#6:1 A6:1 C7:1 D7:8"""

CHASE = """>G5:2 G5:1 G5:1 D5:2 G5:2 >Bb5:2 G5:1 Bb5:1 >D6:4.f | >F6:2 F6:1 D6:1 F6:2 D6:2 >Bb5:2 D6:1 Bb5:1 >G5:4 |
    >F#5:2 F#5:1 F#5:1 D5:2 F#5:2 >A5:2 F#5:1 A5:1 >C6:4.f |
    >F6:2 F6:1 C6:1 F6:2 C6:2 >A5:2 C6:1 A5:1 >F#5:4 | >Eb5:2 Eb5:1 Eb5:1 C5:2 Eb5:2 >G5:2 Eb5:1 G5:1 >Bb5:4.f |
    >D6:2 D6:1 Bb5:1 D6:2 Bb5:2 >G5:2 Bb5:1 G5:1 >Eb5:4 |
    >C6:3 C6:1 C6:2 Bb5:2 >A5:2 A5:1 A5:1 >Eb6:4 | >D6:2 r:2 >D6:2 r:2 >F6:1 r:1 >D6:1 C6:1 A5:1 C6:1 D6:1 F#6:1"""


def dorian(riff, second=False):
    """The minor riff at home in G; bars 3 and 4 stand on C9, so the sixth is E there. The second voice stays out of the way of #9."""
    bars = shift(riff, 5).split(" | ")
    bars[2], bars[3] = bars[2].replace("Eb", "E"), bars[3].replace("Eb", "E")
    if second:
        bars[1] = bars[1].replace("F#5:2 >F#5:3.f", "D5:2 >D5:3.f")
        bars[7] = bars[7].replace("G5:2 G5:2", "D5:2 D5:2")
    return " | ".join(bars)


def build():
    s = Song("wave_night", 144, 16, swing=.53)
    far = echo(s, 3, .45, 2800)
    s.bus("bass", -20.8, squeeze=3)
    s.bus("bd", -20.8, send={"room": -18}, loose=.0015)
    s.bus("boots", -27.0, send={"room": -9, "plate": -20}, loose=.002)
    s.bus("snare", -23.0, send={"plate": -20}, loose=.002, late=.002)
    s.bus("line", -27.5, place=.10, send={"room": -11}, loose=.003)
    s.bus("hat", -31.5, place=-.48, send={"room": -16}, loose=.003)
    s.bus("ride", -33.0, place=.3, send={"room": -14})
    s.amp("crunch", -25.8, place=-.55, loose=.003)
    s.bus("arp", -29.0, place=.42, send={"plate": -14, far: -15}, loose=.001)
    s.bus("band", -25.0, send={"room": -12, "plate": -14}, loose=.006, squeeze=2)
    s.bus("rhodes", -26.5, send={"plate": -13}, loose=.005, sway=(5.0, .5))
    s.bus("clav", -30.5, place=.55, send={"room": -14}, loose=.004)
    s.bus("vibes", -22.5, place=.08, send={"plate": -10, far: -15}, loose=.005)
    s.bus("harmon", -24.5, place=-.18, send={"plate": -10, far: -14}, loose=.006)
    s.bus("flute", -23.0, place=.05, send={"plate": -9, far: -14}, loose=.004)
    s.bus("pad", -29.5, send={"plate": -9}, width=1.5)
    s.bus("fills", -27.0, send={"room": -9, "plate": -14}, loose=.002)
    s.bus("post", -31.0, send={"room": -9, "plate": -14}, loose=.002)

    s.play("bass", t.moog, LINE, short=.86)
    low, line, ten = bass_line("night-bd", tunes=(56, 64, 74, 88, 104)), snare_voice("night-line", tight=.5), tenor_line("night-ten")
    s.hit("bd", low, "X..xX.x.X..xX..x X..xX.x.X.x.X.xx X..xX.x.X..xX..x X..xX.x.X.xxX.xX", times=4)
    s.hit("boots", pool(d.boots, "night-boots", 6, 3), "X...x...X...x...", times=16)
    s.hit("snare", pool(lambda v, r: d.gated(v, r, tune=188), "night-snare"), "....X.......X...", times=15)
    s.hit("snare", pool(lambda v, r: d.gated(v, r, tune=188), "night-snare"), "....X.......X.xX", bar=15)
    s.hit("line", line, "g.gg.gogg.gg.gog g.gg.gogg.gg.oxo", times=7)
    s.hit("line", line, "g.gg.gogg.gg.gog g.gg.gogx.xxzzzz", bar=14)
    s.hit("hat", pool(d.hat, "night-hat", dark=.6), "xgxgxgxgxgxgxgxx", times=16)
    s.hit("ride", pool(d.ride, "night-ride"), "x...x.x.x...x.x.", times=16)
    s.play("crunch", t.string, chug(ROOTS, "XxxxXxxXxxxxXxxx"), kind="twang", strum=.003)
    arps = " | ".join(" ".join(f"{'>' if i % 4 == 0 else ''}{(CLAV[a] if i < 8 else CLAV[b]).split()[(0, 2, 1, 3)[i % 4]]}:1"
        for i in range(16)) for a, b in (x.split("/") for x in FORM.split()))
    s.play("arp", t.moog, arps, octave=1, cut=420, env=2600, fall=.08, short=.7, square=.9)
    s.hit("hat", pool(lambda v, r: d.hat(v, r, .35, .6), "night-open"), "................ ..............x.", times=8)
    s.play("rhodes", t.rhodes, comp("{a}:5 r:2 <{a}:1 r:2 {b}:2 r:4"), gain=.75, strum=.003)
    s.play("clav", t.string, clav_part(), kind="clav", gain=.75, short=.6)
    notes = melody(THEME)
    call, reply = [n for n in notes if n[0] // 16 % 2 == 0], [n for n in notes if n[0] // 16 % 2 == 1]
    s.play("vibes", t.mallet, call, kind="vibes", gain=.95)
    s.play("vibes", t.mallet, reply, kind="vibes", gain=.45)
    s.play("harmon", t.brass, reply, kind="harmon", gain=.8, short=.93)
    s.play("band", t.brass, THEME, octave=-1, players=SECTION, kind="trombone", short=.88, gain=.95)
    s.play("band", t.brass, STREET, bar=8, octave=-1, players=SECTION, kind="trombone", short=.95, gain=.9)
    s.sing("flute", t.flute, STREET, bar=8, octave=1, glide=.03, scoop=.2)
    s.play("vibes", t.mallet, STREET, bar=8, kind="vibes", gain=.6)
    s.play("pad", t.ensemble, "Bb4+D5+F5:31 r:1 | F#4+A4+C5:31 r:1 | Eb4+G4+Bb4:31 r:1 | G4+C5+Eb5:15 r:1 F#4+A4+C5:15 r:1", bar=8,
           vowel="saw", width=14, attack=.5, gain=.6)
    s.hit("fills", low | ten, "................ ................ ................ ........4..3.21. "
                              "................ ................ ................ ......5.44.33.21", times=2)
    r = s.buses["post"].r
    for bar, step, sound, place in ((7, 14, d.bell(.8, r), .35), (7, 12, d.tape(.42, r), -.5), (3, 14, d.stamp(.8, r), .2),
            (11, 14, d.stamp(.8, r), -.2), (15, 8, d.stamp(1, r), 0)):
        s.sound("post", sound, bar, step, place)

    # --- heat: wah guitar, falling horns, strings on the run, toms
    s.bus("wah", -26.5, "heat", place=-.55, send={"room": -14, "plate": -18}, loose=.003)
    s.bus("corps", -25.5, "heat", place=.05, send={"room": -10, "plate": -20}, loose=.002)
    s.bus("tenors", -26.0, "heat", place=.1, send={"room": -10, "plate": -16}, loose=.002)
    s.bus("horns", -22.5, "heat", send={"room": -12, "plate": -13}, loose=.006, squeeze=2)
    s.bus("tuba", -26.0, "heat", place=-.05, send={"room": -12}, loose=.005)
    s.amp("crunch2", -25.5, "heat", place=.55, loose=.003)
    s.bus("run", -26.5, "heat", send={"plate": -10}, loose=.004, width=1.3)
    s.bus("double", -25.0, "heat", send={"room": -11}, loose=.002)
    s.bus("crash", -28.0, "heat", send={"plate": -14})
    corps = snare_voice("night-corps", tight=.9, tune=205)
    up, down = pool(lambda v, r: t.scratch(v, r, .75), "night-wah1"), pool(lambda v, r: t.scratch(v, r, .35, up=False), "night-wah2")
    s.hit("wah", {"u": (up, .9), "d": (down, .7), "U": (up, 1.0)}, "d.uddudud.uddudu d.uddududuUd.udu", times=8)
    s.hit("corps", corps, "..X..X..X..X..XX ..X..X..X..X.XXX ..X..X..X..X..XX ..X..X..xxxx....", times=4, gain=.85)
    s.hit("corps", corps, "gg.gg.gg.gg.gg..", times=16, gain=.9)
    for bar in (3, 7, 11, 15):
        s.roll("corps", corps, bar, 12, 4, .25, .8)
    s.hit("tenors", ten, "..3..3..2..2..1. ..4..4..3..3..2. ..3..3..2..2..1. 5.5.4.4.3.3.AABB", times=4)
    s.play("horns", t.brass, BRASS, players=SECTION, short=.9)
    s.play("tuba", t.brass, LINE, kind="trombone", short=.8, octave=1, gain=.75)
    s.play("crunch2", t.string, chug(ROOTS, "X..xX..xX..xX.xx"), kind="twang", strum=.003)
    s.play("run", t.ensemble, STRINGS, vowel="saw", width=16, attack=.02, release=.12, gain=.9)
    s.hit("double", low, "..x...x...x...xx", times=16)
    s.hit("double", pool(lambda v, r: d.hat(v, r, .22, .3), "night-disco"), "..X...X...X...X.", times=16)
    s.hit("double", pool(d.clap, "night-clap", people=8), "....x.......x...", times=16)
    s.hit("crash", pool(d.crash, "night-crash", 3, 2), "X............... ................ ................ ................", times=4)

    # --- chaos: car chase
    s.bus("lead", -22.0, "chaos", bands=[("peak", 1300, -2.0, .7), ("peak", 2600, -2.5, .8)], send={"room": -12, "plate": -13}, loose=.005,
        squeeze=2.5)
    s.bus("strings", -25.5, "chaos", send={"plate": -10}, loose=.004, width=1.3)
    s.bus("blast", -23.0, "chaos", send={"room": -11}, loose=.0015)
    s.bus("splash", -26.0, "chaos", send={"plate": -14})
    s.bus("air", -29.5, "chaos", send={"plate": -10})
    for part, second, bar in ((dorian(MINOR_RIFF), dorian(MINOR_RIFF_2, True), 0), (CHASE, None, 8)):
        s.play("lead", t.brass, part, bar=bar, players=((-.40, -6), (.40, 5)), short=.92)
        s.play("lead", t.brass, part, bar=bar, players=((-.1, 3),), short=.92, octave=-1, gain=.85, kind="trombone")
        if second:
            s.play("lead", t.brass, second, bar=bar, players=((.05, 4),), short=.92, gain=.85)
    s.play("strings", t.ensemble, STRINGS, vowel="saw", width=16, attack=.02, release=.12, gain=.7, octave=-1)
    s.play("strings", t.ensemble, " | ".join(" ".join(f"{'>' if i % 4 == 0 else ''}{(CLAV[a] if i < 8 else CLAV[b]).split()[(3, 2, 1, 2)[i % 4]]}:1"
        for i in range(16)) for a, b in (x.split("/") for x in FORM.split())), vowel="saw", width=14, attack=.01, release=.06, gain=.8, octave=1)
    s.hit("blast", low, "X.xxX.xxX.xxX.xx", times=16)
    s.hit("blast", corps, "....X.......X... ....X.......XxXX", times=8)
    s.hit("blast", pool(d.clap, "night-clap2", people=8), "x...x...x...x...", times=16, gain=.8)
    s.hit("blast", pool(d.tambourine, "night-tamb"), "xgxgxgxgxgxgxgxg", times=16, gain=.8, place=-.3)
    for bar in (1, 5, 9, 13):
        s.roll("blast", corps, bar, 8, 8, .3, .9)
    s.hit("splash", pool(d.crash, "night-splash", 3, 2), "X.......x.......", times=16)
    r = s.buses["air"].r
    for bar in range(0, 16, 2):
        s.sound("air", t.riser(1.9, r), bar, 16.8)
    return s, s.master((-16.5, -14.8, -13), bands=[("low", 85, 1.0), ("peak", 1000, -1.5, .6), ("peak", 3000, -1.0, .8), ("high", 8000, .5)])
