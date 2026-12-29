"""Wave music for First Class: the sunny sea bridge. A marching band that has discovered funk, and is being chased. F major, 144 BPM."""
from synth import drums as d
from synth import tones as t
from synth.score import Song, bass_line, pool, snare_voice, tenor_line

from .theme import BASS, SECTION, THEME, TRIO, WIDE, chug

TRIO_BASS = """>Bb1:3 r:1 Bb2:1.p r:1 F2:2 r:2 Bb1:1.g Bb1:1 D2:2 F2:2 | >A1:3 r:1 A2:1.p r:1 E2:2 r:2 A1:1.g A1:1 C#2:2 E2:2 |
    >D2:3 r:1 D3:1.p r:1 A2:2 r:2 D2:1.g D2:1 F2:2 A2:2 | >F#1:3 r:1 F#2:1.p r:1 C2:2 r:2 D2:1.g D2:1 F#2:2 A2:2 |
    >G1:3 r:1 G2:1.p r:1 D2:2 r:2 G1:1.g G1:1 Bb1:2 D2:2 | >Bb1:3 r:1 Bb2:1.p r:1 F2:2 r:2 Bb1:1.g Bb1:1 Db2:2 F2:2 |
    >C2:3 r:1 C3:1.p r:1 A1:2 >D2:3 D2:1.g F#2:2 A2:2 | >G1:2 r:1 G1:1.g B1:2 D2:2 >C2:1 r:1 C2:1.g C2:1 E2:1 G2:1 Bb1:1 C2:1"""

CHOPS = """r:2 A4+C5+D5:1 r:3 A4+C5+D5:1 A4+C5+D5:1.m r:2 A4+C5+D5:1 r:3 A4+C5+D5:1 r:1 |
    r:2 A4+C5+F5:1 r:3 A4+C5+F5:1 r:3 B4+D5+F5:1 r:3 B4+D5+F5:1 r:1 |
    r:2 Bb4+D5+E5:1 r:3 Bb4+D5+E5:1 Bb4+D5+E5:1.m r:2 Bb4+D5+E5:1 r:3 Bb4+D5+E5:1 r:1 |
    r:2 Bb4+D5+E5:1 r:3 Bb4+D5+E5:1 r:3 Bb4+D5+E5:1 r:3 A4+C5+D5:1 r:1 |
    r:2 A4+C5+D5:1 r:3 A4+C5+D5:1 A4+C5+D5:1.m r:2 A4+C5+D5:1 r:3 A4+C5+D5:1 r:1 |
    r:2 A4+C5+Eb5:1 r:3 A4+C5+Eb5:1 r:3 A4+C5+Eb5:1 r:3 A4+C5+Eb5:1 r:1 |
    r:2 Bb4+D5+F5:1 r:3 Bb4+D5+F5:1 r:3 B4+D5+F5:1 r:3 B4+D5+F5:1 r:1 | r:2 A4+C5+F5:1 r:3 A4+C5+F5:1 r:3 Bb4+C5+E5:1 r:1 A4+C5+F5:1 r:3 |"""

PADS = """D4+F4+A4:14 r:2 | E4+G4+C#5:14 r:2 | D4+F4+A4:14 r:2 | D4+F#4+C5:14 r:2 | D4+G4+Bb4:14 r:2 | Db4+F4+Bb4:14 r:2 |
    C4+F4+A4:8 C4+F#4+A4:8 |
    B3+F4+G4:8 Bb3+E4+G4:6 r:2"""

