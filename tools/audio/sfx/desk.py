"""The interface: everything you can do at a counter."""
import numpy as np

from synth import drums as d
from synth import tones as t
from synth.dsp import SR, bp, curve, fade, hz, lp, mix, modes, phase, saturate, secs

from .fight import coin_ring
from .toolbox import bubble, effect, glass, glue, puff, thump, whoosh


@effect("tap", 2, role="small", level=-23.5, most=3, pitch=.05)
def tap(r, i):
    """A fingertip on cardboard."""
    f = (520, 585)[i]
    return lp(fade(mix((0, .8 * modes(secs(.045), [f, f * 1.62, f * 2.7], [.030, .022, .012], [1, .6, .25], r)),
        (0, .4 * puff(.02, 500, 2600, r, .012, .0006)), (0, .35 * thump(190, .04, .6, .007, .03))), .0006, .010), 5000, 1)


@effect("back", 1, role="small", level=-22, most=2, pitch=.03)
def back(r, i):
    """The same finger, on its way out."""

    def knock(f, v):
        card = modes(secs(.045), [f, f * 1.62, f * 2.7], [.030, .022, .012], [1, .6, .25], r)
        return v * mix((0, card), (0, .4 * puff(.018, 500, 2400, r, .010, .0006)))

    return fade(mix((0, knock(610, .7)), (.052, knock(430, 1))), .0006, .012)


@effect("stamp", 2, role="big", level=-14, most=2, pitch=.03)
def stamp(r, i):
    """Ka-THUNK. The spring gives, rubber meets paper meets desk, and the rubber lets go again."""
    f = (122, 131)[i]
    latch = mix((0, .30 * d.tick(.8, r, .72)), (0, .10 * puff(.02, 700, 3000, r, .012)))
    slap = puff(.045, 700, 3600, r, .026, .0004)
    tock = modes(secs(.10), np.array([395, 640, 1010, 1580]) * f / 122, [.055, .042, .028, .015], [1, .8, .5, .22], r)
    return fade(glue(mix((0, latch), (.013, 1.15 * d.stamp(1, r, f)), (.013, .20 * slap), (.013, .34 * tock)), .07, .22), .0006, .04)


@effect("tape", 2, role="medium", level=-17, most=2, pitch=.05)
def tape(r, i):
    return fade(d.tape((.23, .29)[i], r, (430, 380)[i], (1250, 1080)[i], 1), .002, .015)


@effect("paper", 2, role="small", level=-21.5, most=2, pitch=.06)
def paper(r, i):
    """A sheet slides over the counter."""
    x = d.paper((.20, .24)[i], r, 1, 900, 5600, 1.2, lambda n: curve(n, (0, 0), (.03, .6), (.12, 1), (.17, .5), (n / SR, 0)))
    return fade(mix((0, saturate(x / x.std() * .30, 1.2)), ((.15, .19)[i], .35 * d.flap(.5, r))), .004, .02)


@effect("cash", 2, role="medium", level=-15.5, most=2, pitch=.03)
def cash(r, i):
    """Coins, counted out by somebody who does it all day."""
    at = ((0, .058, .110, .155), (0, .050, .112, .150))[i]
    coins = mix(*[(a, v * coin_ring(f, 1, r, .15)) for a, v, f in zip(at, (.7, .8, .75, 1), np.array([2230, 2510, 2350, 2790]) * (1, 1.05)[i])])
    taps = mix(*[(a, .5 * thump(330, .035, .5, .006, .025, .4)) for a in at])
    return lp(fade(mix((0, coins), (0, taps), (.155, .4 * d.carton(.5, r, 190))), .0008, .03), 7000, 1)


@effect("no", 1, role="medium", level=-16.5, most=1, pitch=.02)
def no(r, i):
    """'Uh-uh.'"""

    def uh(m, v):
        bar = t.mallet(hz(m), .1, .7, r, "d", kind="marimba")[:secs(.12)]
        return v * mix((0, 2.4 * bar), (0, .12 * d.woodblock(.8, r, 520)), (0, .25 * thump(150, .06, .5, .01, .05, .5)))

    return fade(mix((0, uh("F4", .9)), (.095, uh("E4", 1))), .001, .02)


@effect("buy", 1, role="big", level=-12.5, most=1, pitch=.02)
def buy(r, i):
    """Paid, stamped, yours."""
    ding = mix((0, glass(hz("C6"), r, .26, .8)), (.075, glass(hz("F6"), r, .34, 1)))
    return fade(glue(mix((0, .45 * coin_ring(2400, 1, r, .12)), (.05, .35 * coin_ring(2700, 1, r, .12)), (.095, 1.15 * d.stamp(1, r, 126)),
        (.125, .42 * ding)), .06, .25), .0008, .05)


