"""The road: shots, falling devils, gates, parcels, couriers, coins, explosions and one goose."""
import numpy as np

from synth import drums as d
from synth import tones as t
from synth.dsp import SR, TAU, bp, bump, curve, decay, fade, hp, hz, lp, mix, modes, norm, partials, phase, saturate, secs, sweep, tilt

from .toolbox import bubble, debris, effect, glass, glue, loop_filter, loop_noise, puff, rotor, throat, thump, whoosh

PENTA = [hz(x) for x in ("F5", "D5", "G5", "C5", "A5")]


# --- shooting and falling ----------------------------------------------------------------------------------------------

@effect("shot", 4, role="tiny", level=-27.5, most=6, pitch=.07)
def shot(r, i):
    """Toy gun. Mostly breath, a little plastic; the plastic is in tune, so a volley hums along with the music."""
    f = PENTA[i]
    tick = modes(secs(.05), [f, f * 1.71, f * 2.6], [.036, .024, .012], [1, .45, .16], r)
    x = mix((0, .50 * puff(.055, 480, 2100, r, .040, .0018)), (.0012, .30 * tick), (0, .30 * thump(205, .05, .7, .010, .038)))
    return lp(fade(x, .0012, .012), 4200, 2)


@effect("hit", 4, role="tiny", level=-30, most=5, pitch=.08)
def hit(r, i):
    """A pat on felt."""
    x = mix((0, .6 * puff(.036, 260, 950, r, .026, .0012)), (0, .42 * thump(262 * (1, 1.09, .93, 1.16)[i], .036, .45, .008, .028)))
    return lp(fade(x, .001, .010), 2600, 2)


@effect("pop", 5, role="medium", level=-18.5, most=6, pitch=.05)
def pop(r, i):
    """A devil falls: a cork leaves the bottle. The air column gets shorter while it rings, so the pitch jumps up."""
    end = hz("F5") * r.uniform(.985, 1.015)
    cork = bubble(.125, end * (.40, .46, .36, .43, .50)[i], end, bend=(.0085, .007, .010, .008, .0065)[i], t60=(.085, .075, .095, .08, .07)[i],
        attack=.0006, second=.20)
    ringing = modes(secs(.11), [end * 1.5, end * 2.52], [.055, .032], [.16, .09], r)
    lips = puff(.012, 900, 5200, r, .007, .0003) * .30
    air = puff(.07, 700, 3200, r, .045, .004) * .07
    x = mix((0, cork), (.004, ringing), (0, lips), (.002, air), (0, .30 * thump(155, .06, .9, .010, .045)))
    return fade(saturate(x, .9, .12), .0003, .012)


@effect("clink", 3, role="small", level=-24, most=3, pitch=.06)
def clink(r, i):
    """A shot that bounces off a hard hat: a plastic bowl with a metal rim."""
    f = (1180, 1290, 1090)[i]
    bowl = modes(secs(.13), f * np.array([1, 1.52, 2.24, 3.31]), [.075, .06, .05, .025], [1, .8, .55, .2], r)
    x = mix((0, bowl), (0, .35 * puff(.02, 900, 4200, r, .010, .0004)), (.03, .16 * bubble(.08, f * 1.9, f * 2.9, .03, .06)))
    return lp(fade(x, .0005, .015), 6500, 1)


@effect("miss", 2, role="tiny", level=-31, most=2, pitch=.08)
def miss(r, i):
    return whoosh(.11, r, ((0, 2300 - 300 * i), (.11, 850)), 1.1)


@effect("lost", 3, role="medium", level=-16.5, most=3, pitch=.03)
def lost(r, i):
    """One of yours. A little wooden knock and two notes down: 'oh no'."""
    a, b = ((hz("F5"), hz("D5")), (hz("E5"), hz("C5")), (hz("D5"), hz("Bb4")))[i]
    n = secs(.25)
    f = curve(n, (0, a * 1.02), (.070, a), (.088, b), (.16, b * .995), (.25, b * .93), log=True)
    level = curve(n, (0, 0), (.007, 1), (.066, .75), (.078, .35), (.092, .95), (.15, .62), (.25, 0))
    ph = phase(f)
    reed = (np.sin(ph) + .34 * np.sin(2 * ph + .5) + .16 * np.sin(3 * ph) + .05 * np.sin(4 * ph)) * level
    return fade(mix((0, reed), (0, .5 * d.woodblock(.6, r, 620)), (.004, .03 * puff(.2, 900, 3000, r, .2, .01))), .001, .015)


