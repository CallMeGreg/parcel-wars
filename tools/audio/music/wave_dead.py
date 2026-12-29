"""Wave music for Dead Letter: an endless office of paper nobody will ever read, and every typewriter in it is running. The theme on a music
box at half speed over drums that never stop, a clock, a piano with screws in it. Then the bass goes down the stairs. A phrygian, 150 BPM."""
from synth import drums as d
from synth import tones as t
from synth.dsp import space
from synth.score import Song, bass_line, echo, pool, snare_voice, tenor_line

from .theme import SECTION, chug

BOX = """A5:6 E5:6 >C6:4 | r:16 | E6:8 C6:4 Bb5:4 | A5:4 >C#6:4 Bb5:8 | Bb5:6 F5:6 >D6:4 | r:16 | F6:8 D6:4 C6:4 | Bb5:4 G5:4 A5:8 |
    r:4 E6:2 C6:2 A5:8 | r:4 E6:2 B5:2 G#5:8 | r:4 E6:2 C6:2 G5:8 | r:4 D6:2 C6:2 F#5:8 | r:4 C6:2 A5:2 >E6:8 | r:4 B5:2 G#5:2 >F6:8 |
    r:4 D6:2 F6:2 >A6:8 |
    G#6:4 F6:4 D6:4 B5:4"""
# Am | Am | Am | Am Bb | Bb | Bb | Dm | Gm Am || Am | E7/G# | Am7/G | D7/F# | Fmaj7 | E7b9 | Bbmaj7 | E7b9

PIANO = """>A1:3 r:3 E2:2 r:2 A1:2 Bb1:2 A1:2 | >A1:3 r:3 E2:2 r:2 A1:2 Bb1:2 G1:2 | >A1:3 r:3 E2:2 r:2 A1:2 C2:2 A1:2 |
    >A1:3 r:3 E2:2 >Bb1:3 r:1 F2:2 Bb1:2 |
    >Bb1:3 r:3 F2:2 r:2 Bb1:2 C2:2 Bb1:2 | >Bb1:3 r:3 F2:2 r:2 Bb1:2 C2:2 A1:2 | >D2:3 r:3 A1:2 r:2 D2:2 F2:2 D2:2 |
    >G1:3 r:3 D2:2 >A1:3 r:1 E2:2 A1:2 |
    >A2:3 r:3 E2:2 r:2 A2:2 C3:2 A2:2 | >G#2:3 r:3 E2:2 r:2 G#2:2 B2:2 G#2:2 | >G2:3 r:3 E2:2 r:2 G2:2 A2:2 G2:2 |
    >F#2:3 r:3 D2:2 r:2 F#2:2 A2:2 F#2:2 |
    >F2:3 r:3 C2:2 r:2 F2:2 A2:2 F2:2 | >E2:3 r:3 B1:2 r:2 E2:2 F2:2 E2:2 | >Bb1:3 r:3 F2:2 r:2 Bb1:2 D2:2 Bb1:2 |
    >E2:3 r:3 B1:2 >E2:2 r:2 G#1:2 B1:2"""

DUST = """A3+E4:55 r:1 Bb3+F4:39 r:1 A3+D4+F4:15 r:1 G3+D4:7 r:1 A3+E4:7 r:1 A3+C4+E4:15 r:1 G#3+B3+E4:15 r:1 G3+C4+E4:15 r:1 F#3+C4+D4:15 r:1
    F3+A3+C4+E4:15 r:1 E3+G#3+D4+F4:15 r:1 Bb3+D4+F4+A4:15 r:1 E3+G#3+D4+F4:15 r:1"""

GHOST = """r:16 | r:4 E5:16 r:12 | r:16 | r:4 F5:16 r:12 | r:16 | r:8 A4:16 r:8 | r:8 G#4:8 | r:8 G4:8 | r:8 F#4:8 | r:8 C5:8 | r:8 D5:8 |
    r:8 F5:8 | E5:12 r:4"""

