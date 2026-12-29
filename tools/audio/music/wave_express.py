"""Wave music for Express: the desert highway at sunset. A mail train of a groove, a guitar full of springs, a whistle over the
wide middle part. D minor, 120 BPM, shuffled sixteenths."""
from synth import drums as d
from synth import tones as t
from synth.dsp import spring
from synth.score import Song, bass_line, echo, pool, snare_voice, tenor_line

from .theme import MINOR, MINOR_RIFF, MINOR_RIFF_2, SECTION

LINE = """>D2:2.s D2:1.g D2:1.g A1:2 A1:1.g A1:1.g >D2:2.s D2:1.g F2:1 A2:2.p A1:1.g C2:1 |
    >F1:2.s F1:1.g F1:1.g C2:2 C2:1.g F1:1.g >A1:2.s A1:1.g C#2:1 E2:2 A1:1.g C#2:1 |
    >G1:2.s G1:1.g G1:1.g D2:2 D2:1.g D2:1.g >G1:2.s G1:1.g Bb1:1 D2:2 E2:1.g E2:1 |
    >A1:2.s A1:1.g A1:1.g E2:2 G2:1.p E2:1 >A1:2.s C#2:2 >D2:2.s D2:1.g D2:1.g |
    >D2:2.s D2:1.g D2:1.g A1:2 A1:1.g A1:1.g >D2:2.s D2:1.g F2:1 E2:1 D2:1 C2:1 A1:1 |
    >F1:2.s F1:1.g F1:1.g C2:2 C2:1.g F1:1.g >F1:2.s F1:1.g A1:1 C2:2 Eb2:1.g Eb2:1 |
    >G1:2.s G1:1.g G1:1.g D2:2 D2:1.g G1:1.g >Bb1:2.s Bb1:1.g D2:1 F2:2 D2:1.g Bb1:1 |
    >A1:2.s A1:1.g A1:1.g E2:2 G2:1.p E2:1 >A1:2.s C#2:2 >D2:2.s C2:1 A1:1 |
    >Bb1:2.s Bb1:1.g Bb1:1.g F2:2 F2:1.g F2:1.g >Bb1:2.s Bb1:1.g D2:1 F2:2 Bb1:1.g Bb1:1 |
    >A1:2.s A1:1.g A1:1.g C2:2 C2:1.g C2:1.g >F1:2.s F1:1.g A1:1 C2:2 A1:1.g F1:1 |
    >C2:2.s C2:1.g C2:1.g G1:2 G1:1.g G1:1.g >C2:2.s C2:1.g E2:1 G2:2 C2:1.g C#2:1 |
    >D2:2.s D2:1.g D2:1.g A1:2 A1:1.g A1:1.g >D2:2.s D2:1.g F2:1 A2:2.p C2:1.g C2:1 |
    >Bb1:2.s Bb1:1.g Bb1:1.g F2:2 F2:1.g F2:1.g >Bb1:2.s Bb1:1.g D2:1 F2:2 Bb1:1.g Bb1:1 |
    >A1:2.s A1:1.g A1:1.g C2:2 C2:1.g C2:1.g >F1:2.s F1:1.g A1:1 C2:2 A1:1.g F1:1 |
    >G1:2.s G1:1.g G1:1.g D2:2 D2:1.g D2:1.g >G1:2.s G1:1.g Bb1:1 D2:2 G1:1.g G#1:1 |
    >A1:2.s A1:1.g A1:1.g E2:2 E2:1.g D2:1 >A1:2.s r:2 C#2:1 E2:1 G2:1 C#2:1"""

WIDE_TUNE = """F5:6 D5:2 F5:4 Bb5:4 | A5:10 r:2 C5:2 F5:2 | G5:6 E5:2 G5:4 C6:4 | A5:12 r:4 | F5:6 D5:2 F5:4 Bb5:4 | C6:6 A5:2 F5:8 |
    G5:4 A5:4 Bb5:4 D6:4 | D6:6 C#6:7 r:3"""