@effect("hat_lost", 2, role="small", level=-19.5, most=3, pitch=.06)
def hat_lost(r, i):
    """A hard hat comes off and rolls away."""
    f = (690, 760)[i]

    def knock(v, up):
        return modes(secs(.10), f * up * np.array([1, 1.58, 2.41, 3.6]), [.07, .05, .035, .02], np.array([1, .7, .5, .25]) * v, r)

    return fade(mix((0, knock(1, 1)), (0, .3 * puff(.02, 700, 4000, r, .01, .0005)), (.085, knock(.55, 1.10)), (.145, knock(.38, 1.17)),
        (.185, knock(.25, 1.23)), (.215, knock(.14, 1.28))), .0005, .02)


@effect("join", 3, role="small", level=-17.5, most=4, pitch=.03)
def join(r, i):
    """Somebody hops into the line."""
    a, b = (("C5", "F5"), ("D5", "G5"), ("F5", "A5"))[i]

    def hop(f, v):
        overtone = modes(secs(.09), [f * 3.96], [.030], [1], r)
        return v * mix((0, bubble(.10, f * .78, f, .008, .085, .0012, .22)), (0, .30 * overtone), (0, .10 * puff(.02, 800, 3500, r, .010)))

    return fade(mix((0, hop(hz(a), .8)), (.072, hop(hz(b), 1.0))), .0006, .02)


# --- gates -------------------------------------------------------------------------------------------------------------

@effect("gate_up", 1, role="small", level=-21, most=3, pitch=0.0)
def gate_up(r, i):
    """The number climbs. Tuned to C6, so the game can play a scale on it."""
    return fade(mix((0, glass(hz("C6"), r, .13, .8)), (0, .22 * puff(.012, 1800, 5200, r, .006, .0004))), .0006, .02)


@effect("gate", 1, role="big", level=-13.5, most=2, pitch=0.0)
def gate(r, i):
    air = whoosh(.42, r, ((0, 500), (.16, 3000), (.42, 1100)), 1.2, ((0, 0), (.10, 1), (.2, .55), (.42, 0)))
    chord = mix(*[(.035 + .017 * k, glass(hz(m), r, .62, v)) for k, (m, v) in enumerate((("F5", .9), ("A5", .75), ("C6", .7), ("D6", .55),
        ("G6", .5)))])
    return fade(glue(mix((0, .55 * air), (0, .55 * chord), (.03, .35 * thump(175, .12, .8, .015, .09, .3))), .10, .35), .002, .08)


@effect("gate_them", 1, role="big", level=-14, most=2, pitch=0.0)
def gate_them(r, i):
    """The same glass, but it has gone off."""
    n = secs(.72)
    air = whoosh(.45, r, ((0, 2600), (.45, 380)), 1.2, ((0, 0), (.05, 1), (.45, 0)))
    bend = curve(n, (0, 1.0), (.12, 1.0), (.72, .84))
    chord = np.zeros(n)
    for k, (m, v) in enumerate((("F4", 1), ("Ab4", .8), ("B4", .8), ("E5", .6))):
        f = hz(m) * r.uniform(.992, 1.008)
        x = modes(n, f * np.array([1, 1.011, 2.32, 4.25]), [.6, .55, .3, .12], np.array([1, .7, .4, .2]) * v, r, bend=bend)
        at = secs(.02 * k)
        chord[at:] += x[:n - at]
    return fade(glue(mix((0, .5 * air), (.02, .34 * chord), (.02, .4 * thump(98, .3, .5, .02, .25, .6))), .10, .35), .003, .08)


