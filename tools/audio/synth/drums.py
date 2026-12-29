"""The drum line, the kit around it, and percussion found in a post room.

Every function takes a velocity (0..1) and a random generator and returns one mono hit. Louder hits are not only louder:
they are brighter, longer and bend further, as on a real drum.
"""
import numpy as np

from .dsp import (SR, bp, bump, curve, decay, eq, fade, hp, lp, mix, modes, pad, phase, ring, rng, saturate,
                  secs, tilt, wander)

HEAD = np.array([1, 1.59, 2.14, 2.30, 2.65, 2.92, 3.50, 3.60, 4.06])  # membrane modes


# --- drum line ---------------------------------------------------------------------------------------------------------

def snare(v, r, tune=196.0, wires=1.0, ringing=1.0, rim=0.0, tight=0.0):
    """Field snare: stick, two coupled heads, wooden shell, and wires that rattle against the lower head.

    tight 0 = deep wooden field drum, 1 = high-tension drum-corps snare; rim adds the crack of a rimshot.
    """
    n = secs(0.34)
    f = tune * (1 + 0.75 * tight) * (1 + r.normal(0, 0.006))
    t = np.arange(n) / SR
    bend = 1 + (0.05 + 0.05 * v) * np.exp(-t / 0.011)
    head = modes(n, f * HEAD * (1 + r.normal(0, 0.008, 9)),
                 np.array([0.17, 0.12, 0.10, 0.09, 0.08, 0.07, 0.06, 0.05, 0.05]) * ringing * (1 - 0.35 * tight),
                 np.array([1, .75, .5, .42, .3, .26, .2, .16, .12]) * r.uniform(0.75, 1.25, 9), r, bend=bend)
    head += 0.5 * modes(n, [f * 1.72], [0.09], [1], r, bend=bend)
    head *= 1 - np.exp(-t / 0.0006)
    # the wires: noise that is let through whenever the lower head pushes against them
    noise = tilt(n, r, -1.0, 1100, 5200 + 5200 * v)
    beat = 0.55 + 0.45 * np.abs(np.sin(np.pi * f * 1.02 * t + r.uniform(0, 3))) ** 0.7
    rattle = 1 + 0.35 * lp(r.standard_normal(n), 140) / 0.08
    late = secs(0.0012)
    env = 0.72 * bump(n, 0.0022, 0.085 + 0.045 * v) + 0.28 * bump(n, 0.006, 0.20 + 0.16 * v)
    wire = np.concatenate([np.zeros(late), noise * beat * np.clip(rattle, 0.3, 1.8) * env])[:n]
    stick = bp(r.standard_normal(n), 1400, 3200 + 5200 * v, 1) * decay(n, 0.012)
    shell = ring(stick * 1.0, [545, 930, 1480], [0.045, 0.035, 0.025], [1.0, 0.8, 0.6])
    out = 0.62 * head * v ** 1.15 + 0.50 * wires * wire * v ** 0.85 + 0.30 * stick * v ** 1.5 + 0.5 * shell * v ** 1.3
    if rim:
        crack = modes(n, [842, 1310, 1790, 2460, 3380], [0.075, 0.06, 0.05, 0.035, 0.022], [.7, .8, 1, .55, .3], r)
        out += rim * 0.42 * crack * v ** 1.5
    return fade(saturate(out * 1.5, 0.9, 0.08), 0.0003, 0.03) * 0.62


def gated(v, r, hold=0.15, **kw):
    """Snare in a huge room whose door is slammed after `hold` seconds."""
    dry = snare(v, r, **kw)
    n = secs(hold + 0.05)
    big = np.zeros(n)
    for lo, hi, g in ((180, 700, .9), (700, 2500, 1.0), (2500, 7500, .55)):
        big += g * bp(r.standard_normal(n), lo, hi, 1)
    big *= curve(n, (0, 0), (0.008, .8), (0.03, 1), (hold, .62), (hold + .014, 0))
    return mix((0, dry), (0.004, fade(big, .001, .004) * .26 * v ** 1.2))


