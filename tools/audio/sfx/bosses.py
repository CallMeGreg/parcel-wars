"""Heavy machinery, and the super move."""
import numpy as np

from synth import drums as d
from synth import tones as t
from synth.dsp import SR, TAU, bp, curve, fade, hz, lp, mix, modes, norm, partials, phase, secs, sweep

from .fight import blast
from .toolbox import bubble, debris, effect, glue, puff, throat, thump, whoosh


def motor(length, points, r, bright=1500, rough=.35):
    """An engine: points of (seconds, Hz) of its firing rate."""
    n = secs(length)
    f = curve(n, *points, log=True) * (1 + .02 * lp(r.standard_normal(n), 20) / .03)
    x = partials(f, n, lambda k, fr, tt: k ** -.45 / (1 + (fr / bright) ** 2) * (1 + .5 * (k % 2)), 40, r, alive=.2)
    return norm(x * (1 - rough * (.5 + .5 * np.sin(phase(f / 2)))) + .12 * x.std() * bp(r.standard_normal(n), 300, 2600, 1))


@effect("boss_step", 2, role="big", level=-12.5, most=2, pitch=.05)
def boss_step(r, i):
    f = (58, 64)[i]
    x = mix((.030, thump(f, .30, 1.3, .018, .22, .7)), (.030, .55 * d.clank(1, r, (232, 262)[i], .20)),
        (.030, .6 * puff(.12, 200, 1800, r, .08)), (0, .22 * motor(.07, ((0, 150), (.07, 260)), r, 2000)),
            (.060, .35 * d.carton(.9, r, 120)), (.10, .16 * puff(.16, 900, 4500, r, .12, .01)))
    return fade(glue(x, .10, .35, drive=1.2), .002, .06)


@effect("boss_roar", 2, role="big", level=-9.5, most=1, pitch=.04)
def boss_roar(r, i):
    """Part fog horn, part stomach."""
    n = secs(1.0)
    f = curve(n, *(((0, 62), (.12, 98), (.55, 104), (1.0, 58)), ((0, 70), (.10, 88), (.35, 118), (.6, 110), (1.0, 52)))[i], log=True)
    level = curve(n, (0, 0), (.05, .8), (.3, 1), (.7, .8), (1.0, 0))
    low = throat(f, level, r, [(320, 0, 220), (760, -2, 380), (1650, -8, 700)], bright=2300, slope=.15, count=48, rough=.55, rate=31, breath=.12)
    top = throat(f * 2.99, level, r, [(620, 0, 300), (1350, -3, 500), (2500, -10, 900)], bright=2800, slope=.3, count=24, rough=.45, rate=46,
        breath=.05)
    open_ = curve(n, (0, 420), (.25, 2600), (.6, 1900), (1.0, 350), log=True)
    x = sweep(low + .55 * top, open_, 1.1, "lp")
    return fade(glue(mix((0, x), (0, .35 * d.clank(.8, r, 190, .4))), .16, .6, "field", drive=1.6), .003, .10)


@effect("boss_hurt", 3, role="medium", level=-14.5, most=2, pitch=.06)
def boss_hurt(r, i):
    """A dent, and it did not like that."""
    f = (340, 395, 300)[i]
    n = secs(.20)
    whine = np.sin(phase(curve(n, (0, f * 3.1), (.2, f * 1.7), log=True) * (1 + .05 * np.sin(TAU * 42 * np.arange(n) / SR)))) * curve(n, (0, 0),
        (.03, 1), (.2, 0))
    return fade(glue(mix((0, d.clank(1, r, f, .20)), (0, .7 * thump(120, .12, 1.2, .012, .09, .5)), (.035, .16 * whine)), .10, .3), .0005, .05)


