"""Pitched instruments: strings, mallets, brass, keys, voices.

Every function takes a frequency, a duration in seconds, a velocity (0..1), a random generator and a string of articulation
letters, and returns one mono note. Loudness is evened out over the register (`even`), so a melody never has holes;
velocity mainly changes the colour.
"""
import numpy as np
from scipy import fft

from .dsp import (SR, TAU, bp, bump, curve, db, decay, eq, fade, formants, hp, lowpass_gain, lp, modes, partials, phase,
                  punch, saturate, secs, sine, sweep, tilt, wander)


def even(x, v, level=-15.0, power=1.35):
    return x * db(level - punch(x, 0.05)) * v ** power


def semis(x):
    return 2.0 ** (np.asarray(x) / 12)


# --- plucked strings ---------------------------------------------------------------------------------------------------

# at: where the string is plucked, pickup: where it is heard (fractions of its length), bright: corner of the pluck for soft
# and hard notes, slope: fall of the partials, ring: seconds of the low partials, corner Hz above which it rings shorter, power
STRINGS = {
    "upright": dict(at=.22, bright=(700, 2300), slope=.70, ring=(1.6, 480, 1.05), stretch=9e-5, body=[(98, 2, 70), (205, 5, 110), (430, 6, 240),
        (800, 5, 600)],
                    click=(350, 1900, .14), attack=.003, drive=1.6, off=.09),
    "twang": dict(at=.115, pickup=.085, bright=(2300, 6000), slope=.62, ring=(3.4, 1500, .95), stretch=4e-5,
        body=[(420, 0, 900), (2700, 3, 2200)],
                  click=(1500, 5200, .16), attack=.0008, drive=1.1, off=.09, top=6800, bend=.0055),
    "nylon": dict(at=.27, bright=(1100, 3200), slope=.95, ring=(1.5, 900, 1.0), stretch=2e-5, body=[(190, 5, 90), (390, 4, 160),
        (1100, 0, 1500)],
                  click=(700, 2600, .10), attack=.0018, drive=0, off=.08, top=7000),
    "banjo": dict(at=.085, bright=(2400, 6500), slope=.60, ring=(.75, 1700, .9), stretch=3e-5, body=[(330, 3, 220), (640, 5, 380),
        (1700, 2, 1800), (3300, 0, 2000)],
                  click=(1400, 6000, .22), attack=.0006, drive=0, off=.05, top=9000),
    "clav": dict(at=.055, pickup=.16, bright=(1800, 6200), slope=.55, ring=(1.5, 1500, .9), stretch=6e-5, body=[(800, 2, 900), (2100, 3, 1700)],
                 click=(1100, 5000, .20), attack=.0006, drive=1.5, off=.028, top=7600),
    "harp": dict(at=.35, bright=(1500, 4200), slope=1.0, ring=(2.6, 1100, .9), stretch=1e-5, body=[(300, 3, 300), (900, 0, 1500)],
        click=(800, 3000, .05),
                 attack=.0015, drive=0, off=.5, top=9000),
}


