"""Short pieces that play once: a wave survived, a run lost, the war won, and a boss turning the corner."""
from synth import drums as d
from synth import tones as t
from synth.dsp import space
from synth.score import Song, bars, bass_line, pool, snare_voice, tenor_line

from .theme import BASS, SECOND, SECTION, THEME, WIDE


def win_wave():
    """'Pick your lane!', and the bell rings."""
    s = Song("win_wave", 120, 1, loop=False, tail=.42)
    s.bus("horns", -19.0, send={"room": -11, "plate": -12}, loose=.004)
    s.bus("low", -22.0, send={"room": -12, "plate": -16}, loose=.004)
    s.bus("bass", -22.0)
    s.bus("snare", -23.0, send={"room": -9, "plate": -16}, loose=.001)
    s.bus("bd", -22.0, send={"room": -13}, loose=.001)
    s.bus("glock", -26.0, place=.3, send={"plate": -9})
    s.bus("crash", -28.0, send={"plate": -13})
    s.bus("bell", -22.0, place=.2, send={"plate": -10})
    s.play("horns", t.brass, ">F5:2 >C5:2 >A5:3.n r:1 A5:1 A5:1 >C6:5.v r:1", players=WIDE, short=.95)
    s.play("horns", t.brass, ">C5:2 A4:2 >F5:3 r:1 F5:1 F5:1 >A5:5.v r:1", players=((.2, 4),), short=.95, gain=.9)
    s.play("low", t.brass, ">F3:2 C3:2 >F3:3 r:1 C3+Bb3:1 C3+Bb3:1 >F3+C4:5 r:1", players=SECTION, kind="trombone", short=.95)
    s.play("bass", t.bass, ">F1:2.s C2:2 >F1:3.s r:1 C2:1 C2:1 >F1:5.s r:1", rubber=.6)
    sn = snare_voice("win-sn", tight=.4)
    s.hit("snare", sn, "f.x.X.gzXXf.....")
    s.hit("bd", bass_line("win-bd"), "X.x.X...x.X.....")
    s.play("glock", t.mallet, "F6:2 C6:2 A6:4 C7:1 A6:1 F6:1 A6:1 C7:1 F7:3", kind="glock")
    s.hit("crash", d.crash, "..........X.....")
    s.sound("bell", d.bell(1, s.buses["bell"].r), 0, 13)
    return s, s.master((-15.5,))


def lose():
    """'They get the other one', on a trombone with a plunger. Then the stamp comes down: returned to sender."""
    s = Song("lose", 116, 2, loop=False, tail=.35)
    s.bus("bone", -18.5, place=-.05, send={"room": -10, "plate": -13}, loose=.004)
    s.bus("tuba", -22.5, place=.1, send={"room": -11}, loose=.005)
    s.bus("reeds", -28.0, place=.3, send={"room": -11})
    s.bus("snare", -27.0, send={"room": -9, "plate": -16})
    s.bus("post", -19.5, send={"room": -9, "plate": -16}, loose=0)
    s.play("bone", t.brass, ">C4:3.w Ab3:2.w G3:2.w F3:2.w r:1 >Ab3:2.w >G3:4.w | >E3:9.wfv r:7", kind="trombone")
    s.play("tuba", t.brass, "F2:2 r:2 C2:2 r:2 F2:2 r:2 Db2:2 r:2 | >C2:7.z r:9", kind="tuba")
    s.play("reeds", t.reeds, "r:2 C4+F4+Ab4:1 r:3 C4+F4+Ab4:1 r:3 C4+F4+Ab4:1 r:3 Db4+F4+Ab4:1 r:1 | Bb3+E4+G4:7 r:9")
    s.hit("snare", pool(d.brush, "lose-br"), "....x.......x... o...............")
    r = s.buses["post"].r
    s.sound("post", d.stamp(1, r, f=108), 1, 9.6)
    s.sound("post", d.paper(.5, r, .8), 1, 10.8, place=.3)
    s.sound("post", d.bell(.6, r, f=1568, warm=.6, t60=1.0), 1, 12.4, place=.3)
    return s, s.master((-16.5,))