@effect("boss_phase", 1, role="big", level=-9.5, most=1, pitch=0.0)
def boss_phase(r, i):
    """Something unfolds that should have stayed folded: a ratchet that speeds up, a motor that climbs, and it locks."""
    parts, at, gap = [], 0.0, .125
    while at < .74:
        parts.append((at, (.30 + .5 * at) * mix((0, d.key(.9, r)), (0, .6 * d.clank(.6, r, 330 + 260 * at, .10)))))
        at, gap = at + gap, gap * .87
    lock = mix((0, d.clank(1, r, 176, .5)), (.012, .8 * d.clank(.9, r, 262, .4)), (0, 1.1 * thump(56, .36, 1.8, .02, .28, .7)),
        (0, .5 * puff(.10, 500, 4200, r, .05)), (.05, .35 * puff(.40, 900, 4800, r, .34, .03)))
    return fade(glue(mix(*parts, (0, .40 * motor(.80, ((0, 55), (.80, 230)), r, 2300) * curve(secs(.80), (0, .2), (.7, 1), (.8, .5))),
        (.80, 1.15 * lock)), .12, .5, "field", drive=1.2), .002, .12)


@effect("boss_fall", 1, role="huge", level=-7.5, most=1, pitch=0.0)
def boss_fall(r, i):
    """The whole warehouse comes down. A hubcap has the last word."""
    n = secs(.45)
    groan = throat(curve(n, (0, 150), (.45, 62), log=True), curve(n, (0, 0), (.06, 1), (.4, .9), (.45, 0)), r, [(420, 0, 260), (980, -3, 420),
        (2100, -9, 700)], bright=2600, slope=.2, rough=.5, rate=38)

    def scrap(v):
        if r.uniform() < .5:
            return d.clank(v, r, r.uniform(170, 780), r.uniform(.15, .5))
        return d.carton(v, r, r.uniform(95, 200)) * 1.3 if r.uniform() < .7 else d.flap(v, r)

    m = secs(.80)
    u = np.arange(m) / SR
    spin = modes(m, [1130, 1690, 2480], [2, 1.6, 1], [1, .6, .3], r) * (.5 + .5 * np.sin(phase(6 * np.exp(u * 1.9)))) ** 2 * curve(m, (0, .25),
        (.45, 1), (.72, .8), (.8, 0))
    x = mix((0, .5 * groan), (.32, blast(.9, r, 48, .55, 4200, 4)), (.34, .55 * debris(1.45, r, 46, scrap, 1.5, (1, .12))),
        (.80, .75 * blast(.7, r, 60, .40, 3000, 4)), (1.12, .4 * blast(.4, r, 82, .22, 2200, 2)),
            (1.50, .17 * spin), (2.27, .35 * d.stamp(.9, r, 140)))
    return fade(glue(x, .14, .7, "field", drive=1.3), .003, .15)


@effect("forklift_charge", 1, role="big", level=-10.5, most=1, pitch=.03)
def forklift_charge(r, i):
    n = secs(.34)
    skid = sum(np.sin(phase(f * (1 + .03 * lp(r.standard_normal(n), 60) / .05))) for f in (980, 1210,
        1465)) * np.clip(1 + lp(r.standard_normal(n), 120) / .08, 0, 2) * curve(n, (0, 0), (.03, 1), (.22, .7), (.34, 0)) / 3
    engine = motor(1.12, ((0, 38), (.25, 46), (.36, 70), (1.12, 128)), r, 1900) * curve(secs(1.12), (0, .5), (.3, .75), (.42, 1), (1.0, .85),
        (1.12, 0))
    beeps = mix(*[(.10 * k, norm(t.beeper(hz("D6"), .055, .7, r))) for k in range(3)])
    return fade(glue(mix((0, .85 * engine), (.30, .32 * skid), (0, .22 * beeps), (.30, .5 * d.clank(.9, r, 215, .25))), .10, .4, drive=1.2),
        .003, .08)


@effect("truck_horn", 1, role="big", level=-9.5, most=1, pitch=.02)
def truck_horn(r, i):
    """Three trumpets on the roof of a lorry, in D minor out of politeness."""
    n = secs(.82)
    x = 0
    for k, (note, g) in enumerate((("D4", 1), ("F4", .85), ("A4", .8))):
        f = hz(note) * curve(n, (0, .955), (.045, 1.0), (.68, 1.0), (.82, .93)) * r.uniform(.997, 1.003)
        level = curve(n, (0, 0), (.03 + .008 * k, 1), (.68, .95), (.80, 0), (.82, 0))
        x = x + g * throat(f, level, r, [(680, 0, 500), (1350, -2, 700), (2600, -8, 1100)], bright=3600, slope=.22, rough=.10, rate=60,
            breath=.04)
    return fade(glue(x, .20, .6, "field", drive=1.1), .003, .10)