# --- parcels -----------------------------------------------------------------------------------------------------------

@effect("box_hit", 4, role="small", level=-25, most=4, pitch=.07)
def box_hit(r, i):
    x = d.carton(.75, r, f=(150, 163, 141, 172)[i], t60=.075, slap=1.6)[:secs(.11)]
    return lp(fade(x, .0008, .03), 5200, 1)


@effect("open", 2, role="big", level=-12, most=2, pitch=.02)
def open_parcel(r, i):
    """The tape goes, the lid flies, something nice is inside."""
    rip = d.tape(.15, r, 650 + 80 * i, 1500, 1)
    burst = mix((0, 1.1 * d.carton(1, r, f=138)), (.004, .9 * d.flap(1, r)), (0, .45 * puff(.16, 500, 5200, r, .11, .001)),
        (.05, .5 * d.flap(.6, r)))
    notes = (("F6", "A6", "C7", "F7"), ("C6", "F6", "A6", "C7"))[i]
    shine = mix(*[(.045 * k, glass(hz(m), r, .30, .75 - .1 * k)) for k, m in enumerate(notes)])
    return fade(glue(mix((0, .55 * rip), (.150, 1.0 * burst), (.185, .30 * shine), (.20, .25 * d.paper(.30, r, 1, 1500, 7000, 2))), .08), .002,
        .06)


@effect("unclaimed", 1, role="medium", level=-14.5, most=1, pitch=.02)
def unclaimed(r, i):
    """'Aww', and already the rotors start."""
    aw = t.brass(hz("A4"), .34, .7, r, "wf", kind="trombone")
    n = secs(.80)
    speed = curve(n, (0, 40), (.35, 120), (.8, 196), log=True)
    level = curve(n, (0, 0), (.15, .3), (.55, 1), (.68, .9), (.8, 0))
    spin = partials(speed, n, lambda k, f, tt: k ** -.6 / (1 + (f / 2300) ** 2.5) * (.4 + np.exp(-((f - 900) / 600) ** 2)), 18,
        r) + .10 * tilt(n, r, -2, 400, 5000)
    return fade(glue(mix((0, norm(aw, .9)), (.28, .42 * norm(spin) * level)), .08), .003, .04)


@effect("courier", 1, role="small", level=-25, most=2, pitch=.03, loop=True)
def courier(r, i):
    """A parcel drone. Every rotor closes after a second and a half, so the loop has no seam."""
    n = secs(1.5)
    t_ = np.arange(n) / n
    x = rotor(n, r, (279, 285, 292, 302), 1900)
    air = loop_noise(n, r, -2, 500, 5200) * (1 + .5 * np.sin(TAU * 24 * t_)) * .10
    whine = np.sin(TAU * 1050 * t_ + 1.6 * np.sin(TAU * 9 * t_)) * .06
    return (x * .7 + air + whine) * (1 + .13 * np.sin(TAU * 6 * t_) + .06 * np.sin(TAU * 11 * t_ + 1))


@effect("delivered", 1, role="medium", level=-13.5, most=2, pitch=.02)
def delivered(r, i):
    """Signed for, by them. A stamp, and a chord that means nothing good."""
    low = mix((0, t.brass(hz("D3"), .30, .75, r, kind="trombone")), (.004, t.brass(hz("Eb3"), .30, .7, r, kind="trombone")),
        (0, t.brass(hz("A2"), .30, .7, r, kind="tuba")))
    return fade(glue(mix((0, 1.3 * d.stamp(1, r, 104)), (.075, .85 * low)), .10, .35), .001, .05)