CHORDS = "Dm F Gm A Dm F Gm A Bb F C Dm Bb F Gm A"
FIFTHS = {"Dm": "D3+A3", "F": "F3+C4", "A": "A2+E3", "Gm": "G2+D3", "Bb": "Bb2+F3", "C": "C3+G3"}
PICKED = {"Bb": "Bb3 D4 F4 D4 Bb4 F4 D4 F4", "F": "A3 C4 F4 C4 A4 F4 C4 F4", "C": "G3 C4 E4 C4 G4 E4 C4 E4", "Dm": "A3 D4 F4 D4 A4 F4 D4 F4",
          "Gm": "G3 Bb3 D4 Bb3 G4 D4 Bb3 D4", "A": "A3 D4 E4 C#4 A4 E4 C#4 G4"}


def gallop(bars):
    """Palm-muted fifths: rest, da-dum, rest, da-dum."""
    return " | ".join(" ".join(f"r:2 <{FIFTHS[c]}:1.m {FIFTHS[c]}:1.m r:2 <{FIFTHS[c]}:1.m {FIFTHS[c]}:1.m" for c in b.split("/") * (2
        if "/" not in b else 1)) for b in bars.split())


def picking(bars):
    return " | ".join(" ".join(f"{'>' if i % 4 == 0 else ''}{n}:2" for i, n in enumerate(PICKED[c].split())) for c in bars.split())


TRUMPETS = """r:8 >F5+A5:1 F5+A5:1 F5+A5:2 r:4 | r:8 >C#5+E5:1 C#5+E5:1 C#5+E5:2 E5+G5:3.f r:1 | r:8 >D5+G5:1 D5+G5:1 D5+G5:2 r:4 |
    >E5+G5:1 E5+G5:1 E5+G5:2 r:4 C#5+E5:2 E5+G5:2 >D5+F5:4.f | r:8 >F5+A5:1 F5+A5:1 F5+A5:2 r:4 | r:8 >A4+C5:1 A4+C5:1 A4+C5:2 >C5+Eb5:3.f r:1 |
    >Bb4+D5:7.c r:1 >D5+F5:7.c r:1 |
    >E5+G5:1 E5+G5:1 E5+G5:2 r:4 C#5+E5:2 E5+G5:2 >D5+F5:3.f r:1 |
    D4+F4+Bb4:14.c r:2 | C4+F4+A4:14.c r:2 | C4+E4+G4:14.c r:2 | r:4 >A4+D5+F5:1 A4+D5+F5:1 A4+D5+F5:2 r:4 >A4+D5+F5:1 A4+D5+F5:1 A4+D5+F5:2 |
    D4+F4+Bb4:14.c r:2 | C4+F4+A4:14.c r:2 | >Bb4+D5:3.c r:1 >D5+G5:3.c r:1 >D5+G5:3.c r:1 >G5+Bb5:3.c r:1 |
    >A4+D5+E5:6.z r:2 >A4+C#5+E5:1 A4+C#5+E5:1 A4+C#5+G5:2 >A4+C#5+G5:3.f r:1"""

LOW = """>D3:3 r:5 >D3:2 r:2 A2:2 C3:2 | >F2:3 r:5 >A2:3 r:5 | >G2:3 r:5 >G2:2 r:2 D3:2 E3:2 | >A2:3 r:3 E3:2 >A2:2 C#3:2 >D3:3 r:1 |
    >D3:3 r:5 >D3:2 r:2 C3:2 A2:2 | >F2:3 r:5 >F2:3 r:3 Eb3:2 |
    >G2:3 r:5 >Bb2:3 r:5 | >A2:3 r:3 E3:2 >A2:2 C#3:2 >D3:3 r:1 | >Bb2:6 r:2 >Bb2:2 r:2 F2:2 r:2 | >A2:6 r:2 >F2:2 r:2 A2:2 r:2 |
    >C3:6 r:2 >C3:2 r:2 G2:2 r:2 | >D3:3 r:5 >D3:3 r:5 |
    >Bb2:6 r:2 >Bb2:2 r:2 F2:2 r:2 | >A2:6 r:2 >F2:2 r:2 D3:2 r:2 | >G2:3 r:1 >G2:3 r:1 >G2:3 r:1 >G2:2 r:2 |
    >A2:7 r:1 >A2:1 A2:1 A2:2 >A2:3 r:1"""