@effect("carrier_beam", 1, role="medium", level=-12.5, most=1, pitch=.02)
def carrier_beam(r, i):
    """It would like that parcel, please."""
    n = secs(.95)
    t_ = np.arange(n) / SR
    wob = np.sin(TAU * 8.5 * t_)
    x = sum(partials(f * (1 + .012 * wob) * curve(n, (0, .8), (.2, 1), (.95, 1.12), log=True), n, lambda k, fr,
        tt: k ** -.8 / (1 + (fr / 3800) ** 2), 26, r) for f in (hz("D3"), hz("D3") * 1.006, hz("A3")))
    x = sweep(norm(x), 700 + 900 * (.5 + .5 * wob) * curve(n, (0, .4), (.95, 1.4)), 3.0, "lp")
    return fade(glue(mix((0, x * curve(n, (0, 0), (.08, 1), (.8, .9), (.95, 0))), (0, .10 * whoosh(.95, r, ((0, 700), (.95, 3400)), 2))), .12,
        .45), .004, .08)


@effect("thief", 1, role="medium", level=-12.5, most=1, pitch=.03)
def thief(r, i):
    """In through the window, out with your best parcel, giggling."""
    n = secs(.16)
    zip_ = partials(curve(n, (0, 260), (.16, 720), log=True), n, lambda k, f, tt: k ** -.6 / (1 + (f / 3000) ** 2), 14, r) * curve(n, (0, 0),
        (.03, .6), (.15, 1), (.16, .3))
    giggle = mix(*[(.062 * k, bubble(.055, f * .8, f, .006, .045, .002, .3)) for k, f in enumerate((1180, 1320, 1180, 1480))])
    return fade(glue(mix((0, .55 * norm(zip_)), (.145, 1.1 * d.flap(1, r)), (.15, .7 * d.carton(.8, r, 165)), (.23, .42 * giggle)), .08), .003,
        .03)


@effect("slam", 1, role="big", level=-9, most=2, pitch=.04)
def slam(r, i):
    x = mix((0, blast(.42, r, 50, .30, 3200, 5)), (0, .75 * d.clank(1, r, 205, .32)), (.006, .5 * d.clank(.8, r, 318, .2)),
        (.07, .35 * debris(.35, r, 9, lambda v: d.clank(v, r, r.uniform(400, 1100), .12), 1.2, (.6, .1))))
    return fade(glue(x, .24, .6, "field", drive=1.3), .0006, .10)


# --- Total Chaos -------------------------------------------------------------------------------------------------------
# 'Ready' stands on C7 and wants to go home, 'start' is home: F major.

@effect("chaos_ready", 1, role="big", level=-11.5, most=1, pitch=0.0)
def chaos_ready(r, i):
    """The button is full. A drum roll in miniature, and a chord that leans forward."""
    ruff = mix(*[(.048 * k, d.snare(.35 + .13 * k, r, tight=.8)) for k in range(5)])
    steps = mix(*[(.062 * k, t.mallet(hz(m), .3, .6 + .08 * k, r, kind="glock")) for k, m in enumerate(("C6", "E6", "G6", "Bb6", "C7"))])
    horns = mix(*[(0, t.brass(hz(m), .36, .92, r, "z")) for m in ("E5", "G5")], (0, t.brass(hz("Bb4"), .36, .92, r, "z")),
        (0, .8 * t.brass(hz("C4"), .36, .9, r, "z", kind="trombone")))
    return fade(glue(mix((0, .55 * ruff), (0, 1.0 * steps[:secs(.75)] * curve(secs(.75), (0, 1), (.6, 1), (.75, 0))), (.25, .85 * horns),
        (.25, .55 * d.bell(1, r, hz("C7"), .5))), .12, .4), .001, .08)


