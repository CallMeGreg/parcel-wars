"""The Depot: a shop with a radio on. Vibes, marimba, upright bass, brushes and whatever the staff can drum on. F major, 96 BPM."""
from synth import drums as d
from synth import tones as t
from synth.score import Song, bass_line, pool

LINE = """>F1:4 r:2 F1:1.g F2:1 r:2 C2:2 D2:2 E2:2 | >D2:4 r:2 D2:1.g A1:1 >G1:4 r:2 A1:1 B1:1 | >G1:4 r:2 G1:1.g G2:1 r:2 F2:2 D2:2 Bb1:2 |
    >C2:4 r:2 C2:1.g G1:1 C2:4 r:1 E2:1 >F1:2 | >F2:4 r:2 F2:1.g C2:1 F1:4 r:1 F1:1.g G1:1 A1:1 | >Eb2:4 r:2 Eb2:1.g C2:1 >F1:4 r:2 A1:2 |
    >Bb1:4 r:2 D2:2 >B1:4 r:2 D2:2 | >C2:4 r:2 F1:2 >C2:3 r:1 >F1:3 r:1 |
    >Bb1:5 r:1 F2:2 Bb1:3 r:1 D2:2 C2:2 | >A1:5 r:1 E2:2 A1:3 r:1 C2:2 Bb1:2 | >G1:5 r:1 D2:2 G1:3 r:1 Bb1:2 A1:2 | >F1:5 r:1 C2:2 F2:4 r:4 |
    >E2:4 r:2 Bb1:2 >A1:4 r:2 C#2:2 | >D2:5 r:1 A1:2 D2:3 r:1 F2:2 A2:2 | >G2:5 r:1 D2:2 G1:3 r:1 A1:2 B1:2 |
    >C2:5 r:1 G1:2 C2:3 r:1 Db2:2 C2:2 |
    >D2:3 r:1 D2:1.g r:1 F2:1 G2:1 r:2 A2:2 r:1 G2:1 F2:1 C2:1 | >G1:3 r:1 G1:1.g r:1 B1:1 D2:1 r:1 F2:1 E2:1 D2:1 r:1 B1:1 C2:1 C#2:1 |
    >D2:3 r:1 D2:1.g r:1 F2:1 G2:1 r:2 C3:2./ r:1 A2:1 G2:1 F2:1 | >G1:3 r:1 G2:1 r:1 F2:1 E2:1 F2:1 D2:1 r:1 B1:1 D2:1 F2:1 E2:1 D2:1 |
    >Bb1:3 r:1 Bb1:1.g r:1 D2:1 F2:1 r:2 A2:2 r:1 F2:1 D2:1 Bb1:1 | >A1:3 r:1 A1:1.g C2:1 E2:2 >D2:3 r:1 Eb2:2 F#2:2 |
    >G2:3 r:1 G2:1.g r:1 D2:1 F2:1 G2:2 r:2 D2:2 Bb1:2 | >C2:3 r:1 C2:1.g r:1 E2:1 G2:1 >C3:2 r:6"""

VOICE = {"Fmaj9": "A3+C4+E4+G4", "F6": "A3+C4+D4+G4", "Dm9": "F3+A3+C4+E4", "G13b9": "F3+Ab3+B3+E4", "G13": "F3+A3+B3+E4", "Gm9": "Bb3+D4+F4+A4",
         "C13": "Bb3+D4+E4+A4", "F13": "Eb3+A3+D4+G4", "Bbmaj9": "A3+C4+D4+F4", "Bdim": "Ab3+B3+D4+F4", "Am7": "G3+C4+E4+A4",
             "Em7b5": "G3+Bb3+D4+E4",
         "A7b9": "G3+Bb3+C#4+E4", "C9sus": "Bb3+D4+F4+G4", "C7b9": "Bb3+Db4+E4+G4", "D7b9": "F#3+C4+Eb4+A4"}


def comp(chords, shape="{a}:5 r:2 <{a}:3 r:4 <{b}:2"):
    """Electric piano: one bar per chord, or per 'chord/chord'."""
    out = []
    for c in chords.split():
        a, _, b = c.partition("/")
        out.append((shape if not b else "{a}:5 r:3 {b}:5 r:3").format(a=VOICE[a], b=VOICE[b or a]))
    return " | ".join(out)