def string(f, dur, v, r, art="", kind="nylon"):
    """Any plucked string of the table. 'm' damps it with the palm, 'g' is a dead note, '/' slides in from below, 'b' bends up into it."""
    s = STRINGS[kind]
    long, corner, power = s["ring"]
    long *= (220 / f) ** 0.35
    n = secs(min(dur, long * 1.1) + s["off"] + 0.02)
    t = np.arange(n) / SR
    bend = 1 + s.get("bend", .003) * v * np.exp(-t / .045)
    if "/" in art:
        bend = bend * semis(-2 * np.clip(1 - t / .06, 0, 1))
    if "b" in art:
        bend = bend * semis(-1.6 * (0.5 + 0.5 * np.cos(np.pi * np.clip((t - .03) / .14, 0, 1))))
    if "v" in art:
        bend = bend * semis(.22 * np.sin(TAU * 5.1 * t) * np.clip((t - .12) / .25, 0, 1))
    top = s["bright"][0] + (s["bright"][1] - s["bright"][0]) * v
    at, pickup = s["at"] * r.uniform(.94, 1.06), s.get("pickup")

    def amp(k, fr, tt):
        a = np.sin(np.pi * k * at) / k ** s["slope"] / (1 + (fr / top) ** 2.2)
        if pickup:
            a = a * np.sin(np.pi * k * pickup)
        a = a * (0.35 + formants(fr, s["body"])) * r.uniform(.8, 1.2, k.shape)
        t60 = .06 if "g" in art else .17 / (1 + (fr / 1300)) if "m" in art else long / (1 + (fr / corner) ** power)
        return a * 10 ** (-3 * tt / t60 - 3 * np.maximum(0, tt - dur) / (s["off"] * (0.5 + 0.5 / k)))

    x = partials(f * bend, n, amp, int(min(70, 9000 / f)), stretch=s["stretch"] * (f / 110) ** .8)
    x *= 1 - np.exp(-t / s["attack"])
    lo, hi, g = s["click"]
    x = x / np.abs(x).max() + g * v * bp(r.standard_normal(n), lo, hi, 1) * decay(n, .012)
    if s["drive"]:
        x = saturate(x * (.6 + .6 * v), s["drive"], .12)
    if s.get("top"):
        x = lp(x, s["top"], 2)
    return even(fade(x, 0, .012), v * (.45 if "g" in art else 1))


def bass(f, dur, v, r, art="", rubber=.75, tone=1.0):
    """Electric funk bass through an envelope filter: every note opens and closes like a mouth, which is what makes it rubbery
    and what a phone speaker can still play. 's' slap with the thumb, 'p' pop, 'g' dead note, '/' slide in, '\\' slide off."""
    slap, pop, dead = "s" in art, "p" in art, "g" in art
    hard = slap or pop
    n = secs((.075 if dead else min(dur, 2.4)) + .09)
    t = np.arange(n) / SR
    bend = 1 + (.010 if hard else .004) * v * np.exp(-t / .028)
    if "/" in art:
        bend = bend * semis(-2 * np.clip(1 - t / .065, 0, 1) ** 1.2)
    if "\\" in art:
        bend = bend * semis(-7 * np.clip((t - dur * .55) / max(.05, dur * .5), 0, 1) ** 1.6)
    at = .09 if pop else .14 if slap else .20 * r.uniform(.93, 1.07)
    top = (1700 + 3600 * v if slap else 2300 + 4200 * v if pop else 650 + 1500 * v) * tone
    peak = 300 + (520 + 1350 * v) * tone * (1.25 if hard else 1) * (1 + .15 * r.normal())

    def amp(k, fr, tt):
        a = np.sin(np.pi * k * at) * (.35 + np.abs(np.sin(np.pi * k * .13))) / k ** (.55 if hard else .85) / (1 + (fr / top) ** 2.3)
        a = a * r.uniform(.85, 1.15, k.shape)
        t60 = (.055 if dead else (1.5 if pop else 2.6) / (1 + (fr / 520) ** 1.05))
        a = a * 10 ** (-3 * tt / t60 - 3 * np.maximum(0, tt - dur) / (.075 * (.4 + .6 / k)))
        if rubber and not dead:
            fc = 230 + peak * np.minimum(1, tt / .011) * np.exp(-tt / (.10 + .05 * v))
            a = a * (1 - rubber + rubber * 1.25 * lowpass_gain(fr, fc, 2.6 + 1.4 * v))
        return a

    x = partials(f * bend, n, amp, int(min(64, 6500 / f)), stretch=5e-5)
    x *= 1 - np.exp(-t / (.0007 if hard else .0022))
    x /= np.abs(x).max()
    if hard:  # the string slaps against the frets
        clack = modes(n, np.array([1450, 2380, 3300, 4700]) * r.uniform(.96, 1.04), [.030, .022, .016, .010], [1, .8, .55, .3], r)
        x += (.20 if pop else .15) * v * (clack + .8 * bp(r.standard_normal(n), 1300, 5200, 1) * decay(n, .014))
    else:
        x += (.30 if dead else .07) * v * bp(r.standard_normal(n), 260, 1500, 1) * decay(n, .022)
    x = saturate(x * (.9 + .9 * v), 1.5, .28)
    x = eq(x, ("hp", 32), ("peak", 95, 1.5, .8), ("peak", 850, 3.5, .7), ("lp", 5200))
    return even(fade(x, .0005, .015), v * (.55 if dead else 1), power=1.1)


