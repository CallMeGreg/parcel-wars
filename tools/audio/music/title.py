"""Title: the postman whistles on his round. Relaxed, sure of himself, up to something. F major, 108 BPM, swung sixteenths."""
import re

from synth import drums as d
from synth import tones as t
from synth.score import Song, bass_line, pool, snare_voice

from .theme import BASS, SECOND, SECTION, THEME, TRIO

LINE = """>F1:3 r:1 F1:1.g F2:1.p r:2 r:2 C2:1 D2:1 Eb2:2 C2:1.g F2:1.p | >F1:3 r:1 F1:1.g F2:1.p r:2 Ab1:1 A1:1 C2:2 D2:2 C2:2 |
    >F1:3 r:1 F1:1.g F2:1.p r:2 r:2 C2:1 D2:1 Eb2:2 C2:1.g F2:1.p | >Bb1:3 r:1 B1:2 r:2 >C2:3 r:1 C2:1.g D2:1 E2:2 |
    >F1:4 r:2 C2:2 >F2:2.p r:2 C2:1.g D2:1 E2:2 | >D2:4 r:2 A1:2 >G1:3 r:1 G1:1.g A1:1 B1:2 |
    >C2:4 r:2 G1:2 >C3:2.p r:2 G1:1.g A1:1 Bb1:1 B1:1 | >C2:3 r:1 E2:2 G2:2 >C2:3 r:1 >F2:2 C2:1 A1:1 |
    >F1:4 r:2 C2:2 >F2:2.p r:2 C2:1.g D2:1 F2:2 | >F1:3 r:1 A1:2 C2:2 >Eb2:3 r:1 C2:1.g F2:1.p A1:2 |
    >Bb1:3 r:1 D2:2 F2:2 >B1:3 r:1 D2:2 B1:2 | >C2:3 r:1 F1:2 C2:2 >C2:2 E2:2 >F1:3 r:1 |
    >Bb1:6 r:2 F2:3 r:1 D2:2 F2:2 | >A1:6 r:2 E2:3 r:1 C#2:2 E2:2 | >D2:6 r:2 A2:3 r:1 F2:2 A2:2 | >F#2:6 r:2 D2:3 r:1 A1:2 F#1:2 |
    >G1:6 r:2 D2:3 r:1 Bb1:2 D2:2 | >Bb1:6 r:2 F2:3 r:1 Db2:2 F2:2 | >C2:4 r:2 A1:2 >D2:4 r:2 F#2:2 |
    >G1:3 r:1 B1:2 D2:2 >C2:3 r:1 D2:1 E2:1 G2:2.p"""

F, DM, G7, C9, F7 = "A4+C5+D5", "A4+C5+F5", "B4+D5+F5", "Bb4+D5+E5", "A4+C5+Eb5"


def strum(*chords):
    """One bar of small guitar per pair of chords: the backbeat, and a light push before the next beat."""
    return " | ".join(f"r:4 {a}:2 r:1 {a}:1.m r:2 {b}:1.m r:1 {b}:2 r:1 {b}:1.m" for a, b in chords)


GUITAR = strum((F, F), (F, F), (F, F), (G7, C9), (F, F), (DM, G7), (C9, C9), (C9, F), (F, F), (F7, F7), ("Bb4+D5+F5", G7), (DM, F))
TRIO_GUITAR = strum(("Bb4+D5+F5",) * 2, ("A4+C#5+G5",) * 2, ("A4+D5+F5",) * 2, ("A4+C5+F#5",) * 2, ("Bb4+D5+G5",) * 2, ("Bb4+C#5+G5",) * 2,
                    ("A4+C5+F5", "A4+C5+F#5"), ("B4+D5+F5", C9))

BACKING = """A3+C4+F4:3 r:7 A3+C4+F4:3 r:3 | A3+C4+F4:3 r:5 B3+D4+F4:4 r:4 | Bb3+D4+E4:3 r:7 Bb3+D4+E4:3 r:3 |
    Bb3+D4+E4:4 r:4 Bb3+D4+E4:3 r:1 >A3+C4+F4:3 r:1 |
    A3+C4+F4:3 r:7 A3+C4+F4:3 r:3 | A3+C4+Eb4:4 r:4 A3+C4+Eb4:7 r:1 | Bb3+D4+F4:6 r:2 B3+D4+F4:6 r:2 |
    A3+C4+F4:3 r:5 Bb3+C4+E4:3 r:1 >A3+C4+F4:3 r:1"""