@effect("denied", 1, role="big", level=-11.5, most=2, pitch=.02)
def denied(r, i):
    """The courier is shot down: crunch, a rotor that gives up, and a short 'ha!'."""
    n = secs(.42)
    fall = partials(curve(n, (0, 330), (.42, 70), log=True), n, lambda k, f, tt: k ** -.5 / (1 + (f / 2600) ** 2.5), 20, r) * curve(n, (0, 1),
        (.3, .6), (.42, 0))
    crunch = mix((0, d.clank(.9, r, 420, .22)), (.006, d.carton(1, r, 150)), (0, .6 * puff(.14, 600, 5500, r, .10)),
        (.045, .6 * d.clank(.6, r, 610, .14)), (.09, .5 * d.flap(.7, r)))
    ha = mix((0, t.brass(hz("C5"), .07, .9, r)), (.10, t.brass(hz("F5"), .22, 1, r)), (.10, t.brass(hz("A5"), .22, .9, r)),
        (.10, .8 * t.brass(hz("F4"), .22, .9, r, kind="trombone")))
    return fade(glue(mix((0, 1.0 * crunch), (.02, .32 * norm(fall)), (.24, 1.25 * ha)), .10, .3), .001, .05)


@effect("stolen", 1, role="medium", level=-13.5, most=2, pitch=.03)
def stolen(r, i):
    """Porch pirate: a slide whistle with no shame, and the parcel is gone."""
    n = secs(.32)
    f = curve(n, (0, 430), (.05, 460), (.24, 1500), (.32, 1250), log=True) * (1 + .012 * np.sin(TAU * 13 * np.arange(n) / SR))
    ph = phase(f)
    slide = (np.sin(ph) + .16 * np.sin(2 * ph) + .07 * np.sin(3 * ph)) * curve(n, (0, 0), (.012, 1), (.24, .8), (.32, 0))
    return fade(mix((0, .75 * slide), (0, .8 * d.flap(.7, r)), (.02, .35 * d.paper(.24, r, 1, 900, 6000, 1.5)),
        (.02, .05 * puff(.3, 1500, 6000, r, .3, .02))), .001, .03)


@effect("dropped", 1, role="medium", level=-16.5, most=2, pitch=.05)
def dropped(r, i):
    return fade(mix((0, d.carton(1, r, 122)), (.002, .3 * d.flap(.6, r)), (.135, .5 * d.carton(.7, r, 139)), (.205, .25 * d.carton(.5, r, 151)),
        (.16, .10 * d.paper(.16, r))), .0008, .04)


# --- things that go off ------------------------------------------------------------------------------------------------

def blast(length, r, low, t60, bright, bits):
    n = secs(length)
    boom = thump(low, length, 2.4, .020, t60, .55)
    fire = sweep(tilt(n, r, -1, 60, 9000), curve(n, (0, bright), (.03, bright * .55), (length * .5, 420), (length, 180), log=True), .8,
        "lp") * bump(n, .0012, t60 * 1.05)
    crack = puff(.035, 700, 5000, r, .02, .0004)
    rubble = debris(length, r, bits, lambda v: (d.carton(v, r, r.uniform(120, 210)) if r.uniform() < .5 else d.woodblock(v, r,
        r.uniform(380, 900))) * .6, 1.3, (.55, .08))
    x = mix((0, .95 * boom), (0, .95 * fire), (0, .5 * crack))
    x = saturate(x * 1.6, 1.3, .1)
    return mix((0, x), (.05, .22 * rubble))


@effect("boom_small", 3, role="big", level=-10.5, most=3, pitch=.06)
def boom_small(r, i):
    """A toy barrel. More 'pomf' than bang."""
    return fade(glue(blast(.46, r, (74, 82, 68)[i], .26, 3400, 7), .10, .3), .0006, .08)


@effect("boom_big", 2, role="huge", level=-7.5, most=2, pitch=.04)
def boom_big(r, i):
    a = blast(1.05, r, (52, 47)[i], .62, 4600, 18)
    b = blast(.6, r, (63, 58)[i], .34, 2200, 6)
    x = mix((0, a), (.055 + .02 * i, .45 * b))
    return fade(glue(x, .14, .7, "field", drive=1.2), .0006, .20)


@effect("throw", 2, role="small", level=-21, most=3, pitch=.07)
def throw(r, i):
    """Whoop."""
    n = secs(.24)
    f = curve(n, (0, 300 + 40 * i), (.15, 640 + 60 * i), (.24, 560), log=True)
    hum = np.sin(phase(f)) * curve(n, (0, 0), (.05, .6), (.14, 1), (.24, 0))
    return fade(mix((0, .34 * hum), (0, .8 * whoosh(.24, r, ((0, 500), (.14, 1700), (.24, 900)), 1.3))), .003, .02)