@effect("sell", 1, role="medium", level=-13.5, most=1, pitch=.02)
def sell(r, i):
    """Off it goes, to the others. The coins are real, the feeling is mixed."""
    down = mix((0, glass(hz("A5"), r, .22, .8)), (.085, glass(hz("F5"), r, .28, .9)))
    return fade(glue(mix((0, .8 * d.paper(.18, r, 1, 900, 6000)), (.12, .38 * coin_ring(2300, 1, r, .13)),
        (.175, .42 * coin_ring(2620, 1, r, .15)), (.12, .38 * down), (.12, .35 * d.carton(.6, r, 150))), .06, .25), .003, .05)


@effect("bin", 1, role="medium", level=-14.5, most=1, pitch=.03)
def bin_(r, i):
    """Crumpled, dropped, gone."""
    crush = d.paper(.17, r, 1.3, 800, 5200, 4.0, lambda n: curve(n, (0, 0), (.02, 1), (.06, .5), (.10, 1), (.17, 0)))
    tin = mix((0, .7 * d.clank(.8, r, 372, .18)), (0, .8 * d.carton(.8, r, 128)), (.045, .22 * d.clank(.5, r, 540, .12)))
    return fade(glue(mix((0, .55 * saturate(crush / crush.std() * .4, 1.2)), (.19, 1.1 * tin)), .07, .25), .003, .05)


@effect("shuffle", 1, role="medium", level=-17, most=1, pitch=.02)
def shuffle(r, i):
    """A new shelf: a deck of delivery cards, riffled and squared."""
    parts, at, gap = [], 0.0, .030
    while at < .27:
        parts.append((at, (.35 + 1.5 * at) * mix((0, .55 * puff(.022, 800, 4200, r, .012, .0005)),
            (0, .4 * modes(secs(.03), [720 + 900 * at, 1500 + 1300 * at], [.018, .010], [1, .5], r)))))
        at, gap = at + gap * r.uniform(.85, 1.15), gap * .955
    return fade(mix(*parts, (.30, .30 * d.flap(.6, r)), (.375, .5 * d.flap(.9, r)), (.375, .5 * d.carton(.8, r, 170))), .0008, .03)


@effect("belt", 1, role="small", level=-19.5, most=1, pitch=.02)
def belt(r, i):
    """The conveyor moves on by one parcel."""
    n = secs(.36)
    f = curve(n, (0, 60), (.05, 118), (.28, 118), (.36, 50), log=True)
    hum = sum(np.sin(k * phase(f)) / k ** .7 for k in range(1, 14)) * curve(n, (0, 0), (.03, 1), (.29, .9), (.36, 0))
    rollers = mix(*[(.012 + .048 * k, mix((0, .5 * d.sticks(.5, r)), (0, .16 * d.carton(.4, r, 210)))) for k in range(7)])
    return fade(mix((0, .10 * lp(hum, 1500)), (0, .9 * rollers), (.355, .75 * d.carton(.8, r, 140)), (.355, .30 * d.tick(.9, r, .6))), .002, .03)


@effect("punch", 1, role="big", level=-13, most=1, pitch=.02)
def punch_hole(r, i):
    """The conductor's pliers: squeeze, snap, and a small round piece of card falls to the floor."""
    squeeze = .20 * d.tick(.6, r, .62)
    snap = mix((0, modes(secs(.09), [680, 1240, 2070, 3150], [.05, .038, .025, .012], [1, .9, .55, .25], r)),
        (0, .7 * puff(.03, 900, 4600, r, .016, .0003)), (0, .8 * thump(172, .07, .8, .008, .055, .5)))
    release = mix((0, .26 * d.tick(.8, r, .9)), (0, .10 * puff(.02, 1200, 4500, r, .012)))
    return fade(glue(mix((0, squeeze), (.022, .85 * snap), (.100, release), (.18, .05 * d.sticks(.3, r))), .08, .2, drive=2.0), .0006, .02)


@effect("card_full", 1, role="big", level=-11.5, most=1, pitch=0.0)
def card_full(r, i):
    """Five holes in a row, and the bell."""
    parts = []
    for k, m in enumerate(("F5", "G5", "A5", "C6", "D6")):
        parts += [(.072 * k, .30 * d.rim(.7, r, 1 + .05 * k)), (.072 * k, .50 * t.mallet(hz(m), .1, .8, r, kind="xylo"))]
    end = .072 * 5 + .03
    chord = mix(*[(end, glass(hz(m), r, .5, v)) for m, v in (("F6", 1), ("A6", .7), ("C7", .6))])
    return fade(glue(mix(*parts, (0, .34 * chord), (end, .9 * d.bell(1, r, hz("C7"), .55)), (end, .7 * d.stamp(1, r, 128))), .08, .3), .0008,
        .08)