SIGHS = """A2+E3:13.c r:3 | r:8 A2+Bb2:7.c r:1 | A2+E3:13.c r:3 | r:8 Bb2+F3:7.c r:1 | Bb2+F3:13.c r:3 | r:8 Bb2+F3:7.c r:1 | D3+A3:13.c r:3 |
    G2+D3:7.c r:1 A2+E3:7.c r:1 |
    >A2+E3:3 r:1 >A2+E3:1 r:3 A2+C3:7.c r:1 | >G#2+E3:3 r:1 >G#2+E3:1 r:3 G#2+B2:7.c r:1 | >G2+E3:3 r:1 >G2+E3:1 r:3 G2+C3:7.c r:1 |
    >F#2+D3:3 r:1 >F#2+D3:1 r:3 F#2+C3:7.c r:1 |
    >F2+C3:3 r:1 >F2+C3:1 r:3 F2+A2:7.c r:1 | >E2+B2:3 r:1 >E2+B2:1 r:3 E2+D3:7.c r:1 | >Bb2+F3:3 r:1 >Bb2+F3:1 r:3 Bb2+D3:7.c r:1 |
    >E2+B2:3 r:1 >E2+B2:3 r:1 >E2+D3:7.c r:1"""

STINGS = """r:10 >C5+E5+A5:1 r:5 | r:6 >C5+E5+A5:1 r:9 | r:10 >C5+E5+A5:1 r:5 | r:12 >D5+F5+Bb5:2.f r:2 | r:10 >D5+F5+Bb5:1 r:5 |
    r:6 >D5+F5+Bb5:1 r:9 | r:10 >D5+F5+A5:1 r:5 | r:4 >Bb4+D5+G5:2 r:6 >C5+E5+A5:2.f r:2 |
    r:12 >C5+E5+A5:1 r:1 C5+E5+A5:1 r:1 | r:12 >B4+E5+G#5:1 r:1 B4+E5+G#5:1 r:1 | r:12 >C5+E5+G5:1 r:1 C5+E5+G5:1 r:1 |
    r:12 >C5+D5+F#5:1 r:1 C5+D5+F#5:1 r:1 |
    r:12 >C5+E5+A5:1 r:1 C5+E5+A5:1 r:1 | r:12 >B4+D5+G#5:1 r:1 B4+D5+G#5:1 r:1 | r:12 >D5+F5+A5:1 r:1 D5+F5+A5:1 r:1 |
    >B4+D5+G#5:1 r:3 >B4+D5+G#5:1 r:3 >B4+D5+F5:7.c r:1"""

SHIVER = """A4+C5:32 A4+C5:16 A4+C#5:8 Bb4+D5:8 Bb4+D5:32 A4+D5:16 G4+Bb4:8 A4+C5:8
    C5+E5:16 B4+E5:16 C5+E5:16 C5+F#5:16 C5+E5:16 D5+F5:16 D5+F5:16 D5+G#5:16"""

ROOTS = "A2 A2 A2 A2/Bb2 Bb2 Bb2 D2 G2/A2 A2 G#2- G2- F#2- F2 E2 Bb2 E2"

FURY = """>A5:2 A5:1 >E5:2 E5:1 >C6:4 C6:1 E6:1 C6:2 A5:1 G5:1 | >A5:2 A5:1 >E5:2 E5:1 >C6:2 C6:1 C6:1 >D6:2 C6:1 A5:1 >E6:2 |
    >E6:2 E6:1 E6:1 >E6:2 E6:1 E6:1 >C6:2 C6:1 C6:1 >Bb5:2 Bb5:1 Bb5:1 |
    >A5:2 A5:1 A5:1 >C#6:2 C#6:1 C#6:1 >Bb5:4 Bb5:1 Bb5:1 >Bb5:2 | >Bb5:2 Bb5:1 >F5:2 F5:1 >D6:4 D6:1 F6:1 D6:2 Bb5:1 C6:1 |
    >Bb5:2 Bb5:1 >F5:2 F5:1 >D6:2 D6:1 D6:1 >F6:2 D6:1 Bb5:1 >F6:2 |
    >F6:2 F6:1 F6:1 >F6:2 F6:1 F6:1 >D6:2 D6:1 D6:1 >C6:2 C6:1 C6:1 | >Bb5:2 Bb5:1 Bb5:1 >G5:2 G5:1 G5:1 >A5:4 A5:1 C6:1 >E6:2.f |
    >A5:2 A5:1 A5:1 >E6:2 C6:2 >A5:2 A5:1 A5:1 >C6:4.f | >B5:2 B5:1 B5:1 >E6:2 B5:2 >G#5:2 G#5:1 G#5:1 >B5:4.f |
    >C6:2 C6:1 C6:1 >E6:2 C6:2 >G5:2 G5:1 G5:1 >C6:4.f |
    >D6:2 D6:1 D6:1 >D6:2 C6:2 >F#5:2 F#5:1 F#5:1 >A5:4.f | >E6:2 E6:1 E6:1 >C6:2 A5:2 >E6:2 E6:1 E6:1 >C6:4.f |
    >D6:2 D6:1 D6:1 >B5:2 G#5:2 >F6:2 F6:1 F6:1 >D6:4.f |
    >F6:2 F6:1 F6:1 >D6:2 F6:2 >A5:2 A5:1 D6:1 >F6:4.f | >E6:2 r:2 >F6:2 r:2 >G#5:1 B5:1 D6:1 F6:1 >E6:4.d"""