@effect("land", 2, role="small", level=-17.5, most=3, pitch=.07)
def land(r, i):
    return fade(mix((0, thump((112, 124)[i], .15, .9, .013, .10, .6)), (0, .55 * puff(.09, 260, 1500, r, .06)),
        (.012, .14 * debris(.16, r, 6, lambda v: d.sticks(v, r) * .8))), .0008, .03)


@effect("snipe", 2, role="big", level=-13, most=2, pitch=.03)
def snipe(r, i):
    """One shot that means it."""
    crack = mix((0, puff(.05, 700, 4200, r, .032, .0003)), (0, .9 * modes(secs(.09), [640, 1130, 1720], [.05, .035, .02], [1, .7, .4], r)))
    body = saturate(1.3 * thump((96, 104)[i], .22, 2.2, .012, .16, .5), 1.2)
    x = mix((0, .8 * crack), (0, .8 * body))
    return fade(glue(mix((0, x), (.105, .16 * lp(x, 1800)), (.20, .09 * lp(x, 1200))), .12, .4, "field", drive=1.6), .0004, .06)


@effect("beam", 1, role="medium", level=-13.5, most=2, pitch=.03)
def beam(r, i):
    """A long wire struck with a hammer: the high notes arrive first."""
    n = secs(.36)
    t_ = np.arange(n) / SR
    x = np.zeros(n)
    for k, g in ((1, 1), (2, .5), (3, .25)):
        ph = np.cumsum(TAU / SR * np.minimum(3900, 250 + 78 / (t_ / k + .012) ** 1.05))
        x += g * np.sin(ph) * bump(n, .0008, .30 / k ** .5)
    buzz = 1 - .35 * (.5 + .5 * np.sin(TAU * 74 * t_))
    return fade(glue(lp(mix((0, x * buzz), (0, .7 * thump(150, .10, 1.4, .012, .08, .5))), 4200, 1), .10, .3), .0008, .05)


@effect("rocket", 2, role="small", level=-17.5, most=3, pitch=.07)
def rocket(r, i):
    n = secs(.44)
    f = curve(n, (0, 520), (.44, 1650 + 200 * i), log=True) * (1 + .02 * np.sin(TAU * 21 * np.arange(n) / SR))
    fizz = tilt(n, r, -2, 600, 5000) * np.clip(1 + .8 * lp(r.standard_normal(n), 90) / .06, .1, 2.5)
    env = curve(n, (0, 0), (.02, 1), (.2, .7), (.44, 0))
    return fade(mix((0, .28 * fizz * env), (0, .22 * np.sin(phase(f)) * env), (0, .8 * puff(.07, 300, 2400, r, .045))), .001, .05)


@effect("burn", 1, role="small", level=-22, most=2, pitch=.08)
def burn(r, i):
    n = secs(.36)
    spit = np.zeros(n)
    at = r.integers(0, n, 70)
    spit[at] = np.exp(r.normal(0, .8, 70))
    spit = bp(np.convolve(spit, decay(secs(.004), .004))[:n], 900, 5500, 1)
    return fade((.30 * tilt(n, r, 1, 1800, 6200) + 1.6 * spit) * curve(n, (0, 0), (.02, 1), (.12, .55), (.36, 0)), .002, .04)


@effect("freeze", 1, role="medium", level=-15, most=2, pitch=.04)
def freeze(r, i):
    """Water that changes its mind."""
    n = secs(.30)
    cracks = np.zeros(n)
    at = (np.sort(r.uniform(0, 1, 46)) ** .7 * (n - 1)).astype(int)
    cracks[at] = r.uniform(.3, 1, 46) * r.choice([-1, 1], 46)
    ice = modes(secs(.06), [1650, 2480, 3730], [.03, .02, .012], [1, .8, .5], r)
    crackle = np.convolve(cracks, ice)[:n] * np.linspace(.3, 1, n)
    chord = mix(*[(.012 * k, glass(hz(m), r, .42, .8)) for k, m in enumerate(("D6", "A6", "B6", "E7"))])
    return fade(glue(mix((0, .30 * crackle), (.20, .36 * chord), (.20, .30 * puff(.05, 1500, 6000, r, .03))), .12, .35), .002, .08)