def flam(v, r, hit=snare, gap=0.027, soft=0.38, **kw):
    g = gap * r.uniform(0.88, 1.12)
    return mix((0, hit(v * soft, r, **kw)), (g, hit(v, r, **kw))), g


def drag(v, r, hit=snare, **kw):
    a, b = r.uniform(0.026, 0.031), r.uniform(0.026, 0.031)
    return mix((0, hit(v * .30, r, **kw)), (a, hit(v * .34, r, **kw)), (a + b, hit(v, r, **kw))), a + b


def buzz(v, r, hits, rate=1.0):
    """One press stroke of a roll: the stick bounces, faster and softer. `hits` is a function (velocity) -> sound."""
    parts, t, gap, a = [], 0.0, 0.0235 * rate, 1.0
    for _ in range(6):
        parts.append((t, hits(max(0.06, v * a)) * (0.9 if t else 1)))
        t += gap * r.uniform(0.9, 1.1)
        gap *= 0.87
        a *= 0.72
    return mix(*parts)


def bass_drum(v, r, f=58.0, t60=0.34, knock=1.0):
    """Marching bass drum. The low mode carries it on big speakers, the knock and the driven overtones on a phone."""
    n = secs(t60 * 1.25 + 0.05)
    t = np.arange(n) / SR
    bend = 1 + (0.35 + 0.65 * v) * np.exp(-t / 0.013) + 0.12 * np.exp(-t / 0.06)
    low = modes(n, f * np.array([1, 1.59, 2.14, 2.65]), t60 * np.array([1, .5, .36, .3]), np.array([1, .45, .28, .18]), r,
                phases=np.zeros(4), bend=bend)
    felt = lp(r.standard_normal(n), 1100 + 2900 * v, 2) * decay(n, 0.020)
    body = ring(felt, [184, 318, 487, 760, 1180], [0.075, 0.06, 0.05, 0.035, 0.02], [1.0, 1.5, 1.7, 1.3, 0.7])
    out = 0.85 * low * v + knock * (1.8 * body + 0.26 * felt) * v ** 1.4
    out = saturate(out * 1.8, 1.5, 0.25)
    return fade(out, 0.0008, 0.04) * 0.62


def tenor(v, r, f=170.0, t60=0.26):
    """Tenor drum of a marching quad: hard mallet, clear pitch, short."""
    n = secs(t60 * 1.3 + 0.03)
    t = np.arange(n) / SR
    bend = 1 + (0.05 + 0.13 * v) * np.exp(-t / 0.018)
    ratio = np.array([1, 1.505, 1.98, 2.44, 2.89, 3.36])
    head = modes(n, f * ratio * (1 + r.normal(0, 0.004, 6)), t60 * np.array([1, .8, .55, .4, .3, .22]),
                 np.array([1, .6, .42, .3, .2, .14]) * r.uniform(0.8, 1.2, 6), r, bend=bend)
    tick = bp(r.standard_normal(n), 900, 2600 + 3200 * v, 1) * decay(n, 0.011)
    out = head * v + 0.30 * tick * v ** 1.6 + 0.3 * ring(tick, [610, 1080], [.04, .03], [1, .7]) * v
    return fade(saturate(out * 1.3, 0.9, 0.1), 0.0005, 0.03) * 0.66


def rim(v, r, f=1.0):
    """Stick laid across the drum: a dry wooden click with a little drum under it."""
    n = secs(0.12)
    click = bp(r.standard_normal(n), 700, 5200, 1) * decay(n, 0.008)
    wood = modes(n, np.array([398, 815, 1690, 2530, 3720]) * f * (1 + r.normal(0, 0.008, 5)), [.07, .055, .038, .026, .015],
                 np.array([.38, .8, 1, .42, .16]) * r.uniform(.85, 1.15, 5), r)
    return fade((wood * v + 0.35 * click * v ** 1.5) * 0.55, 0.0003, 0.02)