RIDE = """>F5:2 F5:1 F5:1 F5:2 D5:2 >F5:2 F5:1 F5:1 >Bb5:2 Bb5:1 Bb5:1 | >A5:3 A5:1 A5:2 F5:2 >A5:2.f r:2 >C5:2 >F5:2 |
    >G5:2 G5:1 G5:1 G5:2 E5:2 >G5:2 G5:1 G5:1 >C6:2 C6:1 C6:1 |
    >A5:3 A5:1 A5:2 F5:2 >A5:2 D5:1 E5:1 >F5:2 A5:2 | >F5:2 F5:1 F5:1 F5:2 D5:2 >F5:2 F5:1 F5:1 >Bb5:2 Bb5:1 Bb5:1 |
    >C6:2 C6:1 C6:1 C6:2 A5:2 >F5:3 A5:1 >C6:4.f |
    >G5:2 G5:1 G5:1 >A5:2 A5:1 A5:1 >Bb5:2 Bb5:1 Bb5:1 >D6:2 D6:1 D6:1 | >D6:2 D6:1 D6:1 D6:2 >C#6:2 C#6:2 A5:1 C#6:1 >E6:4.d"""
RIDE_2 = """>D5:2 D5:1 D5:1 D5:2 Bb4:2 >D5:2 D5:1 D5:1 >F5:2 F5:1 F5:1 | >F5:3 F5:1 F5:2 C5:2 >F5:2.f r:2 >A4:2 >C5:2 |
    >E5:2 E5:1 E5:1 E5:2 C5:2 >E5:2 E5:1 E5:1 >G5:2 G5:1 G5:1 |
    >F5:3 F5:1 F5:2 D5:2 >F5:2 A4:1 C5:1 >D5:2 F5:2 | >D5:2 D5:1 D5:1 D5:2 Bb4:2 >D5:2 D5:1 D5:1 >F5:2 F5:1 F5:1 |
    >A5:2 A5:1 A5:1 A5:2 F5:2 >C5:3 F5:1 >A5:4.f |
    >D5:2 D5:1 D5:1 >F5:2 F5:1 F5:1 >G5:2 G5:1 G5:1 >Bb5:2 Bb5:1 Bb5:1 | >A5:2 A5:1 A5:1 A5:2 >G5:2 G5:2 E5:1 G5:1 >A5:4.d"""


def tremolo(bars):
    """The same chords picked as fast as the wrist allows."""
    return " | ".join(" ".join(f"{'>' if i % 4 == 0 else ''}{n}:1" for i, n in enumerate(PICKED[c].split() * 2)) for c in bars.split())