@effect("gold", 1, role="medium", level=-14.5, most=2, pitch=.02)
def gold(r, i):
    """Somebody turns to gold: a shiver that ends in a coin."""
    n = secs(.34)
    shine = sum(np.sin(phase(hz(m) * curve(n, (0, .5), (.30, 1), log=True))) for m in ("F6", "A6", "C7")) * curve(n, (0, 0), (.25, .5),
        (.32, .8), (.34, 0)) / 3
    bells = mix(*[(.045 * k, d.bell(.9 - .12 * k, r, hz(m), .50)) for k, m in enumerate(("F6", "C7", "F7"))])
    return fade(glue(mix((0, .30 * shine), (0, .20 * whoosh(.34, r, ((0, 900), (.34, 5200)), 2)), (.29, 1.1 * bells)), .10, .35), .003, .08)


@effect("door", 1, role="big", level=-12.5, most=2, pitch=.04)
def door(r, i):
    """Two boards and a lock."""

    def snap(v, f):
        board = modes(secs(.13), f * np.array([1, 1.47, 2.3, 3.4, 5.1]), [.10, .08, .05, .035, .02], [1, .9, .7, .5, .3], r)
        return v * mix((0, puff(.05, 600, 5200, r, .028, .0003)), (0, board))

    splinters = debris(.30, r, 9, lambda v: d.woodblock(v, r, r.uniform(420, 1100)), 1.2, (.7, .1))
    x = mix((0, .8 * snap(1, 265)), (0, .8 * thump(105, .16, 1.0, .014, .12, .6)), (.028, .5 * snap(.7, 410)), (.09, .45 * snap(.6, 330)),
            (.10, .35 * splinters), (.17, .3 * snap(.5, 520)), (.24, .25 * d.clank(.5, r, 900, .12)))
    return fade(glue(x, .10, .3, drive=1.1), .0004, .06)


# --- money -------------------------------------------------------------------------------------------------------------

def coin_ring(f, v, r, t60=.16):
    return modes(secs(t60 * 1.1), f * np.array([1, 1.004, 1.49, 2.31, 3.2]), t60 * np.array([1, .9, .8, .5, .3]),
        np.array([1, .4, .5, .35, .12]) * v, r)


@effect("coin", 3, role="small", level=-22.5, most=4, pitch=.06)
def coin(r, i):
    """A coin lands and makes up its mind."""
    f = (2350, 2520, 2210)[i]
    gaps = ((0, .075, .120), (0, .085, .128), (0, .066, .104))[i]
    x = mix(*[(g, coin_ring(f * (1 + .02 * k), v, r, .15 - .03 * k)) for k, (g, v) in enumerate(zip(gaps, (1, .55, .3)))],
        (0, .4 * thump(420, .03, .5, .006, .02)))
    return lp(fade(x, .0006, .02), 7000, 1)


@effect("coin_got", 3, role="small", level=-17.5, most=4, pitch=.03)
def coin_got(r, i):
    """Into the tin with it."""
    grace, notes = (("D6", ("F6", "C7")), ("C6", ("F6", "A6")), ("E6", ("G6", "C7")))[i]

    def ting(m, v, t60):
        return modes(secs(t60 * 1.1), hz(m) * np.array([1, 2.0, 2.76, 5.4]), t60 * np.array([1, .6, .45, .2]), np.array([1, .18, .22, .08]) * v, r)

    x = mix((0, .5 * ting(grace, 1, .08)), (.038, ting(notes[0], .9, .22)), (.040, ting(notes[1], .6, .20)),
        (.038, .10 * coin_ring(2900, 1, r, .10)), (0, .10 * puff(.02, 1500, 5000, r, .01)))
    return fade(x, .0008, .03)