def sticks(v, r):
    """Two sticks clicked together (count-ins, light sixteenth notes)."""
    n = secs(0.07)
    f = 1 + r.normal(0, 0.012)
    x = modes(n, np.array([1180, 2290, 3450]) * f, [.035, .022, .014], [1, .5, .22], r)
    return fade(x * v * 0.5 + 0.12 * v ** 1.6 * bp(r.standard_normal(n), 1500, 6000, 1) * decay(n, .006), 0.0003, 0.01)


# --- metal -------------------------------------------------------------------------------------------------------------

def _plate(n, r, lo, hi, count, t60, slope):
    f = np.exp(r.uniform(np.log(lo), np.log(hi), count))
    return modes(n, f, t60 / (1 + (f / 5200) ** 1.1) * r.uniform(0.6, 1.4, count),
                 (f / 2000) ** slope * r.uniform(0.3, 1, count) / np.sqrt(count) * 2, r)


def crash(v, r, t60=1.7, lo=330):
    """Pair of hand cymbals. The highs arrive a little later than the lows and leave earlier."""
    n = secs(t60 * 1.1)
    metal = _plate(n, r, lo, 9500, 110, t60 * 1.2, -0.25)
    wash = (0.55 * tilt(n, r, 0, 500, 2600) * bump(n, 0.003, t60 * 0.75) + 0.8 * tilt(n, r, 0, 2500, 6500 + 3500 * v)
            * bump(n, 0.012, t60 * 0.8) + 0.8 * tilt(n, r, 0, 900, 7000) * decay(n, 0.09))
    x = 0.8 * metal * bump(n, 0.004, 9) + 0.42 * wash
    return fade(eq(x, ("high", 7500, -5 + 4 * v)), 0.0008, 0.25) * v * 0.42


def hat(v, r, opened=0.0, dark=0.0):
    """Hi-hat between closed (0) and open (1)."""
    t60 = 0.045 + 0.05 * v + 0.45 * opened
    n = secs(t60 * 1.3 + 0.02)
    metal = _plate(n, r, 2600, 11000, 46, t60 * 1.2, 0.15)
    wash = tilt(n, r, 0, 4200, 8800 - 2800 * dark) * bump(n, 0.0012, t60)
    x = 0.55 * metal * bump(n, 0.001, 9) + 0.5 * wash
    return fade(hp(x, 2600, 1), 0.0004, 0.02) * v ** 1.2 * 0.36


def ride(v, r, bell=0.0):
    n = secs(0.95)
    f = np.array([412, 655, 1010, 1390, 1930, 2700, 3480, 4390, 5300]) * (1 + r.normal(0, 0.004, 9))
    ping = modes(n, f, np.array([.9, .8, .7, .6, .5, .42, .34, .25, .2]), np.array([.3, .4, .5, .55, .6, .6, .5, .35, .25]) *
                 r.uniform(.6, 1.2, 9), r)
    wash = tilt(n, r, 0, 2800, 7600) * bump(n, 0.006, 0.5)
    tick = bp(r.standard_normal(n), 2500, 8000, 1) * decay(n, 0.012)
    return fade((0.22 * ping * (1 + bell) + 0.20 * wash * (0.5 + v) + 0.25 * tick) * v, 0.0004, 0.2) * 0.5


def shaker(v, r, t=0.055):
    """Beads thrown forward: a swell that stops dead."""
    n = secs(t * 1.9)
    env = curve(n, (0, 0), (t * .55, 0.35), (t * 0.9, 1), (t * 1.15, 0.35), (t * 1.8, 0))
    grains = np.clip(1 + 0.8 * lp(r.standard_normal(n), 900) / 0.2, 0.1, 3)
    return tilt(n, r, 0, 3300, 5200 + 3300 * v) * env * grains * v * 0.12