VIBES = """r:2 F5:2 C5:2 >A5:8 r:2 | r:2 C6:3 A5:1 G5:2 F5:2 >Ab5:2 G5:4 | r:2 G5:2 D5:2 >Bb5:8 r:2 | r:2 D6:3 Bb5:1 A5:2 G5:2 E5:2 F5:4 |
    r:2 F5:2 C5:2 >A5:8 r:2 | r:2 C6:3 A5:1 G5:2 A5:2 C6:2 >Eb6:4 | r:2 D6:2 Bb5:2 >F6:4 r:2 D6:4 | r:2 C6:3 Ab5:1 A5:2 G5:2 E5:2 F5:4"""

MARIMBA = """D5:3 C5:1 r:2 A4:2 r:2 C5:1 D5:1 F5:2 r:2 | E5:3 D5:1 r:2 C5:2 r:2 G4:1 A4:1 C5:2 r:2 |
    D5:3 Bb4:1 r:2 A4:2 r:2 F4:1 G4:1 Bb4:2 r:2 | C5:3 A4:1 r:2 G4:2 r:8 |
    r:2 G5:3 r:1 E5:2 C#5:3 r:1 Bb4:2 C#5:2 | D5:4 r:4 A5:3 F5:1 E5:2 r:2 | r:2 B4:1 D5:1 F5:2 A5:2 E5:4 r:4 |
    F5:3 D5:1 r:2 Bb4:2 Db5:3 Bb4:1 r:4"""

TALK = """F5:3 C5:3 >A5:6 r:4 | r:16 | F5:3 C5:3 >C6:6 r:4 | r:16 | F5:3 D5:3 >A5:6 r:4 | C6:4 A5:2 G5:2 F#5:2 Eb5:2 D5:4 |
    F5:3 D5:3 >Bb5:6 r:4 | r:4 A5:2 G5:2 >E5:4 r:4"""