def build():
    s = Song("wave_express", 120, 16, swing=.59, rooms={"spring": spring()})
    far = echo(s, 3, .40, 2300)
    s.bus("bass", -21.8, bands=[("peak", 180, 1.0, .8)], squeeze=3)
    s.bus("bd", -24.5, send={"room": -15}, loose=.003)
    s.bus("train", -26.5, place=.06, send={"room": -10, "plate": -22}, late=.003, loose=.004)
    s.bus("shaker", -36.0, place=-.42, send={"room": -14}, loose=.004)
    s.bus("cast", -34.0, place=.62, send={"room": -9, "plate": -14}, loose=.004)
    s.bus("chug", -30.0, place=-.50, send={"room": -14, "spring": -20}, loose=.004)
    s.bus("twang", -21.8, place=.08, send={"spring": -9, "room": -18}, loose=.004, sway=(6.0, .22))
    s.bus("picked", -26.5, place=.48, send={"spring": -10}, loose=.005, sway=(6.0, .30))
    s.bus("whistle", -22.0, place=-.05, send={"hall": -10, far: -13}, loose=.004)
    s.bus("fills", -27.5, send={"room": -9, "plate": -18}, loose=.003)
    s.bus("post", -31.0, send={"room": -8, "spring": -14}, loose=.002)

    s.play("bass", t.bass, LINE, rubber=.62)
    low, sn, ten = bass_line("exp-bd"), snare_voice("exp-sn", tune=180), tenor_line("exp-ten")
    s.hit("bd", low, "X...o...x...o... X...o...x...o.g. X...o...x...o... X...o...x.o.x...", times=4)
    s.hit("train", sn, "ggogggxgggogggxg ggogggxgggogggxo ggogggxgggogggxg ggogggxgg.xgxgxx "
                       "ggogggxgggogggxg ggogggxgggogggxo ggogggxgggogggxg gx.gxgxgx.gxf...", gain=.85)
    s.hit("train", sn, "ggogggxgggogggxg ggogggxgggogggxg ggogggxgggogggxo ggogggxgx.ggx.gg "
                       "ggogggxgggogggxg ggogggxgggogggxo ggogggxgggogggxg gxggxgxxz.z.zzzz", bar=8, gain=.8)
    s.hit("train", pool(d.brush, "exp-brush"), "..o...x...o...x.", times=16)
    s.hit("shaker", pool(d.shaker, "exp-shk"), "g.oxg.oxg.oxg.ox", times=16)
    s.hit("cast", pool(d.castanet, "exp-cast"), "................ ..........x.xgxg ................ ....x.xgxg......", times=4)
    s.play("chug", t.string, gallop("Dm F/A Gm A/Dm Dm F/F Gm/Bb A/Dm Bb F C Dm Bb F Gm A"), kind="twang", gain=.8)
    s.play("twang", t.string, MINOR.replace(":8.n", ":8.nv"), octave=-1, kind="twang", short=1.05, gain=.95)
    s.play("picked", t.string, picking("Bb F C Dm Bb F Gm A"), bar=8, kind="twang", gain=.62, short=1.6)
    s.sing("whistle", t.whistle, WIDE_TUNE, bar=8, glide=.07, scoop=.9, vibrato=(5.4, .26, .2))
    s.play("twang", t.string, "r:16 | r:16 | r:16 | r:4 >D4:3.v C4:1 D4:2 F4:2 A3:4.v | r:16 | r:16 | r:16 | r:16", bar=8, kind="twang", gain=.8)
    s.hit("fills", low | ten, "................ ................ ................ ..........4.33.. "
                              "................ ................ ................ ........55443321", times=2)
    r = s.buses["post"].r
    for bar, step, sound, place in ((0, 0, d.vibraslap(.8, r), .4), (7, 14, d.bell(.8, r), .35), (7, 12, d.tape(.42, r), -.5),
            (8, 0, d.vibraslap(.8, r), -.4), (15, 8, d.stamp(.9, r), 0)):
        s.sound("post", sound, bar, step, place)

    # --- heat: trumpets from over the ridge, hand claps, galloping tenors
    s.bus("boots", -27.0, "heat", send={"room": -9, "plate": -20}, loose=.002)
    s.bus("corps", -26.0, "heat", place=.05, send={"room": -10, "plate": -20}, loose=.002)
    s.bus("tenors", -25.5, "heat", place=-.1, send={"room": -10, "plate": -18}, loose=.003)
    s.bus("horns", -22.8, "heat", send={"room": -12, "hall": -13, far: -17}, loose=.006, squeeze=2)
    s.bus("tuba", -25.5, "heat", place=-.05, send={"room": -12}, loose=.005)
    s.bus("claps", -28.0, "heat", send={"room": -7}, loose=.004)
    s.hit("boots", pool(d.boots, "express-boots", 6, 3), "X...x...X...x...", times=16)
    corps = snare_voice("exp-corps", tight=.7, tune=205)
    s.hit("corps", corps, "XggxXggxXggxXgxx XggxXggxXggxXgxx XggxXggxXggxXgxx XggxXggxxxxx....", times=4, gain=.8)
    for bar in (3, 7, 11, 15):
        s.roll("corps", corps, bar, 12, 4, .25, .8)
    s.hit("tenors", ten, "2.112.113.224.33 2.112.113.224.33 2.112.113.224.33 5.445.334.223.11", times=4)
    s.play("horns", t.brass, TRUMPETS, players=SECTION, short=.88)
    s.play("tuba", t.brass, LOW, kind="trombone", short=.9, art="")
    s.play("tuba", t.brass, LOW, kind="tuba", short=.9, octave=-1, gain=.85)
    s.hit("claps", pool(d.clap, "exp-clap", people=5), "..x.x.x...x.x.xx", times=16)

    # --- chaos: runaway train
    s.bus("lead", -22.0, "chaos", bands=[("peak", 1300, -2.0, .7), ("peak", 2600, -2.5, .8)], send={"room": -12, "hall": -15}, loose=.005,
        squeeze=2.5)
    s.bus("surf", -26.0, "chaos", place=.2, send={"spring": -9}, loose=.003)
    s.bus("bells", -28.0, "chaos", place=-.2, send={"hall": -9})
    s.bus("stars", -30.5, "chaos", place=.35, send={"plate": -12}, loose=.003)
    s.bus("double", -24.0, "chaos", send={"room": -10}, loose=.002)
    s.bus("crash", -26.0, "chaos", send={"plate": -14})
    s.bus("air", -29.5, "chaos", send={"plate": -10})
    for part, second, bar in ((MINOR_RIFF, MINOR_RIFF_2, 0), (RIDE, RIDE_2, 8)):
        s.play("lead", t.brass, part, bar=bar, players=((-.40, -6), (.10, 4)), short=.92)
        s.play("lead", t.brass, second, bar=bar, players=((.45, 5),), short=.92, gain=.9)
        s.play("lead", t.brass, part, bar=bar, players=((-.1, 3),), short=.92, octave=-1, gain=.8, kind="trombone")
    s.play("surf", t.string, tremolo(CHORDS), octave=1, kind="twang", gain=.85)
    s.play("stars", t.mallet, tremolo(CHORDS), octave=2, kind="xylo", gain=.8)
    s.play("bells", t.mallet, """D5:8 r:8 | A4:8 r:8 | G4:8 r:8 | A4:12 D5:4 | D5:8 r:8 | A4:8 r:8 | G4:8 r:8 | A4:12 D5:4 | Bb4:8 r:8 |
        A4:8 r:8 | C5:8 r:8 | D5:8 r:8 |
        Bb4:8 r:8 | A4:8 r:8 | G4:8 r:8 | A4:8 A4:8""", kind="tubular")
    s.hit("double", corps, "XgxxXgxxXgxxXgxx XgxxXgxxXgxxXxXX", times=8)
    s.hit("double", low, "X..xX..xX..xX..x", times=16)
    s.hit("double", pool(d.clap, "exp-clap2", people=8), "x...x...x...x...", times=16, gain=.8)
    s.hit("double", pool(d.castanet, "exp-cast2"), "xgxgxgxgxgxgxgxg", times=16, gain=.8, place=.4)
    s.hit("crash", pool(d.crash, "exp-crash", 3, 2), "X............... ........x.......", times=8)
    r = s.buses["air"].r
    for bar in range(0, 16, 2):
        s.sound("air", t.riser(1.9, r), bar, 16.8)
        s.sound("air", d.whip(1, r), bar, 15.2, place=.5 if bar % 4 else -.5, gain=1.2)
    return s, s.master((-18, -16, -14), bands=[("low", 90, 1.0), ("peak", 1000, -1.5, .6), ("peak", 3000, -1.0, .8), ("high", 8000, .5)])