def tambourine(v, r):
    """A dozen jingle pairs that do not hit at the same moment."""
    n = secs(0.24)
    out = np.zeros(n)
    base = np.array([3950, 5230, 6890, 8450, 10100])
    for _ in range(9):
        at = secs(abs(r.normal(0, 0.012)))
        x = modes(n - at, base * r.uniform(0.94, 1.06, 5), r.uniform(0.07, 0.19, 5), r.uniform(.3, 1, 5) * [1, 1, .8, .5, .3], r)
        out[at:] += x * r.uniform(0.3, 1)
    skin = lp(r.standard_normal(n), 900) * decay(n, 0.03)
    return fade(out * 0.10 * v + skin * 0.35 * v * v, 0.0005, 0.03) * 0.6


def bell(v, r, f=2093.0, t60=1.5, warm=0.0):
    """The bell on the counter. Two almost equal modes make it sing."""
    n = secs(t60 * 1.1)
    k = np.array([1, 1.0021, 2.71, 2.723, 4.52, 5.19])
    x = modes(n, f * k, t60 * np.array([1, .9, .42, .4, .2, .14]), np.array([1, .24, .40, .14, .22, .16]) * (1 - warm * np.array([0, 0, .5, .5,
        .8, .8])), r)
    tick = bp(r.standard_normal(n), 2500, 7000, 1) * decay(n, 0.006)
    return fade(x * 0.30 * v + tick * 0.12 * v, 0.0008, 0.1)


def cowbell(v, r, f=562.0):
    n = secs(0.3)
    x = modes(n, f * np.array([1, 1.504, 2.62, 3.94, 5.3]), [.16, .14, .07, .05, .03], [1, .85, .4, .3, .15], r)
    x += 0.4 * bp(r.standard_normal(n), 700, 4500, 1) * decay(n, 0.012)
    return fade(saturate(x * v * 1.2, 1.0, 0.15), 0.0004, 0.03) * 0.42


def woodblock(v, r, f=890.0):
    n = secs(0.13)
    x = modes(n, f * np.array([1, 1.47, 2.42, 3.9]), [.065, .045, .025, .012], [1, .5, .3, .12], r)
    x += 0.3 * bp(r.standard_normal(n), 600, 3800, 1) * decay(n, 0.007)
    return fade(x * v * 0.62, 0.0004, 0.02)


def clank(v, r, f=310.0, t60=0.5):
    """Struck iron: girders, tail lifts, the fork of a forklift."""
    n = secs(t60 * 1.2)
    k = np.array([1, 1.83, 2.61, 3.47, 4.38, 5.72, 7.1, 9.3]) * (1 + r.normal(0, 0.02, 8))
    x = modes(n, f * k, t60 * np.array([1, .8, .75, .6, .5, .35, .25, .15]), np.array([.8, 1, .7, .75, .5, .4, .3, .2]) *
              r.uniform(.6, 1.2, 8), r)
    x += 0.8 * bp(r.standard_normal(n), 500, 5500, 1) * decay(n, 0.018)
    return fade(saturate(x * v * 0.9, 1.1, 0.1), 0.0004, 0.05) * 0.5


def castanet(v, r):
    n = secs(0.09)
    out = np.zeros(n)
    for at, a in ((0, 1.0), (secs(r.uniform(0.007, 0.012)), 0.55)):
        out[at:] += a * modes(n - at, np.array([1240, 2160, 3300]) * r.uniform(.97, 1.03), [.035, .026, .014], [1, .8, .35], r)
    return fade(out * v * 0.42, 0.0004, 0.02)


def vibraslap(v, r):
    n = secs(0.95)
    t = np.arange(n) / SR
    rate = 27 - 9 * t
    chat = np.maximum(0, np.sin(phase(rate))) ** 9 * decay(n, 1.1)
    x = ring(tilt(n, r, 0, 900, 6000) * chat, [1850, 2720, 4100], [.03, .02, .012], [1, .8, .5])
    return fade(x * v * 1.6, 0.001, 0.1)


def whip(v, r):
    n = secs(0.36)
    at = secs(0.13)
    air = bp(tilt(n, r, -2), 500, 3000, 1) * curve(n, (0, 0), (0.12, 0.5), (0.131, 0.1), (0.15, 0))
    crack = np.zeros(n)
    crack[at:] = tilt(n - at, r, -1, 700, 8000) * (decay(n - at, 0.03) + 0.25 * decay(n - at, 0.14))
    return fade(air * 0.25 * v + crack * 0.30 * v, 0.002, 0.03)