def moog(f, dur, v, r, art="", cut=180.0, env=1500.0, fall=.13, q=2.2, square=.5):
    """Two slightly detuned oscillators through a ladder filter: the bass of the night zone."""
    n = secs(dur + .07)
    t = np.arange(n) / SR
    bend = np.ones(n)
    if "/" in art:
        bend = semis(-3 * np.exp(-t / .022))
    if "\\" in art:
        bend = semis(-10 * np.clip((t - dur * .5) / max(.05, dur * .55), 0, 1) ** 1.5)

    def amp(k, fr, tt):
        wave = (1 + square * np.where(k % 2 == 1, 1.0, -.55)) / k
        fc = cut + env * (.25 + .75 * v) * np.minimum(1, tt / .006) * (np.exp(-tt / fall) * .9 + .1)
        gate = np.minimum(1, tt / .003) * 10 ** (-3 * np.maximum(0, tt - dur) / .05)
        return wave * lowpass_gain(fr, fc, q) * lowpass_gain(fr, fc * 1.2, .6) * gate * (.55 + .45 * np.exp(-tt / .25))

    x = sum(partials(f * bend * semis(c / 100), n, amp, int(min(70, 7000 / f)), r) for c in (-4.5, 4))
    x = x / np.abs(x).max() + .35 * np.sin(phase(f * bend)) * curve(n, (0, 0), (.006, 1), (dur, .8), (dur + .05, 0))
    return even(fade(saturate(x * 1.1, 1.4, .2), .001, .012), v, power=1.1)


# --- mallets -----------------------------------------------------------------------------------------------------------

# ratios of the modes, their ring at A4 in seconds, their strength for soft and hard strokes, how the ring shortens with pitch
MALLETS = {
    "glock": dict(k=[1, 1.0013, 2.756, 5.404, 8.933], t=[1.5, 1.2, .55, .22, .10], soft=[1, .25, .10, .03, .01], hard=[1, .25, .34, .15, .06],
        fall=.45,
                  click=(3200, 9000, .05, .005)),
    "xylo": dict(k=[1, 3.0, 6.2, 9.8], t=[.42, .16, .07, .04], soft=[1, .16, .04, .01], hard=[1, .46, .20, .08], fall=.55,
        click=(1100, 4200, .22, .010)),
    "marimba": dict(k=[1, 3.96, 9.4], t=[.85, .20, .06], soft=[1, .07, .01], hard=[1, .26, .08], fall=.75, click=(350, 1700, .13, .014)),
    "vibes": dict(k=[1, 1.0006, 4.0, 10.2], t=[4.2, 3.6, 1.1, .30], soft=[1, .3, .07, .01], hard=[1, .3, .26, .07], fall=.45,
        click=(900, 3600, .03, .008)),
    "box": dict(k=[1, 1.0022, 2.01, 3.03, 6.27, 11.4], t=[1.35, 1.1, .55, .4, .20, .08], soft=[1, .3, .10, .05, .12, .03],
        hard=[1, .3, .16, .08, .26, .08],
                fall=.5, click=(2200, 7500, .05, .006)),
    "toy": dict(k=[1, 1.004, 2.04, 3.12, 4.35, 6.3], t=[.85, .7, .45, .30, .2, .10], soft=[1, .3, .30, .14, .08, .05],
        hard=[1, .3, .55, .32, .22, .16],
                fall=.5, click=(900, 4500, .22, .012)),
    "tubular": dict(k=[.5, 1, 2, 3.0, 4.16, 5.43, 6.79], t=[2.2, 3.5, 4.5, 3.6, 2.4, 1.5, .9], soft=[.1, .5, 1, .6, .25, .1, .04],
        hard=[.12, .5, 1, .85, .6, .4, .2],
                    fall=.3, click=(900, 5000, .06, .008)),
}