def victory():
    """The whole band, the whole theme, one last stamp and the bell."""
    s = Song("victory", 120, 8, swing=.54, loop=False, tail=1.3, rooms={"square": space("square", 2.0, .45, .02, 1.6, .35)})
    s.bus("horns", -20.0, send={"room": -12, "square": -11}, loose=.005, squeeze=1.8)
    s.bus("bones", -23.5, send={"room": -12, "square": -13}, loose=.006)
    s.bus("tuba", -24.0, send={"room": -12}, loose=.005)
    s.bus("bass", -22.5, squeeze=3)
    s.bus("snare", -24.0, place=.05, send={"room": -9, "square": -15}, loose=.002)
    s.bus("bd", -22.5, send={"room": -13}, loose=.002)
    s.bus("tenors", -26.5, place=-.1, send={"room": -11, "square": -16}, loose=.002)
    s.bus("claps", -29.0, send={"room": -8})
    s.bus("crash", -27.0, send={"square": -13})
    s.bus("xylo", -26.0, place=.15, send={"room": -12, "square": -15}, loose=.004)
    s.bus("glock", -29.0, place=.35, send={"square": -9}, loose=.004)
    s.bus("post", -22.0, send={"room": -9, "square": -13}, loose=.001)
    tune = bars(THEME, 0, 4) + " | " + bars(THEME, 6, 7) + " | C6:4 Ab5:2 A5:2 >G5:4 >E5:4 | >F5:3 >C5:3 >A5:2.n >C6:2 >A5:2 >F6:4 | F6:6.v r:10"
    under = bars(SECOND, 0, 4) + " | " + bars(SECOND, 6, 7) + " | A5:4 F5:2 F5:2 >E5:4 >C5:4 | >C5:3 >A4:3 >F5:2 >A5:2 >F5:2 >C6:4 | C6:6.v r:10"
    s.play("horns", t.brass, tune, players=WIDE, short=.94)
    s.play("horns", t.brass, under, players=((-.2, 5), (.35, -4)), short=.94, gain=.88)
    s.play("bones", t.brass, """F3+C4:3 C3:3 >F3+A3:6 F3:2 A3:2 | >D3+A3:4 F3:2 E3:2 >G3+B3:4 G3:4 | >C3+Bb3:3 G3:3 >C3+E3:6 E3:2 G3:2 |
        >C3+Bb3:4 E3:2 G3:2 C3:4 >F3+A3:4 |
        >Bb3+D4:3 F3:3 >Bb3+D4:2 >B3+D4:6 G3:2 | >C3+A3:4 F3+C4:4 >C3+Bb3:4 C3+G3:4 | >F3+C4:3 >F3+A3:3 >F3+C4:2 >F3+C4:2 F3+C4:2 >F3+A3:4 |
        F3+A3:6 r:10""", players=SECTION, kind="trombone", short=.95)
    s.play("tuba", t.brass, """>F2:2 r:4 C2:2 >F2:2 r:4 C2:2 | >D2:2 r:2 A1:2 r:2 >G1:2 r:2 B1:2 D2:2 | >C2:2 r:4 G1:2 >C2:2 r:4 C2:2 |
        >C2:2 r:2 G1:2 r:2 >C2:2 r:2 >F1:3 r:1 |
        >Bb1:3 r:3 >Bb1:2 >B1:3 r:3 B1:2 | >C2:3 r:1 C2:3 r:1 >C2:3 r:1 C2:3 r:1 | >F2:3 >C2:3 >F2:2 >F2:2 C2:2 >F1:4 |
        F1:6 r:10""", kind="tuba")
    s.play("bass", t.bass, bars(BASS, 0, 4) + " | " + bars(BASS, 6,
        7) + " | >C2:3 C2:1.g F1:2 C2:2 >C2:2 r:2 E2:2 G2:2 | >F1:3.s >C2:3.s >F1:2.s >F1:2.s C2:2 >F1:4.s | F1:6 r:10", rubber=.7)
    corps, low, ten = snare_voice("vic-sn", tight=.5), bass_line("vic-bd"), tenor_line("vic-ten")
    s.hit("snare", corps, "XggxggXgggxgXgxg g.ggXgggg.ggXgxx XggxggXgggxgXgxg g.ggXggg........ "
                          "X.gXg.X.X.gXg.XX X...X...z.z.z.z. f..f..X.X.x.R... R...............")
    s.roll("snare", corps, 3, 8, 8, .2, .95)
    s.hit("bd", low, "X.....x.X.....x. X...x...X...x... X.....x.X.....x. X...x...X...X.X. "
                     "X.....X.X.....X. X...X...X...X... X..X..X.X.x.X... X...............")
    s.hit("tenors", ten, "................ ............2.33 ................ ........1122334E "
                         "................ 1.1.2.2.3.3.4455 5..4..3.2.1.A... ................")
    s.hit("claps", pool(d.clap, "vic-clap", people=8), "....x.......x...", times=6)
    s.hit("crash", pool(d.crash, "vic-crash", 3, 2), "X............... ................ ................ ................ "
                                                     "X.......X....... ................ X...........X... ................")
    s.play("xylo", t.mallet, tune, kind="xylo", octave=0)
    run = "F6:1 A6:1 C7:1 A6:1"
    s.play("glock", t.mallet, f"""{run} {run} {run} {run} | D6:1 F6:1 A6:1 C7:1 D7:1 C7:1 A6:1 F6:1 B6:1 G6:1 F6:1 D6:1 F6:1 G6:1 B6:1 D7:1 |
        E6:1 G6:1 Bb6:1 D7:1 E6:1 G6:1 Bb6:1 D7:1 E6:1 G6:1 Bb6:1 D7:1 C7:1 Bb6:1 G6:1 E6:1 |
        E6:1 G6:1 Bb6:1 C7:1 D7:1 C7:1 Bb6:1 G6:1 E6:1 G6:1 Bb6:1 C7:1 A6:1 C7:1 F7:2 |
        D7:1 Bb6:1 F6:1 D6:1 F6:1 Bb6:1 D7:1 F7:1 D7:1 B6:1 Ab6:1 F6:1 Ab6:1 B6:1 D7:1 F7:1 |
        C7:2 A6:2 F6:2 A6:2 G6:2 E6:2 G6:2 Bb6:2 | A6:3 C7:3 F7:2 {run} C7:1 F7:3 | r:16""", kind="glock", gain=.85)
    r = s.buses["post"].r
    for bar, step, sound, place in ((7, 8, d.stamp(.9, r), -.1), (7, 10, d.stamp(1, r), .1), (7, 12, d.bell(1, r, t60=2.0), .25)):
        s.sound("post", sound, bar, step, place)
    return s, s.master((-15.5,))