STABS = """r:6 A4+Eb5+G5:1 r:3 A4+Eb5+G5:2 r:2 A4+Eb5+G5:1 r:1 | r:4 >C5+F5+A5:1 r:5 >B4+F5+Ab5:2.f r:4 |
    r:6 Bb4+E5+G5:1 r:3 Bb4+E5+G5:2 r:2 Bb4+E5+G5:1 r:1 | r:4 >Bb4+D5+E5:1 r:3 r:4 A4+C5+F5:1 A4+C5+F5:1 r:2 |
    r:6 A4+D5+G5:1 r:3 A4+D5+G5:2 r:2 A4+D5+G5:1 r:1 | r:4 >A4+Eb5+G5:1 r:3 A4+Eb5+G5:7.c >Bb4+Eb5+G5:1 |
    >Bb4+D5+F5:2 r:6 >B4+D5+Ab5:2 r:6 | A4+C5+F5:1 r:3 A4+C5+F5:1 r:3 >Bb4+E5+G5:1 r:1 Bb4+E5+G5:1 r:1 >A4+C5+F5:2.f r:2 |
    r:2 F4+Bb4+D5:1 r:1 F4+Bb4+D5:2 r:10 | r:2 G4+C#5+E5:1 r:1 G4+C#5+E5:2 r:10 | r:2 F4+A4+D5:1 r:1 F4+A4+D5:2 r:10 |
    r:2 F#4+C5+D5:1 r:1 F#4+C5+D5:2 r:2 F#4+C5+D5:8.c |
    >G4+Bb4+D5:2 r:14 | r:2 G4+Bb4+Db5:1 r:1 G4+Bb4+Db5:2 r:2 G4+Bb4+Db5:8.c | >A4+C5+F5:2 r:6 >A4+C5+F#5:2 r:6 |
    >B4+D5+F5:1 r:3 B4+D5+F5:1 r:3 >Bb4+E5+G5:2 r:2 Bb4+C5+E5:4.d"""

LOW_BRASS = """>F2:2 r:4 C3:2 r:4 F2:2 r:2 | >D3:2 r:2 D3:2 r:2 >G2:2 r:2 G2:2 r:2 | >C3:2 r:4 G2:2 r:4 C3:2 r:2 |
    >C3:2 r:2 C3:2 r:2 C3:2 r:2 >F2:3 r:1 |
    >F2:2 r:4 C3:2 r:4 F2:2 r:2 | >F2:2 r:4 Eb3:2 >C3:2 r:2 Eb3:2 r:2 | >Bb2:2 r:4 F3:2 >B2:2 r:4 B2:2 | >C3:2 r:2 C3:2 r:2 >C3:2 E3:2 F2:4 |
    >Bb2:3 r:5 F2:2 r:6 | >A2:3 r:5 E2:2 r:6 | >D3:3 r:5 A2:2 r:6 | >F#2:3 r:5 A2:2 r:2 D3:4 | >G2:3 r:5 D3:2 r:6 | >Bb2:3 r:5 F2:2 r:6 |
    >C3:3 r:5 >D3:3 r:5 |
    >G2:2 r:2 G2:2 r:2 >C3:2 r:2 C3:4.d"""

# Chaos: the band plays everything it knows. Trumpets race through the theme, trombones answer in the gaps.
RIFF = """>F5:2 F5:1 >C5:2 C5:1 >A5:4 A5:1 C6:1 A5:2 F5:1 G5:1 | >C6:2 C6:1 C6:1 A5:2 G5:2 F5:1 F5:1 >Ab5:2 >G5:3.f r:1 |
    >G5:2 G5:1 >D5:2 D5:1 >Bb5:4 Bb5:1 D6:1 Bb5:2 G5:1 A5:1 | >D6:2 D6:1 D6:1 Bb5:2 A5:2 G5:1 G5:1 E5:2 >F5:2 C5:1 E5:1 |
    >F5:2 F5:1 >C5:2 C5:1 >A5:4 A5:1 C6:1 D6:2 C6:1 A5:1 | >C6:2 C6:1 C6:1 A5:2 G5:2 A5:1 A5:1 C6:2 >Eb6:4.f |
    >D6:2 D6:1 >Bb5:2 Bb5:1 >F6:4 F6:1 F6:1 >D6:2 D6:1 D6:1 | >C6:2 C6:1 C6:1 Ab5:2 A5:2 G5:1 G5:1 E5:2 >F5:2 >F5:2.d |
    >D5:3 D5:1 D5:2 >F5:3 F5:1 F5:2 >A5:2 A5:2 | >G5:3 G5:1 G5:2 E5:2 >C#5:3 E5:1 G5:2 >A5:2.f |
    >D5:3 D5:1 D5:2 >F5:3 F5:1 F5:2 >A5:2 A5:2 | >C6:3 C6:1 C6:2 A5:2 >F#5:3 A5:1 C6:2 >D6:2.f |
    >Bb5:3 Bb5:1 Bb5:2 A5:2 >G5:3 Bb5:1 D6:2 G5:2 | >Db6:3 Db6:1 Db6:2 C6:2 >Bb5:3 Db6:1 >F6:2 Db6:2 |
    >A5:2 A5:1 A5:1 >C6:2 C6:1 C6:1 >A5:2 A5:1 A5:1 >F#5:2 A5:1 D6:1 | >G5:2 G5:1 >B5:2 B5:1 >D6:2 >C6:2 Bb5:2 G5:1 G5:1 E5:1 E5:1"""