def mallet(f, dur, v, r, art="", kind="glock"):
    """Struck bars. Real bars are not harmonic, hard strokes wake the upper modes, high bars ring shorter. 'd' damps the bar;
    on the vibraphone the pedal does so after every note, or the melody would blur."""
    m = MALLETS[kind]
    damp = .17 if kind == "vibes" else .05 if "d" in art else None
    ring = np.array(m["t"]) * (440 / f) ** m["fall"]
    n = secs(min(ring[0] * 1.1, dur + damp + .01 if damp else 9))
    soft, hard = np.array(m["soft"]), np.array(m["hard"])
    amps = (soft + (hard - soft) * v ** 1.3) * r.uniform(.86, 1.14, len(soft))
    x = modes(n, f * np.array(m["k"]), ring, amps, r) * (1 - np.exp(-np.arange(n) / SR / (.0004 + .0012 * (1 - v))))
    lo, hi, g, t = m["click"]
    x += g * (.3 + .7 * v) * bp(r.standard_normal(n), lo, hi, 1) * decay(n, t)
    if kind == "vibes":
        x *= 1 - .22 * (1 + np.sin(TAU * 4.6 * np.arange(n) / SR + r.uniform(0, TAU)))
    if damp:
        x *= curve(n, (0, 1), (dur, 1), (dur + damp, 0)) ** 1.5
    return even(fade(x, 0, .03), v)


# --- keys --------------------------------------------------------------------------------------------------------------

def rhodes(f, dur, v, r, art=""):
    """Electric piano: a tine swings past a pickup, and the harder it swings the more it barks."""
    ring = 3.4 * (220 / f) ** .4
    n = secs(min(ring, dur + .16))
    t = np.arange(n) / SR
    swing = np.sin(phase(f, n)) * decay(n, ring) * (.28 + .85 * v)
    near = .42 + r.normal(0, .02)
    y = 1 / (1 + ((swing - near) / .55) ** 2)
    y = np.gradient(y) * SR / f / 6
    bar = np.sin(phase(f * 7.07, n)) * decay(n, .16) * .055 * v ** 1.5 + np.sin(phase(f * 2.01, n)) * decay(n, .5) * .05
    thump = lp(r.standard_normal(n), 700) * decay(n, .025) * .12 * v
    x = (y - y.mean() + bar + thump) * (1 - np.exp(-t / .0018)) * curve(n, (0, 1), (dur, 1), (dur + .13, 0))
    return even(fade(lp(x, 5500), .0005, .01), v)


def piano(f, dur, v, r, art="", bolts=.8):
    """Old upright with screws and paper between the strings. bolts=0 gives a plain felt piano."""
    ring = (3.8 * (220 / f) ** .5) * (.35 if bolts else 1)
    n = secs(min(ring * 1.1, dur + .25))
    t = np.arange(n) / SR
    top = 900 + 3300 * v

    def amp(k, fr, tt):
        a = np.sin(np.pi * k * .125) / k ** .9 / (1 + (fr / top) ** 2) * r.uniform(.6, 1.3, k.shape)
        t60 = ring / (1 + (fr / 1800) ** .9)
        return a * (.75 * 10 ** (-3 * tt / (t60 * .45)) + .25 * 10 ** (-3 * tt / t60)) * 10 ** (-3 * np.maximum(0, tt - dur) / .18)

    b = 2.2e-4 * (f / 261) ** .9
    x = sum(partials(f * semis(c / 100), n, amp, int(min(40, 9000 / f)), r, stretch=b) for c in (-1.8, 1.6 + r.normal(0, .4)))
    x /= np.abs(x).max()
    if bolts:
        k = np.array([1.51, 2.78, 3.62, 5.17, 7.4, 9.6]) * (1 + r.normal(0, .02, 6))
        x += bolts * .55 * modes(n, f * k, np.array([.5, .55, .4, .3, .2, .12]) * (220 / f) ** .3,
            np.array([.5, 1, .8, .7, .4, .25]) * r.uniform(.4, 1, 6), r)
        buzzing = np.maximum(0, sine(f, n, 1)) ** 6
        x += bolts * .16 * v * tilt(n, r, -1, 1400, 6000) * buzzing * decay(n, .30)
    x += .16 * modes(n, [88, 157, 243, 610], [.10, .08, .06, .03], [1, .8, .6, .5], r) + .06 * lp(r.standard_normal(n), 2200) * decay(n, .02)
    return even(fade(x * (1 - np.exp(-t / .0012)), 0, .03), v)