# --- the goose ---------------------------------------------------------------------------------------------------------

def goose(points, r, rough=.35):
    """points: (seconds, Hz, level). A goose starts low, breaks into its upper register, and does not apologise."""
    n = secs(points[-1][0])
    f = curve(n, *[(a, b) for a, b, _ in points], log=True) * (1 + .012 * lp(r.standard_normal(n), 30) / .035)
    level = lp(curve(n, *[(a, c) for a, _, c in points]), 120, 1)
    x = throat(f, level, r, [(1080, 0, 330), (2250, -2, 520), (3300, -9, 800)], bright=4200, slope=.15, rough=rough, rate=88, breath=.10)
    return saturate(x * 1.4, 1.5, .25)


@effect("honk", 3, role="big", level=-11.5, most=1, pitch=.05)
def honk(r, i):
    if i == 0:
        x = goose(((0, 330, 0), (.014, 350, .75), (.062, 370, .7), (.074, 560, 1), (.17, 545, 1), (.24, 470, .7), (.29, 400, 0)), r)
    elif i == 1:
        a = goose(((0, 340, 0), (.012, 360, .8), (.040, 380, .7), (.050, 540, 1), (.10, 530, .9), (.145, 450, 0)), r)
        b = goose(((0, 350, 0), (.012, 380, .8), (.045, 400, .7), (.055, 600, 1), (.15, 575, 1), (.21, 480, .6), (.25, 400, 0)), r)
        x = mix((0, .85 * a), (.165, b))
    else:
        x = goose(((0, 300, 0), (.016, 315, .8), (.10, 335, .75), (.112, 520, 1), (.20, 540, 1), (.215, 400, .9), (.25, 410, .85),
            (.262, 560, 1), (.34, 520, .8), (.42, 380, 0)), r, .5)
    return fade(glue(x, .08, .25), .001, .03)


# --- machines and moments ----------------------------------------------------------------------------------------------

@effect("roller", 1, role="medium", level=-18, most=2, pitch=.0, loop=True)
def roller(r, i):
    """Steamroller: eight puffs of a one-cylinder engine per loop, one per half beat at 120 BPM, and gravel under the drum."""
    n = secs(2.0)
    out = np.zeros(n + secs(.4))
    for k in range(8):
        at = secs(.25 * k)
        v = (1, .8, .9, .75, 1, .8, .85, .8)[k]
        chug = mix((0, thump(66, .22, .8, .02, .17, 1.0)), (0, .8 * puff(.16, 180, 900, r, .11, .004)),
            (.11, .28 * puff(.10, 260, 1300, r, .07, .006)), (.02, .20 * d.clank(.5, r, 260, .12)))
        m = min(len(chug), len(out) - at)
        out[at:at + m] += v * chug[:m]
    out[:len(out) - n] += out[n:]
    out = out[:n]
    grit = np.zeros(n)
    at = r.integers(0, n, 900)
    grit[at] = np.exp(r.normal(-.6, .9, 900)) * r.choice([-1, 1], 900)
    grit = loop_filter(grit, lambda y: bp(np.convolve(y, decay(secs(.003), .003))[:len(y)], 500, 3400, 1))
    rumble = loop_noise(n, r, -4, 60, 700)
    return loop_filter(saturate(out * .8 + .55 * grit + .13 * rumble, 1.1, .1), lambda y: hp(y, 45))


@effect("warn", 1, role="medium", level=-12.5, most=1, pitch=0.0)
def warn(r, i):
    """Mind your lane. Two tones, round enough for the hundredth time."""

    def beep(m, v):
        return norm(t.beeper(hz(m), .095, .8, r)) * v

    x = mix((0, beep("D5", 1)), (.115, beep("A4", .92)), (.230, beep("D5", 1)), (.345, beep("A4", .92)))
    return fade(lp(x, 2600, 1), .002, .01)