# --- hands -------------------------------------------------------------------------------------------------------------

def clap(v, r, people=6, spread=0.009):
    """A handful of people clapping, everyone with other hands and not quite together. Stereo."""
    n = secs(0.26)
    out = np.zeros((2, n))
    for i in range(people):
        at = secs(abs(r.normal(0, spread)) + 0.001)
        f = r.uniform(820, 1900)
        m = n - at
        x = bp(r.standard_normal(m), f * 0.72, f * 1.5, 1) * (decay(m, r.uniform(0.035, 0.06)) + 0.10 * decay(m, 0.15))
        x += 0.35 * bp(r.standard_normal(m), 2100, 5200, 1) * decay(m, 0.022)
        p = (i + 0.5) / people + r.uniform(-.05, .05)
        g = r.uniform(0.6, 1.0)
        out[0, at:] += x * g * np.sqrt(1 - np.clip(p, 0, 1))
        out[1, at:] += x * g * np.sqrt(np.clip(p, 0, 1))
    return fade(saturate(out * v * 1.05 / np.sqrt(people / 4), 0.8), 0.0006, 0.04) * 0.6


def snap(v, r):
    n = secs(0.13)
    x = modes(n, np.array([1420, 2380, 3150]) * r.uniform(0.96, 1.04), [.05, .035, .02], [1, .7, .3], r)
    x += 0.8 * bp(r.standard_normal(n), 1200, 4200, 1) * decay(n, 0.018)
    pre = 0.12 * bp(r.standard_normal(n), 1000, 5000, 1) * curve(n, (0, 0), (.006, 1), (.009, 0))
    return fade(pre * v + np.concatenate([np.zeros(secs(.009)), x])[:n] * v * 0.45, 0.0005, 0.02)


def brush(v, r, sweep_=0.0):
    """Wire brush on a coated head: a soft tap, or with sweep_ > 0 a circular stroke of that many seconds."""
    if sweep_:
        n = secs(sweep_ * 1.25)
        env = curve(n, (0, 0), (sweep_ * .35, .7), (sweep_ * .7, 1), (sweep_, .35), (sweep_ * 1.24, 0))
        grain = np.clip(1 + 0.5 * lp(r.standard_normal(n), 300) / 0.12, 0.2, 2.5)
        return tilt(n, r, -2, 900, 6200) * env * grain * v * 0.085
    n = secs(0.17)
    out = np.zeros(n)
    for _ in range(7):  # the wires land one after the other
        at = secs(abs(r.normal(0.002, 0.004)))
        out[at:] += r.uniform(.4, 1) * tilt(n - at, r, -1.5, 700, 4200 + 4500 * v) * decay(n - at, 0.035 + 0.05 * v)
    head = modes(n, 178 * HEAD[:4], [.09, .07, .05, .05], [1, .6, .4, .3], r)
    return fade(out * 0.09 * v + head * 0.20 * v ** 1.3, 0.0008, 0.03)


# --- the post room -----------------------------------------------------------------------------------------------------

def carton(v, r, f=112.0, t60=0.12, slap=1.0):
    """A fist on a cardboard box: air inside, soft walls, and a papery slap on top."""
    n = secs(0.24)
    push = lp(r.standard_normal(n), 420 + 900 * v, 2) * decay(n, 0.030)
    walls = ring(push, f * np.array([1, 1.62, 2.35, 3.3, 4.7, 6.4]), t60 * np.array([1, .8, .6, .48, .36, .28]),
                 [1.2, 1.5, 2.0, 2.1, 1.6, 1.0])
    t = np.arange(n) / SR
    air = np.sin(phase(f * (1 + 0.5 * v * np.exp(-t / 0.012)))) * bump(n, 0.0012, t60)
    paper = bp(r.standard_normal(n), 900, 2300 + 2400 * v, 1) * (decay(n, 0.026) + 0.22 * decay(n, 0.09))
    out = 0.45 * air * v + 1.5 * walls * v ** 1.1 + 0.30 * slap * paper * v ** 1.4 + 0.30 * push * v
    return fade(saturate(out * 1.4, 1.1, 0.12), 0.0008, 0.04) * 0.6


