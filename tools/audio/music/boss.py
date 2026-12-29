"""Boss: a forklift, three trucks, a drone the size of a house. Heavy machinery at full throttle, guitars on every bolt of it; the
reversing beeper keeps ruining the effect. D minor, 150 BPM."""
from synth import drums as d
from synth import tones as t
from synth.dsp import midi
from synth.score import Song, bass_line, melody, pool, shift, snare_voice, tenor_line

from .theme import MINOR, SECTION

STOMP = ">D2:3 >D2:3 >F2:2 r:2 >E2:2 Eb2:2 >D2:2"
LIMP = ">D2:3 >D2:3 >A1:2 r:2 >D2:2 >A1:2 C#2:2"
RIFF = f"""{STOMP} | >D2:3 >D2:3 >Ab2:2 r:2 >G2:2 F2:2 >E2:2 | {STOMP} | {LIMP} | {shift(STOMP, 5)} | {shift(LIMP, 5)} |
    >A1:3 >A1:3 >C2:2 r:2 >Bb1:2 A1:2 >G1:2 | >A1:2 r:2 >A1:2 r:2 >A1:1 r:7"""
MARCH = """>D2:2 r:2 A1:2 r:2 >D2:2 r:2 A1:2 C2:2 | >F1:2 r:2 C2:2 r:2 >A1:2 r:2 E2:2 C#2:2 | >G1:2 r:2 D2:2 r:2 >G1:2 r:2 Bb1:2 G1:2 |
    >A1:2 r:2 E2:2 r:2 >A1:2 C#2:2 >D2:2 r:2 |
    >D2:2 r:2 A1:2 r:2 >D2:2 r:2 C2:2 A1:2 | >F1:2 r:2 C2:2 r:2 >F1:2 r:2 A1:2 Eb2:2 | >G1:2 r:2 D2:2 r:2 >Bb1:2 r:2 F2:2 Bb1:2 |
    >A1:2 r:2 E2:2 r:2 >A1:2 C#2:2 >D2:2 r:2"""
CLIMB = """>D2:1 D2:1 r:1 D2:1 D2:2 D2:2 >D2:1 D2:1 r:1 D2:1 D2:2 D2:2 |
    """ * 4 + """>G1:1 G1:1 r:1 G1:1 G1:2 G1:2 >G1:1 G1:1 r:1 G1:1 G1:2 G1:2 |
    >G#1:1 G#1:1 r:1 G#1:1 G#1:2 G#1:2 >G#1:1 G#1:1 r:1 G#1:1 G#1:2 G#1:2 | >A1:2 r:14 | r:16"""

SNEER = """r:16 | r:16 | r:16 | >A3:4.w F3:2.w E3:2.w D3:2.w >F#3:2.w E3:4.w | r:16 | >D4:4.w Bb3:2.w A3:2.w G3:2.w >B3:2.w A3:4.w | r:16 |
    r:8 r:2 >E4:1.w C#4:1.w >A3:3.wf r:1"""

STEPS = {"17": ("F4+A4+D5", "D3+A3"), "18": ("G4+Bb4+Eb5", "Eb3+Bb3"), "19": ("G4+Bb4+E5", "E3+Bb3"), "20": ("A4+C5+F5", "F3+C4"),
    "21": ("Bb4+D5+G5", "G3+D4"), "22": ("B4+D5+G#5", "G#3+D4")}
RISING = " | ".join(f">{a}:2 r:1 {a}:2 r:1 {a}:2 >{a}:2 r:1 {a}:2 r:1 {a}:2" for a, _ in STEPS.values()) + " | >C#5+E5+A5:3.f r:13 | r:16"
RISING_LOW = " | ".join(f">{b}:7.c r:1 >{b}:7.c r:1" for _, b in STEPS.values()) + " | >A2+E3:3.f r:13 | r:16"
SHOUTS = """r:4 A4+D5+F5:1 r:7 A4+D5+F5:1 r:3 | r:4 A4+C5+F5:1 r:7 G4+C#5+E5:1 r:3 | r:4 G4+Bb4+E5:1 r:7 G4+Bb4+E5:1 r:3 |
    r:4 G4+C#5+E5:1 r:7 >F4+A4+D5:2.f r:2 |
    r:4 A4+D5+F5:1 r:7 A4+D5+F5:1 r:3 | r:4 A4+C5+F5:1 r:3 A4+C5+Eb5:7.c r:1 | >Bb4+D5+G5:2 r:6 >Bb4+D5+F5:2 r:6 |
    r:4 G4+C#5+E5:1 r:7 >F4+A4+D5:2.f r:2"""