def build():
    s = Song("title", 108, 28, swing=.575)
    s.bus("bass", -21.5, bands=[("peak", 180, 1.5, .8)], squeeze=3, late=.003)
    s.bus("bd", -24.5, send={"room": -14}, loose=.003)
    s.bus("kit", -28.0, place=.06, send={"room": -9, "plate": -20}, late=.007, loose=.005)
    s.bus("rim", -30.0, place=.16, send={"room": -8, "plate": -18}, late=.006, loose=.003)
    s.bus("snaps", -28.5, send={"room": -7, "plate": -16}, late=.005, loose=.005)
    s.bus("box", -29.5, place=-.18, send={"room": -10})
    s.bus("shaker", -38.0, place=.6, send={"room": -14}, loose=.005)
    s.bus("guitar", -29.0, place=-.50, send={"room": -11}, loose=.005)
    s.bus("whistle", -21.8, place=.05, send={"room": -14, "plate": -11}, loose=.004)
    s.bus("glock", -29.5, place=.48, send={"plate": -9}, loose=.005)
    s.bus("xylo", -26.0, place=.25, send={"room": -11, "plate": -16}, loose=.005)
    s.bus("bone", -22.5, place=-.12, send={"room": -12, "plate": -12}, loose=.004)
    s.bus("reeds", -31.0, place=.24, send={"plate": -10}, loose=.008)
    s.bus("horns", -22.5, send={"room": -12, "plate": -13}, loose=.007, squeeze=1.6)
    s.bus("low", -27.0, place=.12, send={"room": -11, "plate": -16}, loose=.007)
    s.bus("post", -28.0, send={"room": -9, "plate": -15}, loose=.001)

    s.play("bass", t.bass, LINE, rubber=.7, tone=.9)
    s.play("bass", t.bass, BASS, bar=20, rubber=.75)

    low, sn = bass_line("title-bd"), snare_voice("title-sn", wires=.8)
    calm, walk = "X.....o...x.....", "X.....o.x.....o."
    s.hit("bd", low, f"{calm} {calm} {calm} X...o...X.....o. {calm} {walk} {calm} {walk} {calm} {calm} {walk} X...o...X...x...")
    s.hit("bd", low, f"{calm} {calm} {calm} {calm} {calm} {calm} {walk} X...o...X.o.o.o.", bar=12, gain=.85)
    s.hit("bd", low, f"X.....o...X..... {walk} X.....o...X..... X...o...X.....o. "
                     "X.....o...X..... X.....o...X...o. X.....o.X.....o. X...o...X...X...", bar=20)
    s.hit("rim", pool(d.rim, "title-rim"), "....x.......x... ....x.......x..g", times=6)
    s.hit("snaps", pool(d.snap, "title-snap"), "....x.......x...", times=20)
    s.hit("kit", pool(d.brush, "title-brush"), "o.g.x.gg.go.x.g.", times=12)
    s.hit("kit", pool(d.brush, "title-brush"), "o.g.x.g..g..x.gg", bar=12, times=8, gain=.8)
    s.hit("kit", sn, "..g.x.gg..g.x.g. g.g.x.ggg.g.x.gg ..g.x.gg..g.x.g. g.g.x.gog.ogx.zg "
                     "..g.x.gg..g.x.g. ..g.x.gg..gxx.gg g.g.x.ggg.g.x.gg g.g.x.g.x.g.x...", bar=20)
    for bar, step, n, a, b in ((3, 12, 4, .10, .45), (11, 14, 2, .15, .4), (19, 8, 8, .08, .62), (27, 13, 3, .1, .4)):
        s.roll("kit", sn, bar, step, n, a, b)
    s.hit("box", pool(d.carton, "title-box"), "x.........o..... x.......o.....g.", times=14)
    s.hit("box", pool(d.flap, "title-flap"), "............o... ............o.g.", times=4, bar=20)
    s.hit("shaker", pool(d.shaker, "title-shk"), "g.ogg.ogg.ogg.og", times=28)
    s.play("guitar", t.string, GUITAR, kind="nylon", strum=.011, gain=.8, short=.8)
    s.play("guitar", t.string, TRIO_GUITAR, bar=12, kind="nylon", strum=.013, gain=.75, short=.8)
    s.play("guitar", t.string, GUITAR.split(" | ", 4)[4], bar=20, kind="banjo", strum=.008, gain=.75, short=.7)

    s.play("glock", t.mallet, "r:16 | r:8 F6:2 >Ab6:2 G6:4 | r:16 | r:16", kind="glock", gain=.8)
    s.play("xylo", t.mallet, "r:16 | r:4 A5:2 G5:2 F5:2 >Ab5:2 G5:4 | r:16 | r:8 r:2 C5:1 D5:1 E5:1 G5:1 Bb5:1 C6:1", kind="xylo", gain=.7)
    detached = re.sub(r"(\w+):3 (\w+):3", r"\1:2.4 r:.6 \2:2.4 r:.6", THEME)
    s.sing("whistle", t.whistle, detached, bar=4, glide=.055, scoop=.7)
    s.play("glock", t.mallet, """r:8 C6:2 A6:2 r:4 | r:16 | r:8 D6:2 Bb6:2 r:4 | r:12 A6:2 F6:2 | r:8 C6:2 A6:2 r:4 | r:16 |
        r:8 F6:2 D6:2 B5:4 | r:12 F6:2 A6:2""",
           bar=4, kind="glock", gain=.7)
    s.sing("bone", t.slide_bone, TRIO, bar=12, octave=-1, glide=.07, gain=.8)
    s.play("reeds", t.reeds, """D4+F4+A4:14 r:2 | C#4+E4+G4:14 r:2 | D4+F4+A4:14 r:2 | C4+D4+F#4:14 r:2 | Bb3+D4+G4:14 r:2 | Bb3+Db4+G4:14 r:2 |
        C4+F4+A4:8 C4+F#4+A4:7 r:1 | B3+D4+F4:8 Bb3+E4+G4:6 r:2""", bar=12, gain=.6)
    s.play("xylo", t.mallet, """r:10 A5:1 Bb5:1 D6:2 F5:2 | r:10 G5:1 A5:1 C#6:2 E5:2 | r:10 A5:1 D6:1 F6:2 D6:2 | r:10 F#5:1 A5:1 D6:2 C6:2 |
        r:10 G5:1 Bb5:1 D6:2 G5:2 | r:10 F5:1 Bb5:1 Db6:2 G5:2 | r:16 |
        r:8 E5:1 F5:1 F#5:1 G5:1 A5:1 Bb5:1 B5:1 C6:1""", bar=12, kind="xylo", gain=.62)
    s.play("horns", t.brass, THEME, bar=20, players=((-.30, -4), (-.12, 5)), short=.94, gain=.86)
    s.play("horns", t.brass, SECOND, bar=20, players=((.30, 4),), short=.94, gain=.78)
    s.play("low", t.brass, BACKING, bar=20, players=SECTION[:1], kind="trombone", gain=.72, short=.95)
    s.play("xylo", t.mallet, THEME, bar=20, kind="xylo", octave=0, gain=.75)
    s.play("glock", t.mallet, THEME, bar=20, kind="glock", octave=1, gain=.6)

    r = s.buses["post"].r
    for bar, step, sound, place in ((0, 0, d.bell(.7, r), .35), (3, 8, d.stamp(.9, r), -.2), (3, 12.2, d.tape(.40, r), -.5),
            (11, 14, d.bell(.9, r), .35), (19, 12.2, d.tape(.42, r), .5),
                                    (27, 8, d.stamp(.8, r), -.2), (27, 10, d.stamp(1, r), -.2), (27, 14, d.bell(1, r), .35)):
        s.sound("post", sound, bar, step, place)
    return s, s.master((-18,), bands=[("low", 100, 1.0), ("peak", 1000, -1.2, .6), ("peak", 2800, -1.0, .8)])
