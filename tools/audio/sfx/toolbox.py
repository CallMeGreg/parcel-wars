"""What the effects have in common: the register of all effects and a few small sound makers."""
from dataclasses import dataclass
from typing import Callable

import numpy as np
from scipy import fft, signal

from synth.dsp import SR, TAU, bp, bump, curve, fade, formants, hp, lp, modes, partials, phase, punch, rng, saturate, secs, space, sweep, tilt

ROLES = {"huge": -1.0, "big": -2.0, "medium": -4.0, "small": -8.0, "tiny": -12.0}  # peak of the file in dBFS
EFFECTS = {}


@dataclass
class Effect:
    make: Callable        # (random generator, number of the variant) -> mono sound
    takes: int = 1        # variants
    role: str = "medium"  # peak level of the file
    level: float = -18.0  # how loud its loudest moment should be when played over the music (K-weighted dB)
    most: int = 3         # may sound at once
    pitch: float = 0.04   # random pitch spread
    loop: bool = False


def effect(name, takes=1, **kw):
    def register(fn):
        EFFECTS[name] = Effect(fn, takes, **kw)
        return fn
    return register


# --- small sound makers ------------------------------------------------------------------------------------------------

def bubble(length, start, end, bend=.009, t60=.08, attack=.0008, second=.16):
    """A drop, a cork, a hop: a damped tone that slides from one pitch to another while it dies."""
    n = secs(length)
    t = np.arange(n) / SR
    ph = phase(end + (start - end) * np.exp(-t / bend))
    return (np.sin(ph) + second * np.sin(2 * ph + .4)) * bump(n, attack, t60)


def glass(f, r, t60=.5, v=.8, length=None):
    n = secs(length or t60 * 1.1)
    x = modes(n, f * np.array([1, 1.0017, 2.32, 4.25, 6.63]), t60 * np.array([1, .9, .5, .25, .12]), np.array([1, .3, .30, .16 * v, .08 * v]), r)
    return fade(x, .0012, .02) * v


def thump(f, length, drop=1.2, speed=.014, t60=None, knock=.0):
    """A low hit with a falling pitch; `knock` adds the part a phone can play."""
    n = secs(length)
    t = np.arange(n) / SR
    ph = phase(f * (1 + drop * np.exp(-t / speed)))
    return (np.sin(ph) + knock * np.sin(2 * ph + .5) + knock * .7 * np.sin(3.1 * ph)) * bump(n, .001, t60 or length * .8)


def puff(length, lo, hi, r, t60=None, attack=.001, order=1):
    n = secs(length)
    return bp(r.standard_normal(n), lo, hi, order) * bump(n, attack, t60 or length * .7)


def whoosh(length, r, path, q=1.4, shape=None, slope=-2):
    """Air rushing past: noise through a resonance that follows the (seconds, Hz) points of `path`."""
    n = secs(length)
    x = sweep(tilt(n, r, slope, 120, 9000), curve(n, *path, log=True), q, "bp")
    env = np.sin(np.pi * np.linspace(0, 1, n) ** .8) ** 1.5 if shape is None else curve(n, *shape)
    return x * env


def debris(length, r, count, make, early=1.6, level=(1.0, .15)):
    """`count` small sounds scattered over the length, denser and louder at the start. make(velocity) -> sound."""
    n = secs(length)
    out = np.zeros(n)
    for _ in range(count):
        u = r.uniform() ** early
        x = make(float(np.clip((level[0] + (level[1] - level[0]) * u) * r.uniform(.5, 1), .05, 1)))
        at = secs(u * length * .88)
        m = min(n - at, len(x))
        out[at:at + m] += x[:m]
    return out


def throat(f, level, r, tract, bright=3200, slope=.35, count=40, rough=0.0, rate=70.0, breath=.05):
    """Anything with a buzzing source and a mouth: geese, horns, machines that roar. f and level are curves."""
    n = len(f)
    grid = np.interp(np.arange(0, n + 64, 64), np.arange(n), level)[None, :]
    x = partials(f, n, lambda k, fr, tt: k ** -slope / (1 + (fr / (bright * (.45 + .55 * grid))) ** 3) * (.10 + formants(fr, tract)) * grid,
        count, r, alive=.12)
    if rough:
        wob = np.sin(phase(rate * (1 + .25 * lp(r.standard_normal(n), 25) / .04))) + .8 * lp(r.standard_normal(n), rate * 1.5) / .06
        x *= np.clip(1 - rough * (.5 + .5 * wob), 0, 1.6)
    x /= max(1e-9, np.abs(x).max())
    return x + breath * bp(r.standard_normal(n), 900, 5200, 1) * level


def loop_noise(n, r, slope=-3.0, lo=60, hi=9000):
    """Noise that repeats seamlessly after n samples."""
    f = np.maximum(fft.rfftfreq(n, 1 / SR), 1.0)
    s = np.exp(1j * r.uniform(0, TAU, len(f))) * (f / 1000) ** (slope / 6.0206) / np.sqrt(1 + (lo / f) ** 6) / np.sqrt(1 + (f / hi) ** 6)
    x = fft.irfft(s, n)
    return x / x.std()


def loop_filter(x, fn):
    """Filter a loop without a seam."""
    return fn(np.concatenate([x, x, x]))[len(x):2 * len(x)]


def rotor(n, r, rates, hum=2200.0, blades=(.5, 9)):
    """Propellers. rates in turns per loop, so that the sound closes."""
    t = np.arange(n) / n
    out = np.zeros(n)
    for turns in rates:
        ph = TAU * turns * t + r.uniform(0, TAU)
        for k in range(1, 16):
            f = turns * k * SR / n
            out += np.sin(k * ph + r.uniform(0, TAU)) / k ** .7 / (1 + (f / hum) ** 2.5) * (.4 + 1.2 * np.exp(-((f - 900) / 600) ** 2))
    return out / np.abs(out).max()


def finish(e, x):
    """What every effect goes through before it is written: no DC, no silence at the end, soft edges, the peak of its role."""
    if e.loop:
        x = loop_filter(x, lambda y: hp(y, 40, 2))
    else:
        x = hp(np.concatenate([x, np.zeros(secs(.02))]), 36, 2)
        loud = np.nonzero(np.abs(x) > np.abs(x).max() * 10 ** (-43 / 20))[0]
        x = fade(x[:min(len(x), loud[-1] + secs(.012))], .0004, .025 if len(x) > secs(.2) else .005)
    return x * (10 ** (ROLES[e.role] / 20) / np.abs(x).max())


def render(name):
    """All variants of an effect, equally loud, and the gain in dB that puts them at their place over the music."""
    e = EFFECTS[name]
    takes = [finish(e, e.make(rng("sfx", name, i), i)) for i in range(e.takes)]
    loud = [punch(x) for x in takes]
    even = min(loud)
    return [x * 10 ** ((even - p) / 20) for x, p in zip(takes, loud)], e.level - even


def glue(x, wet=.12, t60=.28, name="toy", drive=0.0):
    """A little air and a little squeeze around a finished effect, so that its parts belong together."""
    if drive:
        x = saturate(x / max(1e-9, np.abs(x).max()), drive, .08) / drive
    ir = space(name, t60, .55, 0, .6, .7).mean(0)
    y = signal.fftconvolve(x, ir)[:len(x) + secs(t60 * .7)]
    y *= wet * x.std() * np.sqrt(len(x)) / max(1e-9, y.std() * np.sqrt(len(y)))
    y[:len(x)] += x
    return y