@effect("last_stand", 1, role="big", level=-10, most=1, pitch=0.0)
def last_stand(r, i):
    """One left. The drum stops, a bugle does not."""
    boom = mix((0, d.bass_drum(1, r, 58, .5)), (0, .5 * d.snare(1, r, rim=1)))
    heart = mix((0, d.heart(.8, r, 62)), (.42, d.heart(.65, r, 62)))
    call = mix((0, t.brass(hz("A4"), .09, .8, r)), (.115, t.brass(hz("A4"), .09, .85, r)), (.23, t.brass(hz("D5"), .62, .95, r, "zv")),
        (.24, .6 * t.brass(hz("F5"), .60, .8, r, "zv")))
    return fade(glue(mix((0, 1.1 * boom), (.16, .8 * heart), (.27, 1.15 * call)), .16, .6, "field"), .001, .15)


@effect("shove", 1, role="medium", level=-14.5, most=2, pitch=.05)
def shove(r, i):
    """Everybody pushes at once."""
    n = secs(.26)
    hup = throat(curve(n, (0, 175), (.05, 215), (.26, 140), log=True), curve(n, (0, 0), (.015, 1), (.09, .6), (.2, 0), (.26, 0)), r,
        [(620, 0, 160), (1080, -4, 220), (2500, -14, 500)], bright=2200, slope=.7)
    return fade(mix((0, .42 * hup), (.03, .9 * thump(118, .16, .9, .016, .12, .6)), (.02, .55 * puff(.18, 220, 1500, r, .12, .008)),
        (.05, .3 * d.carton(.7, r, 140))), .002, .04)


@effect("revive", 2, role="medium", level=-14, most=2, pitch=.02)
def revive(r, i):
    """Up you get."""
    notes = (("F4", "A4", "C5", "F5", "A5"), ("D4", "F4", "A4", "D5", "G5"))[i]
    run = fade(mix(*[(.048 * k, t.mallet(hz(m), .1, .55 + .1 * k, r, kind="marimba")) for k, m in enumerate(notes)])[:secs(.58)], 0, .25)
    lift = bubble(.24, 260, 760, .10, .22, .01, .1)
    return fade(glue(mix((0, 1.6 * run), (0, .08 * lift), (.19, .16 * glass(hz(notes[-1]) * 2, r, .35, .7)),
        (0, .12 * whoosh(.35, r, ((0, 600), (.35, 3200)), 1.6))), .10, .3), .002, .08)


@effect("doll", 2, role="small", level=-19.5, most=4, pitch=.06)
def doll(r, i):
    """One wooden doll out of another."""
    f = (560, 640)[i]
    x = mix((0, .55 * d.woodblock(.8, r, f * 1.3)), (.020, bubble(.085, f * .62, f, .007, .060, .0005, .30)),
        (.020, .35 * modes(secs(.07), [f * 1.7, f * 2.9], [.04, .02], [1, .5], r)))
    return fade(x, .0005, .015)


@effect("drum", 2, role="medium", level=-15.5, most=2, pitch=.05)
def drum(r, i):
    """Straight through the drum skin."""
    x = mix((0, d.snare(1, r, tune=(205, 224)[i], wires=1.3, rim=.8)), (0, .5 * d.tenor(.9, r, (165, 182)[i], .2)),
        (.075, .30 * d.buzz(.4, r, lambda v: d.snare(v, r, tune=230))), (.16, .30 * d.sticks(.8, r)))
    return fade(x[:secs(.34)], .0004, .08)


@effect("copter", 1, role="small", level=-24.5, most=2, pitch=.03, loop=True)
def copter(r, i):
    """Toy helicopter: fourteen chops a second and a wind-up motor."""
    n = secs(1.0)
    t_ = np.arange(n) / n
    chop = np.maximum(0, np.sin(TAU * 14 * t_)) ** 3
    air = loop_noise(n, r, -2.5, 200, 3200) * chop
    motor = rotor(n, r, (117, 119), 1500) * (.6 + .4 * chop)
    gear = np.sin(TAU * 820 * t_ + 2.2 * np.sin(TAU * 14 * t_)) * .10
    return .32 * air + .55 * motor + gear * (.7 + .3 * chop)
