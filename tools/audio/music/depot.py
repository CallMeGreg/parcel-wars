"""The Depot: the doors are shut, the radio is on and nobody is shooting. An electric piano, an upright bass that takes its time, brushes and
somebody at the vibes. As far from the road as it gets: slow, dark and with a lot of room between the notes. F major, 80 BPM."""
from synth import drums as d
from synth import tones as t
from synth.score import Song, bass_line, pool

LINE = """>F1:7 r:3 C2:4 r:2 | >D2:6 r:2 G1:6 r:2 | >G1:7 r:3 D2:4 r:2 | >C2:6 r:2 F1:6 r:2 | >F1:7 r:3 C2:4 r:2 | >F1:7 r:3 A1:4 r:2 |
    >Bb1:6 r:2 B1:6 r:2 | >C2:6 r:2 C2:3 r:3 A1:2 |
    >Bb1:7 r:3 F2:4 r:2 | >A1:7 r:3 E2:4 r:2 | >D2:7 r:3 A1:4 r:2 | >F#2:7 r:3 D2:4 r:2 | >G1:7 r:3 D2:4 r:2 | >Bb1:7 r:3 Db2:4 r:2 |
    >C2:6 r:2 D2:6 r:2 | >G1:6 r:2 C2:4 r:2 C2:2 |
    >D2:7 r:3 A1:4 r:2 | >G1:7 r:3 D2:4 r:2 | >D2:7 r:3 A1:4 r:2 | >G1:7 r:3 D2:4 r:2 | >Bb1:7 r:3 F2:4 r:2 | >A1:6 r:2 D2:6 r:2 |
    >G1:7 r:3 D2:4 r:2 | >C2:7 r:3 C2:2 A1:2 G1:2"""

# No chord has a note a semitone under the melody.
VOICE = {"F6": "A3+C4+D4+G4", "Dm9": "F3+A3+C4+E4", "Dm7": "F3+A3+C4+D4", "G13b9": "F3+Ab3+B3+E4", "G13": "F3+A3+B3+E4", "Gm7": "F3+Bb3+D4+G4",
         "C13": "E3+Bb3+D4+A4", "F13": "Eb3+A3+D4+G4", "Bbmaj9": "D3+A3+C4+F4", "Bdim": "D3+Ab3+B3+F4", "Am7": "E3+G3+C4+E4",
         "A7": "G3+C#4+E4+A4", "D7": "F#3+C4+D4+A4", "Bbm6": "F3+G3+Bb3+Db4", "C9sus": "F3+Bb3+D4+G4"}
CHORDS = """F6 Dm9/G13b9 Gm7 C13/F6 F6 F13 Bbmaj9/Bdim F6/C13
    Bbmaj9 A7 Dm7 D7 Gm7 Bbm6 F6/D7 G13/C9sus
    Dm7 G13 Dm7 G13 Bbmaj9 Am7/D7 Gm7 C13"""


def comp(one, two):
    """One bar per chord, or per 'chord/chord'."""
    pairs = [c.partition("/") for c in CHORDS.split()]
    return " | ".join((two if b else one).format(a=VOICE[a], b=VOICE.get(b)) for a, _, b in pairs)


# The call of the main theme with a bar of nothing after it, then its middle part at the speed of a yawn.
VIBES = """r:2 F5:3 C5:3 >A5:8 | r:8 Ab5:3 G5:5 | r:2 G5:3 D5:3 >Bb5:8 | r:8 G5:2 E5:2 F5:4 |
    r:2 F5:3 C5:3 >A5:8 | r:8 A5:2 C6:2 Eb6:4 | r:2 D6:3 Bb5:3 >F6:8 | r:8 G5:2 E5:2 F5:4 |
    D5:6 F5:6 A5:4 | G5:6 E5:2 C#5:8 | D5:6 F5:6 A5:4 | C6:6 A5:2 F#5:8 |
    Bb5:6 A5:2 G5:8 | Db6:6 C6:2 Bb5:8 | A5:8 F#5:8 | G5:6 B5:2 D6:4 C6:4 |
    F5:3 C5:3 >A5:10 | r:16 | F5:3 C5:3 >C6:10 | r:16 | F5:3 D5:3 >A5:10 | r:8 G5:4 F#5:4 | F5:3 D5:3 >Bb5:10 | r:16"""

ANSWERS = """r:16 | r:4 E4:3 G4:3 A4:6 | r:16 | r:4 E4:3 D4:3 B3:6 | r:16 | r:16 | r:16 | r:4 E4:3 G4:3 A4:6"""


def build():
    s = Song("depot", 80, 24, swing=.62)
    s.bus("bass", -21.5, send={"room": -16}, squeeze=2, loose=.005, late=.006)
    s.bus("rhodes", -23.5, send={"room": -14, "hall": -13}, bands=(("high", 3500, -3.0),), loose=.006, sway=(2.0, .35), late=.004)
    s.bus("pad", -31.0, send={"hall": -10}, bands=(("high", 2500, -5.0),), loose=.010)
    s.bus("vibes", -24.0, place=.12, send={"plate": -9, "hall": -12}, bands=(("high", 4000, -3.0),), loose=.007)
    s.bus("marimba", -26.5, place=-.25, send={"room": -11, "hall": -12}, loose=.006)
    s.bus("glock", -37.0, place=.4, send={"hall": -5}, loose=.008)
    s.bus("brush", -34.5, place=.05, send={"room": -10, "plate": -18}, bands=(("high", 5000, -4.0),), late=.010, loose=.006)
    s.bus("bd", -28.0, send={"room": -14}, loose=.005)
    s.bus("rim", -36.0, place=.22, send={"room": -9, "hall": -14}, bands=(("high", 4000, -4.0),), late=.006, loose=.005)
    s.bus("post", -36.0, send={"hall": -8}, loose=.002)

    s.play("bass", t.string, LINE, kind="upright")
    s.play("rhodes", t.rhodes, comp("{a}:9 r:3 <{a}:3 r:1", "{a}:7 r:1 {b}:7 r:1"), gain=.6, strum=.014)
    s.play("pad", t.ensemble, comp("{a}:16", "{a}:8 {b}:8"), vowel="o", width=26, attack=.45, release=.7, gain=.6)
    s.play("vibes", t.mallet, VIBES, kind="vibes", gain=.75)
    s.play("marimba", t.mallet, ANSWERS, bar=16, kind="marimba", gain=.65)
    s.play("glock", t.mallet, "r:8 E6:4 C7:4", bar=7, kind="glock", gain=.5)
    s.play("glock", t.mallet, "r:8 A6:4 F6:4", bar=19, kind="glock", gain=.5)

    r = s.buses["brush"].r
    for half in range(48):
        s.sound("brush", d.brush(.42 if half % 2 else .5, r, sweep_=1.3), half // 2, half % 2 * 8, gain=.5)
    s.hit("brush", pool(d.brush, "depot-brush"), "....o.......o... ....o.......o.g.", times=12)
    s.hit("bd", bass_line("depot-bd", knock=.4), "x.........o..... x.......g.o.....", times=12)
    s.hit("rim", pool(d.rim, "depot-rim"), "............o... ................", bar=8, times=8)
    r = s.buses["post"].r
    s.sound("post", d.bell(.45, r), 7, 12, .4)
    s.sound("post", d.bell(.4, r, f=1760), 23, 8, .4)
    return s, s.master((-20,), bands=[("low", 100, 1.0), ("peak", 2600, -1.5, .8), ("high", 7000, -2.0)], glue=1.4)
