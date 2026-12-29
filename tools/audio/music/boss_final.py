"""Return to Sender: everything you refused comes back as one walking heap. The theme huge and slow, then the middle part in tears, then
the theme answered by itself four bars later, returned. Under it runs a machine that never stops. D minor, 150 BPM."""
from synth import drums as d
from synth import tones as t
from synth.dsp import space
from synth.score import Song, bars, bass_line, pool, snare_voice, tenor_line

from .theme import MINOR, SECTION, WIDE, chug

OMEN = """>D5:6 A4:6 >F5:4 | F5:12 r:4 | >D5:6 G#4:6 >F5:4 | F5:12 r:4"""
HUGE = """>D5:6 A4:6 >F5:4 | F5:12 r:4 | >A5:8 F5:4 E5:4 | D5:4 >F#5:4 E5:8 | >E5:6 Bb4:6 >G5:4 | G5:12 r:4 | >Bb5:8 G5:4 F5:4 |
    E5:4 C#5:4 >D5:8"""
TEARS = """D5:6 F5:6 >A5:4 | G5:6 E5:2 C#5:8 | D5:6 F5:6 >A5:4 | C6:6 A5:2 F#5:8 | Bb5:6 A5:2 G5:8 | >Db6:6 C6:2 Bb5:8 | A5:4 D6:4 F5:4 A5:4 |
    E5:4 A5:4 >C#6:8"""
LEAD = """D5:3 A4:3 >F5:8.n r:2 | A5:4 F5:2 E5:2 G5:2 A5:2 >C#6:4 | Bb5:3 G5:3 >D6:6 Bb5:4 | A5:4 F#5:2 F5:2 E5:2 C#5:2 >D5:4"""

# One word per bar; 'A/B' changes in the middle, 'A!B' on the last beat.
FORM = "Dm Dm G#o G#o Dm Dm F D7 Gm Gm A9 A7/Dm Bb A7 Dm D7 Gm Eo Dm A7 Dm F/A Gm A9!Dm Dm F/A Gm A9!Dm".split()
CHOIR = {"Dm": "A3+D4+F4+A4", "G#o": "G#3+B3+D4+F4", "F": "A3+C4+F4+A4", "A": "A3+C#4+E4+A4", "A7": "G3+C#4+E4+A4", "A9": "G3+Bb3+C#4+G4",
    "Gm": "G3+Bb3+D4+G4", "Bb": "F3+Bb3+D4+F4",
         "D7": "F#3+C4+D4+A4", "Eo": "G3+Bb3+Db4+E4"}
ROOT = {"Dm": "D2", "G#o": "D2", "F": "F1", "A": "A1", "A7": "A1", "A9": "A1", "Gm": "G1", "Bb": "Bb1", "D7": "F#1", "Eo": "Bb1"}
POWER = {"Dm": "D2", "G#o": "G#2o", "F": "F2", "A": "A2", "A7": "A2", "A9": "A2", "Gm": "G2", "Bb": "Bb2", "D7": "F#2-", "Eo": "Bb2o"}
RUN = {"Dm": "D5 F5 A5 D6", "F": "C5 F5 A5 C6", "D7": "C5 F#5 A5 D6", "A": "C#5 E5 A5 C#6", "A7": "C#5 E5 G5 A5", "A9": "C#5 E5 G5 Bb5",
    "Gm": "D5 G5 Bb5 D6"}


def plan(bar):
    for mark, first in (("/", 8), ("!", 12)):
        if mark in bar:
            a, b = bar.split(mark)
            return [(a, first), (b, 16 - first)]
    return [(bar, 16)]


def chord(bar, step):
    return plan(bar)[0][0] if step < plan(bar)[0][1] else plan(bar)[1][0]


def hold(form):
    return " | ".join(" ".join(f"{CHOIR[c]}:{n - 1} r:1" for c, n in plan(b)) for b in form)


def ground(form, hits):
    """Roots in a rhythm given as (step, length) pairs; what falls on a quarter is accented."""
    out = []
    for b in form:
        at, bar = 0, []
        for step, length in hits:
            bar += [f"r:{step - at}"] * (step > at) + [f"{'>' if step % 4 == 0 else ''}{ROOT[chord(b, step)]}:{length}"]
            at = step + length
        out.append(" ".join(bar + [f"r:{16 - at}"] * (at < 16)))
    return " | ".join(out)


def guitars(form, grid):
    return chug(" ".join("/".join(POWER[chord(b, step)] for step in (0, 4, 8, 12)) for b in form), grid)


def run(form, order=(0, 1, 2, 1, 3, 1, 2, 1)):
    return " | ".join(" ".join(f"{'>' if i % 8 == 0 else ''}{RUN[chord(b, i)].split()[order[i % 8]]}:1" for i in range(16)) for b in form)