def reeds(f, dur, v, r, art=""):
    """Small accordion: two reeds a few cents apart, a wooden box around them."""
    n = secs(dur + .06)

    def swell(tt):
        return np.minimum(1, tt / .022) * (.82 + .18 * np.exp(-tt / .08)) * np.clip(1 - (tt - dur) / .045, 0, 1)

    def amp(k, fr, tt):
        a = np.where(k % 2 == 1, 1.0, .62) / k ** .78 / (1 + (fr / (1900 + 1800 * v)) ** 2.4)
        return a * (.4 + formants(fr, [(480, 3, 300), (1250, 3, 600), (2700, 0, 1100)])) * swell(tt)

    x = sum(g * partials(f * semis(c / 100), n, amp, int(min(36, 8500 / f))) for c, g in ((0, 1), (9 + r.normal(0, 1), .6)))
    return even(fade(x, .002, .01), v)


# --- brass -------------------------------------------------------------------------------------------------------------

# bell: below this the bell keeps the sound in; soft/loud: corner of the spectrum when played softly and at full blast
BRASS = {
    "trumpet": dict(bell=1250, soft=1000, loud=3900, order=2.5, attack=.022, extra=[(1250, 0, 700), (2700, -4, 1300)], breath=.05),
    "trombone": dict(bell=620, soft=560, loud=2700, order=2.3, attack=.028, extra=[(600, 0, 400), (1550, -5, 900)], breath=.05),
    "horn": dict(bell=450, soft=420, loud=1500, order=2.7, attack=.040, extra=[(430, 0, 320), (900, -7, 600)], breath=.03),
    "tuba": dict(bell=280, soft=300, loud=1250, order=2.2, attack=.030, extra=[(260, 1, 200), (560, -3, 420)], breath=.05),
    "harmon": dict(bell=2300, soft=2300, loud=5200, order=2.4, attack=.020, extra=[(1600, 2, 500), (3100, 0, 1500)], breath=.09),
}


def brass(f, dur, v, r, art="", kind="trumpet"):
    """Lips, tube and bell. The louder the instant, the brighter: attack, swell and fall all follow from that one rule.

    'f' falls off at the end, 'd' rips upwards at the end, 'c' crescendo, 'z' sforzando then swell, 'w' plunger wah, 'v' vibrato,
    'q' growl, 'u' scoops up from far below.
    """
    b = BRASS[kind]
    tail = .30 if "f" in art else .16 if "d" in art else 0
    n = secs(dur + tail + .10)
    t = np.arange(n) / SR
    att = b["attack"] * (1.7 - .9 * v) * r.uniform(.85, 1.15)
    if "c" in art:
        level = curve(n, (0, 0), (.05, .28), (dur * .55, .45), (dur, 1), (dur + tail + .06, 0))
    elif "z" in art:
        level = curve(n, (0, 0), (att, .95), (.11, .34), (dur * .5, .5), (dur, 1.05), (dur + tail + .06, 0))
    else:
        level = curve(n, (0, 0), (att * .5, .35), (att, 1), (att + .05, .84), (max(dur, att + .06), .76), (max(dur, att + .06) + .055 + tail, 0))
    if dur > .45 and not set("cz") & set(art):  # a held note swells a little and lets go
        x = np.clip(t / dur, 0, 1)
        level *= 1 + .16 * np.sin(np.pi * x) - .20 * x ** 2
    if tail:
        level = np.where(t > dur, level * np.clip(1 - (t - dur) / (tail + .04), 0, 1) ** .5, level)
    level *= 1 + wander(n, r, 9, .05)
    scoop = (5.5 if "u" in art else .55) * r.uniform(.7, 1.2)
    cents = -scoop * np.exp(-t / (.045 if "u" in art else .014)) + wander(n, r, 5, .035)
    if "f" in art:
        cents = cents - 8 * np.clip((t - dur * .75) / (tail + dur * .25), 0, 1) ** 1.5
    if "d" in art:
        cents = cents + 5 * np.clip((t - dur * .8) / (tail + dur * .2), 0, 1) ** 1.4
    if "v" in art or dur > .55:
        cents = cents + .17 * np.sin(TAU * (5.2 + r.normal(0, .2)) * t + r.uniform(0, 6)) * np.clip((t - .28) / .3, 0, 1)
    mouth = curve(n, (0, .05), (min(.10, dur * .5), 1), (dur * .8, .85), (dur, .1)) if "w" in art else None
    ctrl = np.arange(0, n + 64, 64)
    lv = np.interp(ctrl, np.arange(n), level)[None, :]
    mo = None if mouth is None else np.interp(ctrl, np.arange(n), mouth)[None, :]

    def amp(k, fr, tt):
        fc = b["soft"] + (b["loud"] - b["soft"]) * np.clip(lv * v, 0, 1.2) ** 1.5
        a = k ** -.45 / (1 + (fr / fc) ** b["order"])
        x = fr / b["bell"]
        a = a * x / np.sqrt(1 + x * x) * (.7 + formants(fr, b["extra"]))
        if mo is not None:
            a = a * (.12 + 1.3 * formants(fr, [(480, 0, 260)]) * (1 - .6 * mo) + mo * (1.2 * formants(fr, [(1150, 2, 600)]) + .35))
        return a * lv ** .9

    x = partials(f * semis(cents), n, amp, int(min(48, 11000 / f)), r, alive=.10)
    if "q" in art:
        x *= 1 - .45 * (.5 + .5 * np.sin(phase(27 * (1 + wander(n, r, 6, .08)))))
    x /= np.abs(x).max()
    x += b["breath"] * v * bp(r.standard_normal(n), b["bell"] * .6, b["bell"] * 3.2, 1) * (decay(n, .05) + .10 * level)
    return even(fade(hp(saturate(x * (.4 + .5 * v), .8, .10), min(f * .55, 220)), .001, .015), v)