BONES = """r:8 >F3:1 A3:1 C4:1 F3:1 >Eb4:2 C4:2 | >D4:2 C4:2 A3:2 F3:2 >B3:2 G3:2 F3:4.f | r:8 >C3:1 E3:1 G3:1 C3:1 >Bb3:2 G3:2 |
    >E4:2 D4:2 C4:2 Bb3:2 >C4:2 Bb3:2 A3:4.f |
    r:8 >F3:1 A3:1 C4:1 F3:1 >Eb4:2 C4:2 | >F3:2 A3:2 C4:2 Eb4:2 >A3:4 F3:4.f | >Bb3:3 D4:3 F4:2 >B3:3 D4:3 F4:2 |
    >C4:2 A3:2 C4:2 Bb3:2 >A3:2 C4:2 F3:4.f |
    r:6 >Bb3:2 r:2 F4:2 >D4:4.f | r:6 >A3:2 r:2 E4:2 >C#4:4.f | r:6 >D4:2 r:2 A3:2 >F4:4.f | r:6 >D4:2 r:2 A3:2 >C4:4.f |
    r:6 >G3:2 r:2 D4:2 >Bb3:4.f |
    r:6 >Bb3:2 r:2 F4:2 >Db4:4.f | >C4:4 A3:4 >D4:4 C4:4 | >B3:4 D4:4 >C4:2 Bb3:2 G3:2 E3:2"""

SPARKLE = """F6:1 A6:1 C7:1 A6:1 F6:1 A6:1 C7:1 A6:1 F6:1 A6:1 C7:1 A6:1 F6:1 A6:1 D7:1 C7:1 |
    D6:1 F6:1 A6:1 C7:1 D6:1 F6:1 A6:1 C7:1 B6:1 G6:1 F6:1 D6:1 B6:1 G6:1 F6:1 D6:1 |
    E6:1 G6:1 Bb6:1 D7:1 E6:1 G6:1 Bb6:1 D7:1 E6:1 G6:1 Bb6:1 D7:1 C7:1 Bb6:1 G6:1 E6:1 |
    E6:1 G6:1 Bb6:1 C7:1 D7:1 C7:1 Bb6:1 G6:1 F6:1 A6:1 C7:1 A6:1 F6:1 A6:1 C7:1 F7:1 |
    F6:1 A6:1 C7:1 A6:1 F6:1 A6:1 C7:1 A6:1 F6:1 A6:1 C7:1 A6:1 F6:1 A6:1 D7:1 C7:1 |
    F6:1 A6:1 C7:1 Eb7:1 F6:1 A6:1 C7:1 Eb7:1 F6:1 A6:1 C7:1 Eb7:1 C7:1 A6:1 G6:1 F6:1 |
    D6:1 F6:1 Bb6:1 D7:1 D6:1 F6:1 Bb6:1 D7:1 D6:1 F6:1 Ab6:1 B6:1 D7:1 B6:1 Ab6:1 F6:1 |
    C7:1 A6:1 F6:1 C6:1 F6:1 A6:1 C7:1 A6:1 G6:1 E6:1 C6:1 E6:1 F6:1 A6:1 C7:1 F7:1 |
    D7:1 Bb6:1 F6:1 A6:1 D7:1 Bb6:1 F6:1 A6:1 D7:1 Bb6:1 F6:1 A6:1 D7:1 C7:1 A6:1 F6:1 |
    C#7:1 A6:1 E6:1 G6:1 C#7:1 A6:1 E6:1 G6:1 C#7:1 A6:1 E6:1 G6:1 C#7:1 A6:1 G6:1 E6:1 |
    D7:1 A6:1 F6:1 A6:1 D7:1 A6:1 F6:1 A6:1 D7:1 A6:1 F6:1 A6:1 D7:1 C7:1 A6:1 F6:1 |
    C7:1 A6:1 F#6:1 A6:1 C7:1 A6:1 F#6:1 A6:1 C7:1 A6:1 F#6:1 A6:1 D7:1 C7:1 A6:1 F#6:1 |
    D7:1 Bb6:1 G6:1 Bb6:1 D7:1 Bb6:1 G6:1 Bb6:1 D7:1 Bb6:1 G6:1 Bb6:1 D7:1 C7:1 Bb6:1 G6:1 |
    Db7:1 Bb6:1 G6:1 Bb6:1 Db7:1 Bb6:1 G6:1 Bb6:1 Db7:1 Bb6:1 G6:1 Bb6:1 Db7:1 C7:1 Bb6:1 G6:1 |
    C7:1 A6:1 F6:1 A6:1 C7:1 A6:1 F6:1 A6:1 C7:1 A6:1 F#6:1 A6:1 D7:1 A6:1 F#6:1 D6:1 |
    D7:1 B6:1 G6:1 F6:1 D7:1 B6:1 G6:1 F6:1 E6:1 G6:1 Bb6:1 C7:1 D7:1 E7:1 G7:1 E7:1"""