def flap(v, r):
    """A cardboard flap slapped shut: flat, dry, the post room's own snare."""
    n = secs(0.17)
    out = np.zeros(n)
    for at, a in ((0, 0.45), (secs(0.006), 1.0), (secs(0.017), 0.35)):
        m = n - at
        x = bp(r.standard_normal(m), 420, 1700 + 2300 * v, 1) * decay(m, 0.045)
        out[at:] += a * (x + 0.8 * ring(x, [345, 610, 1130], [.05, .04, .03], [1, .9, .5]))
    return fade(saturate(out * v * 1.2, 1.0, 0.1), 0.0006, 0.03) * 0.55


def tape(length, r, start=420.0, end=1150.0, v=1.0, snap_=True):
    """Packing tape torn off the roll. It lets go in hundreds of tiny jumps, faster the faster you pull."""
    n = secs(length + 0.05)
    m = secs(length)
    rate = pad(np.geomspace(start, end, m), n) * (1 + 0.16 * lp(r.standard_normal(n), 60) / 0.05)
    run = np.cumsum(np.maximum(rate, 50)) / SR + np.interp(np.arange(n), np.arange(0, n + 40, 40), r.uniform(0, .45, n // 40 + 2))
    at = np.nonzero(np.diff(np.floor(np.maximum.accumulate(run))) > 0)[0]
    pulses = np.zeros(n)
    pulses[at] = np.exp(r.normal(0, 0.55, len(at))) * r.choice([-1, 1], len(at), p=[0.2, 0.8])
    hold = np.convolve(pulses, decay(secs(0.004), 0.004))[:n]
    body = ring(hold, [690, 1240, 2350, 3900], [.006, .005, .004, .003], [.8, 1.0, .9, .5]) + 0.30 * hold
    hiss = tilt(n, r, -1, 1300, 7500) * np.convolve(np.abs(pulses), decay(secs(.008), .01))[:n] * 0.10
    env = curve(n, (0, 0), (0.012, .75), (length * .5, .8), (length * .93, 1), (length, .9), (length + .012, 0))
    x = (body + hiss) * env
    if snap_:
        s = secs(length)
        x[s - 60:] += 0.9 * bp(r.standard_normal(n - s + 60), 700, 5000, 1) * decay(n - s + 60, 0.03)
    return fade(lp(x, 7800, 1), 0.003, 0.01) * v * 0.17


def stamp(v, r, f=128.0):
    """Rubber stamp: wood and rubber hit the desk together, and a moment later the rubber lets go of the paper."""
    n = secs(0.26)
    t = np.arange(n) / SR
    push = lp(r.standard_normal(n), 1100 + 900 * v, 2) * decay(n, 0.016)
    desk = ring(push, [f, f * 1.72, f * 2.7, f * 4.1, f * 6.6], [.10, .08, .06, .045, .03], [1.4, 1.8, 2.5, 2.4, 1.6])
    thud = np.sin(phase(f * 0.82 * (1 + 0.9 * np.exp(-t / 0.009)))) * bump(n, 0.0010, 0.12)
    handle = modes(n, [780, 1260, 2140], [.032, .022, .012], [1, .6, .25], r)
    peel = np.zeros(n)
    at = secs(0.092 + r.uniform(-.006, .006))
    peel[at:] = bp(r.standard_normal(n - at), 900, 3600, 1) * bump(n - at, 0.004, 0.022)
    out = 0.62 * thud * v + 1.75 * desk * v + 0.24 * handle * v ** 1.4 + 0.16 * push * v + 0.07 * peel * v
    return fade(saturate(out * 1.5, 1.2, 0.15), 0.0006, 0.04) * 0.62


def paper(length, r, v=1.0, lo=900, hi=6500, crackle=1.0, shape=None):
    """A sheet that slides or is turned: hiss made of many tiny creases."""
    n = secs(length)
    crease = np.zeros(n)
    count = int(length * 420 * crackle)
    crease[r.integers(0, n, count)] = np.exp(r.normal(-0.4, 0.8, count)) * r.choice([-1, 1], count)
    crease = np.convolve(crease, decay(secs(.003), .003))[:n]
    x = 0.55 * tilt(n, r, -2, lo, hi) * np.clip(1 + wander(n, r, 26, 0.7), 0.1, 3) + 1.1 * bp(crease, lo, hi, 1)
    env = shape(n) if shape else np.sin(np.pi * np.linspace(0, 1, n) ** 0.7) ** 1.3
    return fade(x * env, 0.004, 0.01) * v * 0.22


def key(v, r):
    """One key of an old typewriter: lever, type bar, platen."""
    n = secs(0.11)
    out = np.zeros(n)
    for at, a, fs in ((0, .3, [1900, 3100]), (secs(.013), 1, [640, 1350, 2480, 3900])):
        m = n - at
        out[at:] += a * (modes(m, np.array(fs) * r.uniform(.95, 1.05, len(fs)), r.uniform(.02, .045, len(fs)),
                               r.uniform(.4, 1, len(fs)), r) + .5 * bp(r.standard_normal(m), 900, 5500, 1) * decay(m, .010))
    return fade(out * v * 0.42, 0.0004, 0.02)


def tick(v, r, f=1.0):
    """Clockwork."""
    n = secs(0.06)
    x = modes(n, np.array([1530, 2810, 4270]) * f, [.022, .014, .009], [1, .55, .3], r)
    x += 0.3 * bp(r.standard_normal(n), 1500, 6500, 1) * decay(n, .004)
    return fade(x * v * 0.42, 0.0003, 0.01)


def boots(v, r, people=14, spread=0.012, paper_=0.0):
    """A small crowd puts its left foot down. Or its right one."""
    n = secs(0.20)
    out = np.zeros((2, n))
    for i in range(people):
        at = secs(abs(r.normal(0, spread)))
        f = r.uniform(105, 190)
        m = n - at
        t = np.arange(m) / SR
        x = np.sin(phase(f * (1 + .7 * np.exp(-t / .010)))) * bump(m, .001, r.uniform(.05, .08)) + .35 * bp(r.standard_normal(m), 300,
            r.uniform(1300, 2600), 1) * bump(m, .002, .035)
        if paper_:
            x += paper_ * bp(r.standard_normal(m), 1500, 6000, 1) * bump(m, .006, .09)
        side, g = r.uniform(.1, .9), r.uniform(.5, 1)
        out[0, at:] += x * g * np.sqrt(1 - side)
        out[1, at:] += x * g * np.sqrt(side)
    return fade(saturate(out * v * .45, 1.0, .1), .0008, .03) * .6


def heart(v, r, f=52.0):
    """Muffled double thump, felt more than heard."""
    return mix((0, bass_drum(v, r, f, 0.26, 0.6)), (0.17, bass_drum(v * 0.62, r, f * 0.92, 0.24, 0.5)))


# --- rounds of hits ----------------------------------------------------------------------------------------------------

class Pool:
    """Renders a few hits per loudness and hands them out in turn, like the layers of a sample library."""

    def __init__(self, fn, seed, takes=5, layers=6, **kw):
        self.fn, self.seed, self.takes, self.layers, self.kw = fn, seed, takes, layers, kw
        self.cache, self.last = {}, -1

    def __call__(self, v, r):
        layer = int(np.clip(np.ceil(v * self.layers), 1, self.layers))
        take = int(r.integers(self.takes - 1))
        take += take >= self.last
        self.last = take
        if (layer, take) not in self.cache:
            self.cache[layer, take] = self.fn(layer / self.layers, rng(self.seed, layer, take), **self.kw)
        return self.cache[layer, take] * (v * self.layers / layer) ** 0.8