@effect("chaos_start", 1, role="huge", level=-7.5, most=1, pitch=0.0)
def chaos_start(r, i):
    """All of it, now."""
    chord = mix(*[(.085, t.brass(hz(m), .72, 1, r, "v", kind=k)) for m, k in (("F5", "trumpet"), ("A5", "trumpet"), ("C6", "trumpet"),
        ("C5", "trumpet"), ("F4", "trombone"), ("A3", "trombone"), ("F3", "trombone"), ("F2", "tuba"))])
    rip = mix((0, .9 * t.brass(hz("A5"), .06, 1, r, "u")), (0, .9 * t.brass(hz("F4"), .06, 1, r, "u", kind="trombone")))
    boom = mix((0, 1.5 * d.bass_drum(1, r, 55, .5)), (0, .9 * d.crash(1, r, 1.5)), (0, .9 * d.snare(1, r, rim=1)), (0, .8 * d.stamp(1, r)),
        (0, .5 * puff(.22, 500, 6000, r, .16)))
    run = mix(*[(.052 * k, t.mallet(hz(m), .2, .9, r, kind="glock")) for k, m in enumerate(("F6", "A6", "C7", "F7", "C7", "A6", "C7", "F7",
        "A7"))])[:secs(1.1)]
    n = secs(.50)
    slide = np.sin(phase(curve(n, (0, 420), (.45, 1900), (.5, 1800), log=True))) * curve(n, (0, 0), (.03, 1), (.4, .8), (.5, 0))
    drums = mix(*[(.375 + .0625 * k, d.snare(.45 + .06 * k, r, tight=.6)) for k in range(6)], (.75, d.snare(1, r, rim=1)),
        (.75, d.bass_drum(1, r, 60, .4)), (.75, .6 * d.crash(.9, r, 1.0)))
    confetti = d.paper(1.1, r, 1, 900, 7000, 3.0, lambda m: curve(m, (0, 0), (.05, 1), (.5, .6), (1.1, 0)))
    x = mix((.055, boom), (0, 1.0 * rip), (0, 1.15 * chord), (.12, .75 * fade(run, 0, .1)), (.03, .20 * slide), (.055, .60 * drums),
        (.08, .7 * confetti))
    return fade(glue(x, .14, .7, "field", drive=1.3), .001, .20)[:secs(1.75)] * curve(secs(1.75), (0, 1), (1.35, 1), (1.75, 0))


@effect("chaos_end", 1, role="big", level=-12, most=1, pitch=0.0)
def chaos_end(r, i):
    """The band runs out of breath."""
    n = secs(.55)
    sag = curve(n, (0, 1), (.12, 1), (.55, .42), log=True)
    level = curve(n, (0, 0), (.02, 1), (.2, .8), (.55, 0))
    band = sum(throat(hz(m) * sag * r.uniform(.995, 1.005), level, r, [(900, 0, 700), (1900, -4, 900)], bright=2600, slope=.5) for m in ("F4",
        "A4", "C5"))
    leak = whoosh(.50, r, ((0, 2600), (.5, 600)), 1.5, ((0, 0), (.05, 1), (.5, 0)))
    return fade(glue(mix((0, .8 * d.crash(.7, r, .35)), (0, .30 * band), (.16, .35 * leak), (.56, .9 * d.carton(.9, r, 118)),
        (.56, .3 * d.snare(.4, r))), .10, .35), .001, .06)


@effect("chaos_slow", 1, role="big", level=-12, most=1, pitch=0.0)
def chaos_slow(r, i):
    """Somebody puts a thumb on the record."""
    n = secs(.80)
    t_ = np.arange(n) / SR
    speed = np.exp(-t_ * 3.4)
    run = np.cumsum(speed) / SR
    chord = sum(g * np.sin(TAU * hz(m) * k * run + k) / k for m, g in (("F4", 1), ("A4", .8), ("C5", .8), ("F3", .9)) for k in range(1, 9)
        if hz(m) * k < 6000)
    beat = np.interp(run, np.arange(secs(.5)) / SR, pad_to(mix(*[(.0625 * k, d.snare(.7 if k % 2 else .4, r, tight=.5)) for k in range(5)]),
        secs(.5)))
    x = sweep(norm(chord) * .8 + .7 * beat, curve(n, (0, 4200), (.8, 260), log=True), .9, "lp") * curve(n, (0, 0), (.004, 1), (.55, .8), (.8, 0))
    return fade(glue(mix((0, x), (.46, .75 * d.heart(.9, r, 60))), .12, .5), .002, .08)


def pad_to(x, n):
    return np.concatenate([x, np.zeros(max(0, n - len(x)))])[:n]