# --- voices and lines --------------------------------------------------------------------------------------------------

VOWELS = {"a": [(720, 0, 110), (1180, -4, 130), (2750, -14, 220), (3500, -18, 300)], "o": [(420, 0, 90), (800, -7, 110), (2600, -24, 220)],
          "u": [(320, 0, 80), (720, -14, 100), (2400, -32, 200)], "e": [(500, 0, 90), (1850, -8, 150), (2600, -13, 220)],
          "saw": [(700, -4, 2200), (2400, -8, 3500)], "dust": [(1500, -2, 900), (3400, -4, 1800)]}


def ensemble(f, dur, v, r, art="", vowel="a", width=22.0, attack=.18, release=.35, slope=1.0, breath=.02):
    """Many voices or bows on one note: every partial is a narrow band of noise, as wide as people are out of tune."""
    n = secs(dur + release)
    m = fft.next_fast_len(n + 2048, real=True)
    axis = fft.rfftfreq(m, 1 / SR)
    spec = np.zeros(len(axis), complex)
    step = axis[1]
    for k in range(1, int(min(60, 8000 / f)) + 1):
        c = k * f
        bw = max(c * (2 ** (width / 1200) - 1), .8)
        lo, hi = int((c - 4 * bw) / step), int((c + 4 * bw) / step) + 2
        w = np.exp(-.5 * ((axis[lo:hi] - c) / bw) ** 2)
        a = float(formants(np.array([c]), VOWELS[vowel])[0]) / k ** (slope * .5)
        noise = (r.standard_normal(hi - lo) + 1j * r.standard_normal(hi - lo)) * w / np.sqrt((w ** 2).sum())
        noise[int(round(c / step)) - lo] += 1.1 * np.exp(1j * r.uniform(0, TAU))
        spec[lo:hi] += a * noise
    x = fft.irfft(spec, m)[:n]
    x = x / x.std() + breath * 6 * bp(r.standard_normal(n), 1800, 5200, 1)
    env = curve(n, (0, 0), (min(attack, dur * .7), 1), (dur, .92), (dur + release, 0)) ** 1.3
    if "c" in art:
        env = env * curve(n, (0, .35), (dur, 1.0), (dur + release, 1.0))
    return even(fade(x * env, .004, .03), v)