ROOTS = """F2 D2/G2 C3 C3/C3/C3/F2 F2 F2 Bb2/B2o F2/F2/C3/F2 Bb2 A2 D2 F#2- G2 Bb2 F2/D2 G2/C3"""


def build():
    s = Song("wave_first", 144, 16, swing=.53)

    # --- base: bass, guitar and the whole drum line at a run, trumpets on the theme; the second half is sung by an accordion and trombones
    s.bus("bass", -21.0, bands=[("peak", 180, 1.5, .8)], squeeze=3.5)
    s.bus("bd", -20.8, send={"room": -15}, loose=.0015)
    s.bus("boots", -26.5, send={"room": -9, "plate": -20}, loose=.002)
    s.bus("snare", -22.8, place=.08, send={"room": -9, "plate": -20}, late=.002, loose=.003)
    s.bus("claps", -28.5, send={"room": -8})
    s.bus("hat", -30.5, place=.3, send={"room": -14})
    s.amp("crunch", -25.5, place=-.55, loose=.003)
    s.bus("band", -24.5, send={"room": -12, "plate": -14}, loose=.005, squeeze=2)
    s.bus("box", -29.5, place=-.12, send={"room": -10})
    s.bus("shaker", -36.0, place=.58, send={"room": -14}, loose=.004)
    s.bus("tamb", -35.0, place=-.60, send={"room": -12})
    s.bus("uke", -31.0, place=-.52, send={"room": -11}, loose=.004)
    s.bus("xylo", -22.8, place=.12, send={"room": -12, "plate": -19}, loose=.004)
    s.bus("glock", -32.0, place=.46, send={"plate": -10}, loose=.004)
    s.bus("reeds", -24.5, place=-.10, send={"room": -13, "plate": -15}, loose=.005)
    s.bus("horn", -30.0, place=.22, send={"plate": -9}, loose=.006)
    s.bus("fills", -27.0, send={"room": -9, "plate": -20}, loose=.002)

    s.play("bass", t.bass, BASS, rubber=.78)
    s.play("bass", t.bass, TRIO_BASS, bar=8, rubber=.78)
    low, sn, ten = bass_line("first-bd"), snare_voice("first-sn"), tenor_line("first-ten")
    run, push = "X...X.o.X...X..o", "X...X..oX.o.X.o."
    s.hit("bd", low, f"{run} {push} {run} {push} {run} {run} {push} X...X...X.o.XxXx", times=2)
    s.hit("boots", pool(d.boots, "first-boots", 6, 3), "X...x...X...x...", times=16)
    s.hit("snare", sn, "g.ggX.ggg.ggX.gg g.ggX.gxg.gxX.gg g.ggX.ggg.ggX.gg g.ggX.gxg.ogX.zg "
                       "g.ggX.ggg.ggX.gg g.ggX.gxg.gxX.gg g.ggX.ggg.ggX.xg g.ggX.gxx.gxzzzz")
    s.hit("snare", sn, "g.ggX.ggg.ggX.gg g.ggX.gxg.ggX.gg g.ggX.ggg.ggX.gg g.ggX.gxg.gxX.gg "
                       "g.ggX.ggg.ggX.gg g.ggX.gxg.ggX.gg g.ggX.ggg.gxX.gg x.ggX.gxz.z.zzzz", bar=8)
    s.hit("claps", pool(d.clap, "first-clap"), "....x.......x...", times=16)
    s.hit("hat", pool(lambda v, r: d.hat(v, r, opened=.25), "first-hat"), "..x...x...x...x.", times=16)
    s.hit("hat", pool(d.hat, "first-hat2"), "x.g.x.g.x.g.x.gg", times=16, gain=.8)
    s.play("crunch", t.string, chug(ROOTS, "x.xxX.xxx.xxX.xx"), kind="twang", strum=.003)
    s.hit("box", pool(d.carton, "first-box"), "x.........x..... x.......x....... x.........x..... x.......x.....o.", times=4)
    s.hit("box", pool(d.flap, "first-flap"), "............o... ............o..g", bar=8, times=4)
    s.hit("shaker", pool(d.shaker, "first-shk"), "g.o.g.ogg.o.g.og", times=16)
    s.hit("tamb", pool(d.tambourine, "first-tam"), "g.o.x.o.g.o.x.o.", bar=8, times=8)
    s.play("uke", t.string, CHOPS, short=.75, strum=.007, kind="banjo", gain=.85)
    s.play("xylo", t.mallet, THEME, kind="xylo", gain=.95)
    s.play("glock", t.mallet, THEME, kind="glock", octave=1, gain=.6)
    s.play("band", t.brass, THEME, players=SECTION, short=.88, gain=.85)
    s.play("reeds", t.reeds, TRIO, bar=8, short=.96, gain=.85)
    s.play("band", t.brass, TRIO, bar=8, octave=-1, players=SECTION, kind="trombone", short=.94, gain=.9)
    s.play("horn", t.brass, PADS, bar=8, kind="horn", gain=.55)
    s.play("glock", t.mallet, """r:10 F6:2 D6:2 A5:2 | r:10 E6:2 C#6:2 A5:2 | r:10 F6:2 A6:2 F6:2 | r:10 D6:2 C6:2 A5:2 | r:10 D6:2 Bb5:2 G5:2 |
        r:10 F6:2 Db6:2 Bb5:2 | r:16 | r:16""", bar=8, kind="glock", gain=.85)
    s.hit("fills", low | ten, "................ ................ ................ ..........4.3.21 "
                              "................ ................ ................ ........55443321")
    s.hit("fills", low | ten, "................ ................ ................ ..........3.2.1. "
                              "................ ................ ................ 1.1.2.2.3344A5E.", bar=8)

    s.bus("post", -29.0, place=.3, send={"room": -10, "plate": -14}, loose=.001)
    r = s.buses["post"].r
    s.sound("post", d.bell(.9, r, f=2093), 7, 14)
    s.sound("post", d.tape(.42, r), 7, 12.4, place=-.6, gain=1.4)
    s.sound("post", d.stamp(1, r), 15, 8, place=-.3, gain=1.6)

    # --- heat: the horde is close. Corps snares, stabs, tenors against the beat, a second guitar, and the pedal down
    s.bus("corps", -25.0, "heat", place=.05, send={"room": -10, "plate": -20}, loose=.002)
    s.bus("tenors", -26.0, "heat", place=-.1, send={"room": -10}, loose=.002)
    s.bus("horns", -23.5, "heat", send={"room": -12, "plate": -14}, loose=.006, squeeze=2)
    s.bus("tuba", -25.0, "heat", place=-.05, send={"room": -12}, loose=.005)
    s.amp("crunch2", -25.0, "heat", place=.55, loose=.003)
    s.bus("double", -25.5, "heat", send={"room": -10}, loose=.002)
    s.bus("bell", -34.0, "heat", place=.4, send={"room": -10}, loose=.003)
    s.bus("crash", -28.0, "heat", send={"plate": -14})
    corps = snare_voice("first-corps", tight=.8, tune=205)
    s.hit("corps", corps, "XggxggxgXggxggxg XggxggxgXgxgXgxg XggxggxgXggxggxg Xggxggxgxxxx....", times=4, gain=.85)
    for bar in (3, 7, 11, 15):
        s.roll("corps", corps, bar, 12, 4, .25, .8)
    s.hit("tenors", ten, "3..2..1..3..2.1. 4..3..2..4.3.2.1 3..2..1..3..2.1. 5.44.33.22.1A.A.", times=4)
    s.play("horns", t.brass, STABS, players=SECTION, short=.9)
    s.play("tuba", t.brass, LOW_BRASS, kind="trombone", short=.9, octave=0)
    s.play("tuba", t.brass, LOW_BRASS, kind="tuba", short=.9, octave=-1, gain=.9)
    s.play("crunch2", t.string, chug(ROOTS, "X..xX.xxX..xX.xx"), kind="twang", strum=.003, octave=1)
    s.hit("double", low, "..x...x...x...x. ..x...x...x.x.xx", times=8)
    s.hit("double", pool(d.clap, "first-clap2", people=8), "....X.......X... ....X.......X.x.", times=8, gain=.8)
    s.hit("bell", pool(d.cowbell, "first-cow"), "x..x..x..x..x.x. x..x..x...x.x.x.", times=8)
    s.hit("crash", pool(d.crash, "first-crash", 3, 2), "X............... ................ ................ ................", times=4)

    # --- chaos: everything at once, and the drums twice as fast
    s.bus("lead", -22.0, "chaos", bands=[("peak", 1300, -2.0, .7), ("peak", 2600, -2.5, .8)], send={"room": -12, "plate": -13}, loose=.005,
        squeeze=2.5)
    s.bus("bones", -24.5, "chaos", send={"room": -12, "plate": -15}, loose=.006, squeeze=2)
    s.bus("stars", -31.0, "chaos", place=.2, send={"plate": -10}, loose=.003)
    s.bus("blast", -23.5, "chaos", send={"room": -10}, loose=.0015)
    s.bus("splash", -26.0, "chaos", send={"plate": -14})
    s.bus("air", -30.5, "chaos", send={"plate": -10})
    s.play("lead", t.brass, RIFF, players=WIDE, short=.92)
    s.play("lead", t.brass, RIFF, players=((.0, 3),), short=.92, octave=-1, gain=.85, kind="trombone")
    s.play("bones", t.brass, BONES, players=SECTION, kind="trombone", short=.92)
    s.play("stars", t.mallet, SPARKLE, kind="glock", gain=.8)
    s.hit("blast", corps, "..X...X...X...X. ..X...X...X.X.XX", times=8)
    s.hit("blast", low, "X.xxX.xxX.xxX.xx", times=16)
    s.hit("blast", pool(d.clap, "first-clap3", people=8), "x...x...x...x...", times=16, gain=.8)
    for bar in (1, 5, 9, 13):
        s.roll("blast", corps, bar, 8, 8, .3, .9)
    s.hit("splash", pool(d.crash, "first-splash", 3, 2), "X.......x.......", times=16)
    r = s.buses["air"].r
    for bar in range(0, 16, 2):
        s.sound("air", t.riser(1.9, r), bar, 16.8)

    return s, s.master((-16.5, -14.8, -13), bands=[("low", 90, 1.0), ("peak", 1000, -1.5, .6), ("peak", 3200, -1.0, .8), ("high", 8000, .5)])