def build():
    s = Song("depot", 96, 24, swing=.60)
    s.bus("bass", -20.3, send={"room": -17}, squeeze=2.5, loose=.004)
    s.bus("rhodes", -25.5, send={"room": -14, "plate": -14}, loose=.006, sway=(4.7, .45), late=.004)
    s.bus("vibes", -22.6, place=.12, send={"plate": -9}, loose=.006)
    s.bus("marimba", -21.8, place=-.18, send={"room": -11, "plate": -16}, loose=.005)
    s.bus("glock", -33.0, place=.4, send={"plate": -8}, loose=.006)
    s.bus("brush", -31.5, place=.05, send={"room": -10, "plate": -20}, late=.008, loose=.005)
    s.bus("bd", -26.5, send={"room": -14}, loose=.004)
    s.bus("box", -26.5, place=-.15, send={"room": -9}, loose=.004)
    s.bus("rim", -30.5, place=.22, send={"room": -8, "plate": -18}, loose=.004)
    s.bus("paper", -37.0, place=.38, send={"room": -12}, loose=.006)
    s.bus("post", -28.5, send={"room": -9, "plate": -16}, loose=.002)

    s.play("bass", t.string, LINE, kind="upright", short=.96)
    s.play("rhodes", t.rhodes, comp("Fmaj9 Dm9/G13b9 Gm9 C13/F6 Fmaj9 F13 Bbmaj9/Bdim F6/C13"), gain=.75, strum=.004)
    s.play("rhodes", t.rhodes, comp("Bbmaj9 Am7 Gm9 Fmaj9 Em7b5/A7b9 Dm9 G13 C9sus/C7b9"), bar=8, gain=.7, strum=.004)
    s.play("rhodes", t.rhodes, comp("Dm9 G13 Dm9 G13", "r:3 {a}:1 r:2 {a}:4 r:3 {a}:1 r:2"), bar=16, gain=.7)
    s.play("rhodes", t.rhodes, comp("Bbmaj9 Am7/D7b9 Gm9 C13"), bar=20, gain=.72, strum=.004)
    s.play("vibes", t.mallet, VIBES, kind="vibes", gain=.9)
    s.play("marimba", t.mallet, MARIMBA, bar=8, kind="marimba")
    s.play("vibes", t.mallet, TALK, bar=16, kind="vibes", gain=.85)
    s.play("marimba", t.mallet, """r:16 | r:2 F5:1 G5:1 A5:2 r:2 B4:1 D5:1 E5:2 r:4 | r:16 | r:2 E5:1 D5:1 B4:2 r:2 A4:1 B4:1 D5:2 r:4 | r:16 |
        r:16 | r:12 D5:1 F5:1 A5:2 |
        r:2 Bb4:1 D5:1 r:2 E4:1 G4:1 r:8""", bar=16, kind="marimba", gain=.85)
    s.play("glock", t.mallet, """r:16 | r:16 | r:16 | r:12 A6:2 C7:2 | r:16 | r:16 | r:12 F6:4 | r:16 | r:12 A6:2 F6:2 | r:16 | r:12 F6:2 D6:2 |
        r:8 E6:2 G6:2 C7:4 |
        r:16 | r:12 E6:2 A6:2 | r:16 | r:16 | r:12 E6:2 A6:2 | r:16 | r:12 G6:2 E6:2 | r:16 | r:16 | r:16 | r:12 A6:2 D7:2 |
        r:16""", kind="glock", gain=.7)

    # brushes, and a kit made of a box, a flap and a stamp
    r = s.buses["brush"].r
    for half in range(48):
        s.sound("brush", d.brush(.42 if half % 2 else .5, r, sweep_=.95), half // 2, half % 2 * 8, gain=.45)
    s.hit("brush", pool(d.brush, "depot-brush"), "....x..g.g..x.g. ....x..g..g.x..g", times=8)
    s.hit("brush", pool(d.brush, "depot-brush"), "....x..g.gg.x.g. ....x.gg..g.x.gg ....x..g.gg.x.g. ....x.gg.go.xogg", bar=16, times=2)
    s.hit("bd", bass_line("depot-bd", knock=.8), "x.......g.o..... x.......x.....g.", times=8)
    s.hit("bd", bass_line("depot-bd", knock=.8), "x.....g...o..... x.....o.x.....g.", bar=16, times=4)
    s.hit("box", pool(d.carton, "depot-box", f=118), "......g...o..... ..........o...g.", times=8)
    s.hit("box", pool(d.carton, "depot-box", f=118), "x.g..go...x..g.. x..g..o.g.x.g.og", bar=16, times=3)
    s.hit("box", pool(d.flap, "depot-flap"), "....o.......o... ....o..g....o.g.", bar=16, times=4)
    s.hit("rim", pool(d.rim, "depot-rim"), "............x... ....x........... ............x... ..............o.", times=4)
    s.hit("rim", pool(d.woodblock, "depot-wood", f=760), "..........o..o.. ................ ......o..o...... ................", bar=8, times=2,
        place=-.5)
    sheet = pool(lambda v, r2: d.paper(.10, r2, v, 1500, 6500), "depot-paper")
    s.hit("paper", sheet, "g.o.g.o.g.o.g.og", times=16)
    s.hit("paper", sheet, "g.ogg.ogg.ogg.oo", bar=16, times=8)
    r = s.buses["post"].r
    for bar, step, sound, place in ((3, 14.0, d.bell(.55, r), .4), (7, 8, d.stamp(.55, r), -.25), (7, 12, d.stamp(.8, r), -.25),
            (7, 14, d.bell(.65, r), .4),
                                    (11, 10, d.tape(.34, r, v=.7), -.5), (15, 8, d.stamp(.6, r), .3), (15, 11, d.stamp(.5, r), .3),
                                        (15, 13, d.tape(.42, r, v=.8), .45),
                                    (19, 4, d.stamp(.6, r), .25), (19, 12, d.stamp(.7, r), .25), (21, 14, d.bell(.45, r, f=1760), .4),
                                    (23, 4, d.stamp(.7, r), -.25), (23, 8, d.stamp(.9, r), -.25), (23, 10, d.tape(.55, r, v=.9), -.4),
                                        (23, 15, d.flap(.7, r), .1)):
        s.sound("post", sound, bar, step, place)
    return s, s.master((-18,), bands=[("low", 100, 1.0), ("peak", 2600, -1.0, .8), ("high", 9000, -1.0)], glue=1.6)