def line(notes, glide=.05, scoop=.5, vibrato=(5.3, .22, .22), gap=.03):
    """One breath of a melody as two curves, pitch in semitones and level 0..1. notes: (start, dur, midi, velocity) in seconds.
    Nobody plays a flat line: high notes lean forward, short ones fall away, long ones swell and fade."""
    end = max(s + d for s, d, *_ in notes)
    n = secs(end + .12)
    t = np.arange(n) / SR
    pitch, level, vib = np.zeros(n), np.zeros(n), np.zeros(n)
    before, middle = notes[0][2] - scoop * 2, np.mean([m for _, _, m, _ in notes])
    for i, (s, d, m, v) in enumerate(notes):
        a = secs(s)
        b = secs(notes[i + 1][0]) if i + 1 < len(notes) else n
        u = t[a:b] - s
        far = min(1.0, abs(m - before) / 5 + .4)
        ease = .5 + .5 * np.cos(np.pi * np.clip(u / (glide * far), 0, 1))
        pitch[a:b] = m + (before - m) * ease - scoop * .5 * np.exp(-u / .03)
        vib[a:b] = np.clip((u - vibrato[2]) / .2, 0, 1)
        joined = i + 1 < len(notes) and notes[i + 1][0] - (s + d) < .02
        env = np.minimum(1, u / .022 + (.35 if i and notes[i - 1][0] + notes[i - 1][1] > s - .02 else 0))
        env = env * (np.clip((s + d - t[a:b]) / gap + .35, .35, 1) if joined else np.clip((s + d + .05 - t[a:b]) / .07, 0, 1))
        x = np.clip(u / d, 0, 1)
        shape = 1 + .20 * np.sin(np.pi * x) - .30 * x ** 2 if d > .45 else 1 - .28 * x
        lean = np.clip(1 + .016 * (m - middle), .85, 1.15)
        level[a:b] = env * v * lean * shape * (.84 + .16 * np.exp(-u / .10))
        before = m
    wave = np.sin(TAU * vibrato[0] * t)
    return pitch + vibrato[1] * vib * wave, lp(level * (1 + .07 * vib * wave), 40, 1)


def whistle(pitch, level, r):
    """Somebody whistling with hands in pockets: almost a sine, a little air, never perfectly steady."""
    n = len(pitch)
    f = 440 * semis(pitch - 69 + wander(n, r, 7, .06))
    ph = phase(f)
    air = lp(r.standard_normal(n), 130) / .09
    x = np.sin(ph) + .045 * np.sin(2 * ph) + .012 * np.sin(3 * ph) + .055 * air * np.sin(ph + 1) + .018 * bp(r.standard_normal(n), 1800, 7000, 1)
    return fade(x * level * (1 + wander(n, r, 6, .06)) * .22, .004, .02)


def bowed(pitch, level, r):
    """A bowed saw blade: a ghost that means well. It takes its time to appear and to leave."""
    n = len(pitch)
    bow = np.hanning(secs(.40))
    level = np.convolve(level, bow / bow.sum(), "same")
    f = 440 * semis(pitch - 69 + wander(n, r, 4, .10))
    ph = phase(f)
    x = np.sin(ph) + .10 * np.sin(2 * ph + 1) + .05 * np.sin(3 * ph) + .02 * np.sin(4.2 * ph)
    x += .035 * bp(r.standard_normal(n), 1500, 5000, 1)
    return fade(x * level * (1 + wander(n, r, 3, .12)) * .25, .03, .10)


def slide_bone(pitch, level, r, kind="trombone"):
    """Trombone line with a real slide between the notes."""
    n = len(pitch)
    b = BRASS[kind]
    lv = np.interp(np.arange(0, n + 64, 64), np.arange(n), level)[None, :]

    def amp(k, fr, tt):
        fc = b["soft"] + (b["loud"] - b["soft"]) * np.clip(lv, 0, 1.2) ** 1.5
        x = fr / b["bell"]
        return k ** -.45 / (1 + (fr / fc) ** b["order"]) * x / np.sqrt(1 + x * x) * (.7 + formants(fr, b["extra"])) * lv

    x = partials(440 * semis(pitch - 69 + wander(n, r, 5, .05)), n, amp, 36, r, alive=.10)
    x += b["breath"] * .06 * np.abs(x).max() * bp(r.standard_normal(n), 400, 2500, 1) * level
    return fade(hp(saturate(x / max(1e-6, np.abs(x).max()) * .8, .8, .1), 70) * .3, .002, .02)