def build():
    s = Song("boss_final", 150, 28, rooms={"vault": space("vault", 3.0, .6, .03, 2.0, .3, build=.04)})
    s.bus("bass", -21.5, squeeze=3, drive=.6, loose=.002)
    s.amp("left", -24.0, place=-.6, drive=6.0, send={"room": -14, "vault": -20}, loose=.003)
    s.amp("right", -24.0, place=.6, drive=6.0, send={"room": -14, "vault": -20}, loose=.003)
    s.bus("tuba", -23.5, send={"room": -12, "vault": -16}, loose=.005, squeeze=2)
    s.bus("choir", -23.5, send={"vault": -8}, width=1.35)
    s.bus("organ", -26.0, send={"vault": -9}, width=1.2)
    s.bus("theme", -20.5, send={"room": -13, "vault": -11}, loose=.007, squeeze=2)
    s.bus("strings", -25.5, send={"vault": -9}, width=1.3, loose=.005)
    s.bus("tears", -21.5, send={"vault": -9}, loose=.006)
    s.bus("back", -21.8, place=-.1, send={"room": -12, "vault": -12}, loose=.006, squeeze=2)
    s.bus("bd", -20.0, send={"room": -12, "vault": -14}, loose=.002)
    s.bus("snare", -22.5, place=.05, send={"room": -9, "vault": -13}, loose=.002)
    s.bus("hat", -31.0, place=.35, send={"room": -14}, loose=.003)
    s.bus("tenors", -25.0, place=.1, send={"room": -11, "vault": -13}, loose=.002)
    s.bus("iron", -29.0, place=-.3, send={"vault": -10}, loose=.003)
    s.bus("crash", -26.5, send={"vault": -13})
    s.bus("bells", -27.5, place=.25, send={"vault": -8})
    s.bus("post", -27.0, send={"room": -9, "vault": -9}, loose=.002)

    s.play("bass", t.bass, ground(FORM[:4], ((0, 4), (12, 2), (14, 2))), rubber=.4, tone=1.1)
    s.play("bass", t.bass, ground(FORM[4:12], ((0, 2), (2, 1), (3, 1), (4, 2), (6, 2), (8, 2), (10, 1), (11, 1), (12, 2), (14, 2))), bar=4,
        rubber=.4, tone=1.1, short=.85)
    s.play("bass", t.bass, ground(FORM[12:20], ((0, 6), (8, 2), (12, 4))), bar=12, rubber=.4, tone=1.0)
    s.play("bass", t.bass, ground(FORM[20:28], ((0, 3), (3, 3), (6, 2), (8, 2), (10, 2), (12, 2), (14, 2))), bar=20, rubber=.4, tone=1.15,
        short=.9)
    s.play("tuba", t.brass, " | ".join((ground(FORM[:4], ((0, 12),)), ground(FORM[4:12], ((0, 6), (8, 6))), ground(FORM[12:20], ((0, 14),)),
        ground(FORM[20:28], ((0, 3), (3, 3), (6, 2), (8, 2), (10, 2), (12, 2), (14, 2))))), kind="tuba", gain=.95)
    for side in ("left", "right"):
        s.play(side, t.string, guitars(FORM[:4], "X...........x.xx X...........xxxx"), kind="twang", strum=.004)
        s.play(side, t.string, guitars(FORM[4:12], "XxxxXxxxXxxxXxxx"), bar=4, kind="twang", strum=.003)
        s.play(side, t.string, guitars(FORM[12:20], "x.x.x.x.x.x.x.xx"), bar=12, kind="twang", strum=.003, gain=.8)
        s.play(side, t.string, guitars(FORM[20:28], "X..X..x.X.x.X.x."), bar=20, kind="twang", strum=.003)
    s.play("choir", t.ensemble, hold(FORM[:4]), vowel="o", width=26, attack=.35, release=.6, gain=.7)
    s.play("choir", t.ensemble, hold(FORM[4:12]), bar=4, vowel="a", width=24, attack=.10, release=.5)
    s.play("choir", t.ensemble, hold(FORM[12:20]), bar=12, vowel="o", width=24, attack=.25, release=.5, gain=.7)
    s.play("choir", t.ensemble, hold(FORM[20:28]), bar=20, vowel="a", width=24, attack=.08, release=.4)
    s.play("choir", t.ensemble, HUGE, bar=4, vowel="a", width=22, attack=.09, release=.4, gain=.9, players=((-.4, -4), (.4, 4)))
    s.play("organ", t.organ, hold(FORM), gain=.7)
    s.play("theme", t.brass, OMEN, kind="horn", octave=-1, players=SECTION, gain=.75)
    s.play("theme", t.brass, HUGE, bar=4, players=WIDE, short=.97)
    s.play("theme", t.brass, HUGE, bar=4, players=((-.3, -5), (.3, 5)), kind="trombone", octave=-1, short=.97)
    s.play("strings", t.ensemble, run(FORM[4:12]), bar=4, vowel="saw", width=14, attack=.015, release=.09, gain=.8)
    s.play("strings", t.ensemble, run(FORM[20:28]), bar=20, vowel="saw", width=14, attack=.015, release=.09, gain=.85)
    s.play("tears", t.ensemble, TEARS, bar=12, vowel="saw", width=14, attack=.07, release=.25, players=((-.3, -3), (.3, 3)))
    s.play("tears", t.ensemble, TEARS, bar=12, octave=-1, vowel="saw", width=14, attack=.07, release=.25, gain=.8)
    s.play("tears", t.brass, TEARS, bar=12, kind="horn", octave=-1, players=SECTION, gain=.8, short=.97)
    s.play("back", t.brass, bars(MINOR, 0, 4), bar=20, times=2, kind="trombone", octave=-1, players=SECTION, short=.93)
    s.play("back", t.brass, bars(MINOR, 0, 4), bar=20, times=2, kind="tuba", octave=-2, short=.93, gain=.8)
    s.play("theme", t.brass, LEAD, bar=24, players=WIDE, short=.93)
    s.play("choir", t.ensemble, LEAD.replace(".n", ""), bar=24, vowel="a", width=22, attack=.05, release=.3, players=((-.4, -4), (.4, 4)),
        gain=.85)

    low, ten = bass_line("final-bd", tunes=(42, 50, 60, 73, 90)), tenor_line("final-ten", tunes=(88, 110, 138, 172, 216))
    corps = snare_voice("final-corps", tight=.55, tune=185)
    s.hit("bd", low, "X...x...x...x... X...x...x...x.x. X...x...x...x... X...x...x.x.xxxx")
    s.hit("bd", low, "XxxxXxxxXxxxXxxx XxxxXxxxXxxxXxxx XxxxXxxxXxxxXxxx XxxxXxxxXxxxXxxx", bar=4, times=2)
    s.hit("bd", low, "X...x...X...x... X...x...X...x.o. X...x...X...x... X...x...X...x.o. "
                     "X...x...X...x... X...x...X...x.o. X.x.X.x.X.x.X.x. X.x.X.x.XxxxXxxx", bar=12)
    s.hit("bd", low, "X.xX.xX.X.xX.xX. X.xX.xX.X.xXxxXx X.xX.xX.X.xX.xX. X.xX.xX.XxxxXxxx", bar=20, times=2)
    s.hit("hat", pool(lambda v, r: d.hat(v, r, .16, .3), "final-hat"), "X.x.X.x.X.x.X.x.", bar=4, times=8)
    s.hit("hat", pool(d.hat, "final-hat2"), "x.g.x.g.x.g.x.g.", bar=12, times=8, gain=.7)
    s.hit("hat", pool(lambda v, r: d.hat(v, r, .16, .3), "final-hat"), "X.x.X.x.X.x.X.x.", bar=20, times=8)
    s.hit("snare", corps, "....R.......R... ....R.......R.gg ....R.......R... ....R.......Rxxx", bar=4, times=2)
    s.hit("snare", corps, "ggggggggggggggzg ggggggggggggzgzg", bar=4, times=4, gain=.8)
    s.hit("snare", corps, "g..g..g.g..g..g. g..g..g.g..g.gg.", bar=12, times=3)
    s.roll("snare", corps, 18, 0, 32, .06, .9)
    s.hit("snare", corps, "XggXggXgXggXggXg XggXggXgXggXgXgX XggXggXgXggXggXg XggXggXgXxXxXxXx", bar=20, times=2)
    for bar in (3, 11):
        s.roll("snare", corps, bar, 8, 8, .1, .85)
    s.hit("tenors", ten, "................ ............1.2. ................ ........1.2.3.45 "
                         "1.1.1.1.2.2.1.1. 1.1.1.1.2.2.3.3. 1.1.1.1.2.2.1.1. 1.1.2.2.3344A5E.", times=3)
    s.hit("iron", pool(d.clank, "final-clank", f=210, t60=.7), "X............... ........x....... X............... ........x...x...", times=1)
    s.hit("iron", pool(d.clank, "final-clank2", f=262, t60=.4), "....x.......x... ....x.......x..x", bar=20, times=4)
    s.hit("crash", pool(d.crash, "final-crash", 3, 2, t60=2.2), "X............... ................", bar=4,
        times=12)
    s.play("bells", t.mallet, "D5:16 | r:16 | D5:16 | r:16 | D5:16 | r:16 | A4:16 | F#4:16 | G4:16 | r:16 | G4:16 | r:8 D5:8", kind="tubular")
    s.play("bells", t.mallet, "D5:16 | A4:16 | G4:16 | G4:12 D5:4 | D5:16 | A4:16 | G4:16 | G4:12 D5:4", bar=20, kind="tubular")
    s.play("bells", t.mallet, TEARS, bar=12, kind="box", octave=1, gain=.7)
    r = s.buses["post"].r
    for bar in (0, 2):
        s.sound("post", d.stamp(1, r, f=88), bar, 0, gain=1.3)
        s.sound("post", d.paper(1.3, r, 1, 600, 5200, 2.0), bar, 8, place=.3)
    for bar in range(4, 12, 2):
        s.sound("post", d.stamp(1, r, f=100), bar, 0)
    s.sound("post", d.tape(.7, r, 300, 900), 3, 9.5, place=-.4)
    s.sound("post", d.bell(.8, r, f=1174.7), 19, 14, place=.3)
    return s, s.master((-14.5,), bands=[("low", 80, 1.0), ("peak", 1000, -1.2, .6), ("peak", 3000, -1.0, .8)], glue=2)