@effect("reward", 1, role="big", level=-10.5, most=1, pitch=0.0)
def reward(r, i):
    """The call of the theme, gift-wrapped."""
    notes = ((0, "F5", .10), (.125, "C5", .10), (.25, "A5", .42))
    horn = mix(*[(a, t.brass(hz(m), dur, .85, r)) for a, m, dur in notes], (.25, .8 * t.brass(hz("F5"), .42, .8, r)),
        (.25, .8 * t.brass(hz("C5"), .42, .8, r)))
    bells = mix(*[(a, t.mallet(hz(m) * 2, .3, .8, r, kind="glock")[:secs(.55)]) for a, m, _ in notes],
        (.33, t.mallet(hz("C7"), .3, .7, r, kind="glock")[:secs(.5)]), (.41, t.mallet(hz("F7"), .3, .6, r, kind="glock")[:secs(.45)]))
    return fade(glue(mix((0, .9 * horn), (0, .9 * fade(bells, 0, .12)), (.25, .6 * d.snare(.7, r)), (.25, .5 * d.bass_drum(.8, r, 70, .25))),
        .12, .4), .001, .10)


@effect("count", 1, role="tiny", level=-25.5, most=2, pitch=.02)
def count(r, i):
    """One more on the bill."""
    return fade(mix((0, .7 * modes(secs(.026), [1180, 1960], [.018, .010], [1, .4], r)), (0, .25 * puff(.012, 900, 3800, r, .006, .0004))),
        .0005, .006)


@effect("unlock", 1, role="big", level=-10.5, most=1, pitch=0.0)
def unlock(r, i):
    """Two bolts, a lid, and light."""
    bolts = mix((0, .7 * d.key(.9, r)), (.085, .9 * d.key(1, r)), (.085, .5 * d.clank(.5, r, 520, .10)))
    lid = mix((0, .8 * d.carton(.9, r, 124)), (0, .22 * d.tape(.10, r, 700, 1300)))
    chord = mix(*[(.028 * k, glass(hz(m), r, .55, v)) for k, (m, v) in enumerate((("Bb5", .8), ("D6", .75), ("F6", .8), ("A6", .7),
        ("C7", .7)))])
    return fade(glue(mix((0, bolts), (.18, lid), (.21, .48 * chord), (.18, .25 * whoosh(.36, r, ((0, 700), (.36, 4200)), 1.8))), .10, .4), .0008,
        .10)


@effect("star", 1, role="medium", level=-13.5, most=2, pitch=.0)
def star(r, i):
    return fade(glue(mix((0, .10 * bubble(.09, 900, 2300, .03, .08, .004, .1)), (.045, .75 * glass(hz("C7"), r, .34, .9)),
        (.045, .40 * glass(hz("F6"), r, .34, .9)), (.095, .25 * glass(hz("F7"), r, .22, .7)), (.045, .25 * d.woodblock(.6, r, 1050))), .08, .3),
        .001, .06)


@effect("go", 1, role="big", level=-11.5, most=1, pitch=0.0)
def go(r, i):
    """Out of the door: a pea whistle, and boots that fall into step at the tempo of the wave."""
    n = secs(.30)
    trill = .5 + .5 * np.sin(phase(34.0, n))
    f = curve(n, (0, 1750), (.03, 2080), (.24, 2080), (.30, 1700), log=True) * (1 + .035 * trill)
    pea = (np.sin(phase(f)) + .25 * np.sin(phase(f * 1.19))) * (.55 + .45 * trill) * curve(n, (0, 0), (.012, .9), (.10, .65), (.13, 1),
        (.25, .9), (.30, 0))
    pea = .55 * pea + .05 * bp(r.standard_normal(n), 1500, 5500, 1) * curve(n, (0, 0), (.02, 1), (.25, 1), (.3, 0))
    boots = []
    for k in range(4):
        for _ in range(5):
            at = .40 + .25 * k + abs(r.normal(0, .010))
            boots += [(at, .30 * thump(r.uniform(95, 135), .10, .7, .012, .08, .6)), (at + .004, .16 * puff(.06, 350, 2400, r, .04))]
    return fade(glue(mix((0, .50 * pea), *boots, (.40, .35 * d.snare(.45, r)), (.90, .35 * d.snare(.5, r))), .10, .35), .001, .05)