SHARDS = {"Am": "A5 C6 E6 A6", "Bb": "Bb5 D6 F6 Bb6", "Dm": "A5 D6 F6 A6", "Gm": "G5 Bb5 D6 G6", "E": "G#5 B5 E6 G#6", "C": "G5 C6 E6 G6",
    "D": "F#5 C6 D6 F#6", "F": "A5 C6 F6 A6", "E9": "G#5 B5 D6 F6"}


def shards(bars):
    out = []
    for bar in bars.split():
        a, _, b = bar.partition("/")
        out.append(" ".join(f"{'>' if i % 4 == 0 else ''}{SHARDS[a if i < 8 else b or a].split()[(0, 2, 1, 3)[i % 4]]}:1" for i in range(16)))
    return " | ".join(out)


def build():
    s = Song("wave_dead", 150, 16, rooms={"void": space("void", 3.6, .8, .035, 2.2, .25, low_cut=140, build=.05)})
    far = echo(s, 6, .5, 1800)
    s.bus("clock", -31.5, place=.30, send={"void": -12, "room": -10}, loose=.0008)
    s.bus("box", -22.3, place=.08, send={"void": -9, far: -13}, loose=.007)
    s.bus("piano", -21.0, place=-.10, send={"void": -15, "room": -14}, loose=.004, squeeze=2)
    s.bus("sub", -24.5, loose=.003)
    s.bus("bd", -20.8, send={"void": -13, "room": -16}, loose=.002)
    s.bus("boots", -26.5, send={"room": -9, "void": -16}, loose=.002)
    s.bus("snare", -23.3, place=.05, send={"room": -10, "void": -15}, loose=.002)
    s.bus("stamps", -26.0, place=-.05, send={"room": -9, "void": -14}, loose=.001)
    s.bus("keys", -28.5, place=.35, send={"room": -9, "void": -16}, loose=.003)
    s.bus("shiver", -27.5, send={"void": -11}, width=1.4)
    s.bus("band", -25.0, send={"room": -13, "void": -12}, loose=.007, squeeze=2)
    s.amp("grind", -25.0, place=-.5, send={"room": -14, "void": -18}, loose=.003)
    s.bus("far", -29.0, place=-.2, send={"void": -4}, loose=.004)
    s.bus("paper", -34.0, place=-.35, send={"void": -14, "room": -10}, loose=.006)
    s.bus("slips", -31.0, place=.4, send={"void": -10}, loose=.01)
    s.bus("ghost", -29.0, place=.2, send={"void": -5}, loose=.01)
    s.bus("dust", -29.5, send={"void": -8}, width=1.5)
    s.bus("post", -28.5, send={"void": -8, "room": -10}, loose=.002)

    s.hit("clock", {"x": (pool(d.tick, "dead-tick"), .8), "o": (pool(d.tick, "dead-tock", f=.78), .7)}, "x...o...x...o...", times=16)
    s.play("box", t.mallet, BOX, kind="box", players=((-.05, -2),), gain=.9)
    s.play("box", t.mallet, BOX, kind="box", players=((.12, 2),), gain=.55)
    s.play("piano", t.piano, PIANO, gain=.95)
    s.play("sub", t.moog, PIANO, cut=150, env=350, square=.2, gain=.8, short=1.3)
    low, ten = bass_line("dead-bd", tunes=(48, 57, 66, 78, 92)), tenor_line("dead-ten", tunes=(104, 128, 158, 196, 246))
    off = snare_voice("dead-far", wires=.35, tune=170)
    s.hit("bd", low, "X..xX.x.X..xX.x. X..xX.x.X.x.X.xx X..xX.x.X..xX.x. X..xX.x.X.xxX.xX "
                     "X..xX.x.X..xX.x. X..xX.x.X.x.X.xx X..xX.x.X..xX.x. X...X...X.X.XxXx", times=2)
    s.hit("boots", pool(d.boots, "dead-boots", 6, 3, paper_=.35), "X...x...X...x...", times=16)
    corps = snare_voice("dead-corps", tight=.6, tune=190)
    s.hit("snare", corps, "g.ggX.ggg.ggX.gg g.ggX.gog.ggX.og g.ggX.ggg.ggX.gg g.ggX.gog.oxX.xx", times=4)
    s.hit("stamps", pool(d.stamp, "dead-stamp", f=104), "....X.......X... ....X.......X.x.", times=8)
    s.hit("keys", pool(d.key, "dead-keys"), "xgoxgoxgxgoxgoxg xgoxgoxgxgoxg.gg", times=8)
    s.play("shiver", lambda f, dur, v, r, a: t.ensemble(f, dur, v, r, a, vowel="saw", width=12, attack=.02, release=.1), "".join(
        f"{n.split(':')[0]}:1 " * int(n.split(":")[1]) for n in SHIVER.split()), gain=.55, short=.8)
    s.play("grind", t.string, chug(ROOTS, "XxxXxxXxXxxXxxXx"), kind="twang", strum=.003)
    s.play("band", t.brass, BOX, octave=-2, players=SECTION, kind="trombone", short=.96, gain=.95)
    s.hit("far", off, "........g.g.x... ............x.gg ........g.g.x... ....x.......xggg", times=4)
    for bar, a in ((3, .3), (7, .4), (11, .35), (15, .5)):
        s.roll("far", off, bar, 8, 8, .05, a)
    s.hit("paper", pool(lambda v, r: d.paper(.14, r, v, 1300, 6000), "dead-paper"), "....o.......o.g. ....o.....g.o...", times=8)
    s.hit("paper", pool(d.key, "dead-key"), "......g..g...... ..............g. ......g..g.g.... ................", times=4, gain=.8, place=.5)
    r = s.buses["slips"].r
    for bar, step, length, place in ((1, 8, .7, -.2), (3, 4, .5, .2), (5, 10, .8, 0), (7, 8, .5, .3), (9, 0, .6, -.3), (11, 2, .7, .1),
            (13, 0, .6, .3), (14, 8, .9, -.1)):
        s.sound("slips", d.paper(length, r, .9, 700, 5200, 1.5), bar, step, place)
    s.sing("ghost", t.bowed, GHOST, glide=.22, scoop=.8, vibrato=(5.0, .28, .3))
    s.play("dust", t.ensemble, DUST, vowel="dust", width=30, attack=.9, release=1.2, breath=.05, gain=.7)
    r = s.buses["post"].r
    for bar, step, sound, place in ((0, 0, d.stamp(.9, r, f=96), 0), (3, 14, d.bell(.6, r, f=1568, warm=1), .4), (4, 0, d.stamp(.9, r, f=96), 0),
            (7, 12, d.bell(.7, r, f=1760, warm=1), .4),
                                    (8, 0, d.stamp(1, r, f=96), 0), (11, 8, d.tape(.6, r, 300, 700, .7), -.4),
                                        (15, 14, d.bell(.7, r, f=1760, warm=1), .4)):
        s.sound("post", sound, bar, step, place)

    # --- heat: they are coming through the shelves
    s.bus("corps", -24.5, "heat", place=.05, send={"room": -10, "void": -14}, loose=.002)
    s.bus("tenors", -25.5, "heat", place=-.1, send={"room": -11, "void": -14}, loose=.002)
    s.bus("sighs", -22.5, "heat", send={"room": -14, "void": -11}, loose=.008, squeeze=1.6)
    s.bus("stings", -24.0, "heat", send={"room": -13, "void": -10}, loose=.006)
    s.amp("grind2", -25.0, "heat", place=.55, send={"room": -14, "void": -18}, loose=.003)
    s.bus("shards", -29.0, "heat", place=.25, send={"void": -13, "plate": -14}, loose=.002)
    s.bus("double", -25.0, "heat", send={"room": -10, "void": -18}, loose=.002)
    s.bus("crash", -28.0, "heat", send={"void": -13})
    s.hit("corps", corps, "X..xg.X.X..xg.xx X..xg.X.X..xxxxx X..xg.X.X..xg.xx X..xg.xx........", times=4, gain=.85)
    s.hit("corps", corps, "gggggggggggggggg", times=16, gain=.8)
    for bar in (3, 7, 11, 15):
        s.roll("corps", corps, bar, 8, 8, .15, .85)
    s.hit("tenors", ten, "1.1.2.1.1.1.2.3. 1.1.2.1.2.2.3.3. 1.1.2.1.1.1.2.3. 1.1.2.2.3.3.ABCD", times=4)
    s.play("sighs", t.brass, SIGHS, players=((-.25, -6), (.2, 6)), kind="trombone")
    s.play("sighs", t.brass, SIGHS, players=((0, 0),), kind="tuba", octave=-1, gain=.7)
    s.play("stings", t.brass, STINGS, players=SECTION, kind="harmon", short=.9)
    s.play("grind2", t.string, chug(ROOTS, "X..X..X.X..X..X."), kind="twang", strum=.003, octave=1)
    form = "Am Am Am Am/Bb Bb Bb Dm Gm/Am Am E C D F E9 Bb E9"
    s.play("shards", t.mallet, shards(form), kind="xylo", gain=.85)
    s.hit("double", low, "..x...x...x...xx", times=16)
    s.hit("double", pool(d.stamp, "dead-stamp2", f=128), "x...x...x...x...", times=16, gain=.9)
    s.hit("crash", pool(d.crash, "dead-crash", 3, 2), "X............... ................ ................ ................", times=4)

    # --- chaos: every letter in the building takes off at once
    s.bus("lead", -22.0, "chaos", bands=[("peak", 1300, -2.0, .7), ("peak", 2600, -2.5, .8)], send={"room": -12, "void": -13}, loose=.005,
        squeeze=2.5)
    s.bus("choir", -26.0, "chaos", send={"void": -9}, width=1.4)
    s.bus("bells", -26.5, "chaos", place=-.15, send={"void": -9})
    s.bus("sparks", -29.5, "chaos", place=.25, send={"void": -12, "plate": -14}, loose=.002)
    s.bus("blast", -23.0, "chaos", send={"room": -10, "void": -17}, loose=.0015)
    s.bus("splash", -25.5, "chaos", send={"void": -13})
    s.bus("air", -28.5, "chaos", send={"void": -12})
    s.play("lead", t.brass, FURY, players=((-.42, -6), (.05, 2), (.45, 6)), short=.92)
    s.play("lead", t.brass, FURY, players=((-.1, 3), (.2, -4)), short=.92, octave=-1, gain=.88, kind="trombone")
    s.play("sparks", t.mallet, shards(form), kind="box", octave=1, gain=.6)
    s.play("choir", t.ensemble, """A4+C5+E5:47 r:1 A4+E5:7 r:1 Bb4+D5+F5:39 r:1 A4+D5+F5:15 r:1
        G4+Bb4+D5:7 r:1 A4+C5+E5:7 r:1 A4+C5+E5:15 r:1 G#4+B4+E5:15 r:1
        G4+C5+E5:15 r:1 F#4+C5+D5:15 r:1 A4+C5+E5:15 r:1 G#4+D5+F5:15 r:1 A4+D5+F5:15 r:1 G#4+D5+F5:15 r:1""", vowel="a", width=26, attack=.08,
            release=.3, gain=.8)
    s.play("bells", t.mallet, """A4:16 | E5:16 | A4:16 | A4:8 Bb4:8 | Bb4:16 | F5:16 | D5:16 | G4:8 A4:8 |
        A4:16 | G#4:16 | G4:16 | F#4:16 | F4:16 | E4:16 | F4:16 | E4:8 E4:8""", kind="tubular")
    s.hit("blast", corps, "X.xxX.xxX.xxX.xx X.xxX.xxX.xxXxXX", times=8)
    s.hit("blast", low, "X.xxX.xxX.xxX.xx", times=16)
    s.hit("blast", pool(d.key, "dead-keys2"), "xxxxxxxxxxxxxxxx", times=16, gain=.7, place=.4)
    for bar in (1, 5, 9, 13):
        s.roll("blast", corps, bar, 8, 8, .3, .9)
    s.hit("splash", pool(d.crash, "dead-splash", 3, 2), "X.......x.......", times=16)
    r = s.buses["air"].r
    for bar in range(0, 16, 2):
        s.sound("air", t.riser(1.9, r), bar, 16.8)
        s.sound("air", d.paper(1.0, r, 1, 800, 7000, 2.5), bar, 8, place=.4)
        s.sound("air", d.paper(1.0, r, 1, 800, 7000, 2.5), bar + 1, 0, place=-.4)
    return s, s.master((-16.5, -14.8, -13), bands=[("low", 85, 1.0), ("peak", 1000, -1.5, .6), ("peak", 3000, -1.0, .8)])