def fifths(text, lowest="D2"):
    """A bass line as power chords. What is too low for a guitar goes up an octave."""
    return [(at, steps, [m + up, m + up + 7], v, art) for at, steps, (m,), v, art in melody(text) for up in ([12] if m < midi(lowest) else [0])]


def build():
    s = Song("boss", 150, 24)
    s.bus("riff", -20.8, bands=[("peak", 180, 2, .8)], squeeze=3, drive=.6, loose=.002)
    s.amp("left", -23.5, place=-.6, drive=6.0, loose=.003)
    s.amp("right", -23.5, place=.6, drive=6.0, loose=.003)
    s.bus("brass", -22.5, send={"room": -11, "plate": -20}, loose=.006, squeeze=2)
    s.bus("bd", -20.3, send={"room": -12, "plate": -20}, loose=.0015)
    s.bus("boots", -26.0, send={"room": -9, "plate": -20}, loose=.002)
    s.bus("snare", -22.3, place=.05, send={"room": -8, "plate": -16}, loose=.002, late=.002)
    s.bus("iron", -28.5, place=-.25, send={"room": -9, "plate": -12}, loose=.003)
    s.bus("tenors", -25.0, place=.1, send={"room": -10, "plate": -18}, loose=.002)
    s.bus("sneer", -22.0, place=.15, send={"room": -12, "plate": -14}, loose=.004)
    s.bus("theme", -21.5, send={"room": -12, "plate": -13}, loose=.006, squeeze=1.8)
    s.bus("bones", -28.5, place=.3, send={"room": -11, "plate": -16}, loose=.004)
    s.bus("shouts", -23.5, send={"room": -12, "plate": -12}, loose=.006, squeeze=1.8)
    s.bus("beeper", -29.5, place=-.35, send={"room": -7, "plate": -14}, loose=.001)
    s.bus("hat", -30.5, place=.35, send={"room": -14}, loose=.003)
    s.bus("crash", -27.0, send={"plate": -13})
    s.bus("air", -29.0, send={"plate": -11})
    s.bus("post", -27.0, send={"room": -9, "plate": -13}, loose=.002)

    for part, bar in ((RIFF, 0), (MARCH, 8), (CLIMB, 16)):
        s.play("riff", t.bass, part, bar=bar, rubber=.35, tone=1.15, short=.9)
        s.play("brass", t.brass, part, bar=bar, kind="tuba", short=.85, gain=.95)
        s.play("brass", t.brass, part, bar=bar, kind="trombone", short=.85, octave=1, players=((-.3, -6), (.3, 6)), gain=.95)
        for side in ("left", "right"):
            s.play(side, t.string, fifths(part), bar=bar, kind="twang", strum=.003, short=.95)
    low, ten = bass_line("boss-bd", tunes=(46, 55, 65, 78, 94)), tenor_line("boss-ten", tunes=(96, 120, 150, 188, 236))
    sn, corps = snare_voice("boss-sn", tune=172), snare_voice("boss-corps", tight=.6)
    s.hit("bd", low, "X.xX.xX.X.xX.xX. X.xX.xX.X.xXxxXx X.xX.xX.X.xX.xX. X.xX.xX.XxxxXxxx "
                     "X.xX.xX.X.xX.xX. X.xX.xX.X.xXxxXx X.xX.xX.X.xX.xX. X.x.X.x.XxxxXxxx")
    s.hit("bd", low, "X.xxX.xxX.xxX.xx X.xxX.xxX.xxXxxx X.xxX.xxX.xxX.xx X.xxX.xxXxxxXxxx", bar=8, times=2)
    s.hit("bd", low, "XxxxXxxxXxxxXxxx XxxxXxxxXxxxXxxx XxxxXxxxXxxxXxxx XxxxXxxxXxxxXxxx "
                     "XxxxXxxxXxxxXxxx XxxxXxxxXxxxXxxx X...x...x...x... x...x...x.x.xxxx", bar=16)
    s.hit("boots", pool(d.boots, "boss-boots", 6, 3), "X...x...X...x...", times=22)
    s.hit("snare", sn, "....R..g.g..R.g. ....R..g.g..R.gg ....R..g.g..R.g. ....R.ggR.ggR.xx "
                       "....R..g.g..R.g. ....R..g.g..R.gg ....R..g.g..R.g. x.x.R.x.R.xxzzzz")
    s.hit("snare", corps, "g.ggX.ggg.ggX.zg g.ggX.ggg.ggX.gg g.ggX.ggg.ggX.zg g.ggX.gXg.gXX.zz", bar=8, times=2)
    s.hit("snare", corps, "XggxggxgXggxggxg XggxggxgXggxggxg XggxggxgXggxggxg XggxggxgXggxggxx "
                          "XggxggxgXggxggxg XgxgXgxgXxXxXxXx R............... ................", bar=16)
    s.roll("snare", corps, 23, 8, 8, .10, .95)
    s.hit("iron", pool(d.clank, "boss-clank"), "........X....... ........X......o ........X....... ........X...o.o.", times=2)
    s.hit("iron", pool(d.clank, "boss-clank2", f=236, t60=.32), "....x.......x... ....x.......x..o", bar=8, times=4, gain=.8)
    s.hit("iron", pool(d.clank, "boss-clank"), "X.......x....... X.......x....... X.......x....... X.......x....... "
                                               "X.......x....... X...x...x...x... X............... ................", bar=16)
    s.hit("tenors", ten, "................ ............2.1. ................ ..........33221A "
                         "................ ............2.1. ................ ........55443322")
    s.hit("tenors", ten, "1.11..2.1.11..3. 1.11..2.1.11.32. 1.11..2.1.11..3. 1.11..2.33.44.5. "
                         "2.22..3.2.22..4. 3.33.4.4.5.5.EED A............... ................", bar=16)
    s.play("sneer", t.brass, SNEER, kind="trombone")
    s.play("bones", t.mallet, """r:16 | r:8 r:2 D6:1 Eb6:1 E6:1 F6:1 F#6:1 G6:1 | r:16 | A5:4 F5:2 E5:2 D5:2 >F#5:2 E5:4 | r:16 |
        D6:4 Bb5:2 A5:2 G5:2 >B5:2 A5:4 | r:16 | r:12 A5:1 Bb5:1 B5:1 C#6:1""", kind="xylo")
    s.play("theme", t.brass, MINOR, bar=8, octave=-1, players=((-.3, -6), (.25, 6)), kind="trombone", short=.92)
    s.play("theme", t.brass, MINOR, bar=8, octave=-1, players=((0, 0),), kind="horn", short=.95)
    s.play("bones", t.mallet, MINOR, bar=8, octave=0, kind="xylo", gain=.9)
    s.play("shouts", t.brass, SHOUTS, bar=8, players=SECTION, short=.9)
    s.play("shouts", t.brass, RISING, bar=16, players=SECTION, short=.8)
    s.play("theme", t.brass, RISING_LOW, bar=16, players=SECTION, kind="trombone")
    beep = "r:4 D6:2 r:6 D6:2 r:2"
    s.play("beeper", t.beeper, f"r:16 | r:16 | {beep} | r:16 | r:16 | r:16 | {beep} | r:16")
    s.play("beeper", t.beeper, "r:8 >D6:3 r:5 | >D6:3 r:5 >D6:3 r:5", bar=22)
    s.hit("hat", pool(lambda v, r: d.hat(v, r, .16, .3), "boss-hat"), "X.x.X.x.X.x.X.x.", times=22)
    s.hit("crash", pool(d.crash, "boss-crash", 3, 2), "X............... ................", times=11)
    s.hit("crash", pool(d.crash, "boss-crash", 3, 2), "X...............", bar=22)
    r = s.buses["air"].r
    for bar in (6, 14, 22):
        s.sound("air", t.riser(3.0, r), bar, 2.0)
    r = s.buses["post"].r
    for bar, step, sound, place in ((7, 8, d.stamp(1, r, f=100), 0), (15, 14, d.bell(.9, r), .35), (22, 0, d.stamp(1, r, f=90), 0)):
        s.sound("post", sound, bar, step, place)
    return s, s.master((-14.8,), bands=[("low", 85, 1.5), ("peak", 1000, -1.2, .6), ("peak", 3000, -1.0, .8)], glue=2)