def boss_intro():
    """Three steps, and something large breathes out."""
    s = Song("boss_intro", 120, 1, loop=False, tail=.6, rooms={"hangar": space("hangar", 1.6, .6, .02, 2.0, .4, build=.02)})
    s.bus("brass", -18.0, send={"room": -11, "hangar": -9}, loose=.005)
    s.bus("bd", -19.0, send={"room": -11, "hangar": -9}, loose=.001)
    s.bus("iron", -24.0, place=-.2, send={"hangar": -8}, loose=.002)
    s.bus("snare", -25.0, send={"room": -9, "hangar": -12}, loose=.001)
    s.bus("air", -29.0, send={"hangar": -9})
    s.play("brass", t.brass, ">D3:3 >A2:3 >F3:8.q r:2", kind="trombone", players=WIDE, short=.95)
    s.play("brass", t.brass, ">D2:3 >A1:3 >F2:8.q r:2", kind="tuba", short=.95)
    s.play("brass", t.brass, ">D4+F4:3 >A3+D4:3 >B3+F4+G#4:8.z r:2", kind="horn", players=SECTION, short=.95)
    s.play("brass", t.brass, "r:6 >D5+G#5:7.zf r:3", players=SECTION, gain=.8)
    s.hit("bd", bass_line("intro-bd", tunes=(42, 50, 60, 73, 90)), "X..X..X.........")
    s.hit("iron", lambda v, r: d.clank(v, r, f=205, t60=.9), "x..x..X.........")
    corps = snare_voice("intro-sn", tight=.4)
    s.hit("snare", corps, "R..R..R.........")
    s.roll("snare", corps, 0, 7, 8, .12, .9)
    s.sound("air", t.riser(.85, s.buses["air"].r, 200, 3000), 0, 7)
    return s, s.master((-14.5,))