def flute(pitch, level, r):
    n = len(pitch)
    f = 440 * semis(pitch - 69)
    ph = phase(f)
    soft = 1 + .10 * np.sin(TAU * 5.0 * np.arange(n) / SR)
    x = np.sin(ph) + .38 * level * np.sin(2 * ph + .7) + .14 * level ** 2 * np.sin(3 * ph) + .04 * np.sin(4 * ph)
    air = bp(r.standard_normal(n), 900, 5200, 1)
    chiff = np.maximum(0, np.gradient(level)) * SR / 60
    return fade(x * level * soft * .22 + air * (.022 * level + .05 * np.clip(chiff, 0, 1)), .004, .02)


def beeper(f, dur, v, r, art=""):
    """The thing that says a vehicle is reversing."""
    n = secs(dur + .01)
    x = partials(f, n, lambda k, fr, tt: np.where(k % 2 == 1, 1.0, .12) / k * lowpass_gain(fr, 3200, .8), 9)
    x = saturate(x * curve(n, (0, 0), (.004, 1), (dur, .92), (dur + .008, 0)), 1.2, .2)
    return even(x, v)


def organ(f, dur, v, r, art="", bars=(.8, 1, .9, .75, .3, .5, .25, .35)):
    """Theatre organ with far too much tremulant."""
    n = secs(dur + .09)
    t = np.arange(n) / SR
    trem = np.sin(TAU * 6.1 * t + r.uniform(0, TAU))
    bend = 1 + .0035 * trem
    x = sum(g * np.sin(phase(f * k * bend) + r.uniform(0, TAU)) for k, g in zip((.5, 1, 2, 3, 4, 5, 6, 8), bars) if f * k < 7000)
    x += .05 * bp(r.standard_normal(n), 1500, 5000, 1) * decay(n, .02)
    return even(fade(saturate(x * .3, 1.0, .1) * (1 + .14 * trem) * curve(n, (0, 0), (.014, 1), (dur, 1), (dur + .08, 0)), .002, .01), v)


# --- noise that sings --------------------------------------------------------------------------------------------------

def riser(length, r, lo=300.0, hi=5200.0, v=1.0):
    """Air that rushes upwards into the next bar."""
    n = secs(length)
    u = np.linspace(0, 1, n)
    x = sweep(tilt(n, r, -1, 200, 9000), lo * (hi / lo) ** u ** 1.2, 1.6, "bp")
    whistle_ = np.sin(phase(lo * 1.5 * (hi / lo * .35) ** u ** 1.3)) * .10
    return fade((x * .5 + whistle_) * u ** 1.8 * v * .5, .01, .012)


def scratch(v, r, vowel=.5, up=True, length=.085):
    """Damped guitar strings through a wah pedal: 'wacka'."""
    n = secs(length + .03)
    x = sum(partials(f, n, lambda k, fr, tt: np.sin(np.pi * k * .1) / k ** .4 * 10 ** (-3 * tt / .06), 24, r) for f in (147, 196, 247, 330))
    x = x / np.abs(x).max() + .7 * bp(r.standard_normal(n), 700, 5000, 1) * decay(n, length)
    a, b = 520 + 700 * vowel, 900 + 1500 * vowel
    x = sweep(x, np.linspace(a if up else b, b if up else a, n), 4.5, "bp")
    return even(fade(x * bump(n, .002, length * 1.4), .0008, .015), v)


# --- anticipation ------------------------------------------------------------------------------------------------------

def lead(fn, options):
    """How long before the beat a player has to start so that the note is heard on the beat (seconds)."""
    if fn is brass:
        return {"trumpet": .013, "trombone": .016, "horn": .025, "tuba": .023, "harmon": .011}[options.get("kind", "trumpet")]
    if fn is ensemble:
        return min(.06, .6 * options.get("attack", .18))
    return {reeds: .010, organ: .008, whistle: .014, slide_bone: .016, flute: .014, bowed: .030}.get(fn, 0.0)
