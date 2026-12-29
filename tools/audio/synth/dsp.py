"""A small DSP library: everything the instruments, the effects and the mixer are made of.

Mono sounds are arrays of shape (n,), stereo sounds are (2, n). Nothing here is random without a named seed.
"""
import re
import struct
import zlib
from functools import lru_cache

import numpy as np
import soundfile as sf
from scipy import fft, signal
from scipy.ndimage import minimum_filter1d, uniform_filter1d

SR = 44100
TAU = 2 * np.pi
CTRL = 64  # samples between two points of a control curve


# --- numbers -----------------------------------------------------------------------------------------------------------

def rng(*key):
    """A random generator that depends only on its name, never on what was rendered before."""
    return np.random.default_rng(zlib.crc32("/".join(map(str, key)).encode()))


def secs(t):
    return int(round(t * SR))


def db(x):
    return 10.0 ** (x / 20.0)


def to_db(x):
    return 20 * np.log10(np.maximum(np.abs(x), 1e-9))


NAMES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


@lru_cache(None)
def midi(name):
    """'F#4' or 'Bb2' -> MIDI number."""
    m = re.fullmatch(r"([A-G])([#b]*)(-?\d)", name)
    if not m:
        raise ValueError(f"not a note: {name!r}")
    return NAMES[m[1]] + m[2].count("#") - m[2].count("b") + 12 * (int(m[3]) + 1)


def hz(note):
    """MIDI number or note name -> frequency."""
    return 440.0 * 2 ** (((midi(note) if isinstance(note, str) else note) - 69) / 12)


# --- envelopes ---------------------------------------------------------------------------------------------------------

def decay(n, t60):
    """Exponential decay that has fallen by 60 dB after t60 seconds."""
    return np.exp(-6.9078 / (t60 * SR) * np.arange(n))


def curve(n, *points, log=False):
    """Break points (seconds, value) joined by straight lines, or by exponentials with log=True."""
    t, v = np.array(points, float).T
    x = np.arange(n) / SR
    return np.exp(np.interp(x, t, np.log(np.maximum(v, 1e-6)))) if log else np.interp(x, t, v)


def bump(n, attack, t60):
    """Soft attack (raised cosine), then exponential decay."""
    e = decay(n, t60)
    a = min(n, max(2, secs(attack)))
    e[:a] *= 0.5 - 0.5 * np.cos(np.pi * np.arange(a) / a)
    return e


def fade(x, start=0.002, end=0.004):
    """Raised-cosine fades at both ends."""
    x = np.array(x, float)
    for t, flip in ((start, False), (end, True)):
        m = min(x.shape[-1], secs(t))
        if m > 1:
            w = 0.5 - 0.5 * np.cos(np.pi * np.arange(m) / m)
            if flip:
                x[..., -m:] *= w[::-1]
            else:
                x[..., :m] *= w
    return x


def pad(x, n):
    """Cut or zero-pad to n samples."""
    if x.shape[-1] >= n:
        return x[..., :n]
    return np.concatenate([x, np.zeros(x.shape[:-1] + (n - x.shape[-1],))], axis=-1)


def mix(*parts):
    """Sum of sounds that start at given times: mix((0, a), (0.1, b))."""
    parts = [(secs(t), np.asarray(x)) for t, x in parts]
    n = max(s + x.shape[-1] for s, x in parts)
    out = np.zeros((2, n) if any(x.ndim == 2 for _, x in parts) else n)
    for s, x in parts:
        out[..., s:s + x.shape[-1]] += x
    return out


def norm(x, peak=1.0):
    return x * (peak / max(1e-9, np.abs(x).max()))


# --- noise and oscillators ---------------------------------------------------------------------------------------------

def tilt(n, r, slope=-3.0, lo=30, hi=16000):
    """Noise whose spectrum falls by `slope` dB per octave between lo and hi (unit RMS)."""
    m = fft.next_fast_len(max(n, 64), real=True)
    f = np.maximum(fft.rfftfreq(m, 1 / SR), 1.0)
    s = fft.rfft(r.standard_normal(m)) * (f / 1000) ** (slope / 6.0206)
    s *= 1 / np.sqrt(1 + (lo / f) ** 6) / np.sqrt(1 + (f / hi) ** 6)
    x = fft.irfft(s, m)[:n]
    return x / max(1e-9, x.std())


def phase(f, n=None, start=0.0):
    """Running phase in radians of a frequency given as a number or as a curve."""
    if np.isscalar(f):
        return start + TAU * f / SR * np.arange(n)
    return start + TAU / SR * np.concatenate([[0.0], np.cumsum(f[:-1])])


def sine(f, n=None, start=0.0):
    return np.sin(phase(f, n, start))


def wander(n, r, rate=3.0, depth=1.0):
    """Slow smooth random movement with roughly +-depth."""
    k = int(n / SR * rate) + 5
    pts = signal.savgol_filter(r.standard_normal(k) * 0.7, 3, 1)
    return depth * np.interp(np.arange(n) / SR * rate + r.uniform(0, 1), np.arange(k), pts)


def partials(f0, n, amp, count, r=None, stretch=0.0, ratios=None, max_hz=15000, alive=0.0):
    """Additive engine behind strings, brass, voices and synths.

    f0      fundamental in Hz, number or curve of n samples
    amp     function (k, f, t) -> amplitude; k has shape (count, 1), f is the frequency of every partial at every control
            point, t the control times in seconds. Must return something that broadcasts to f.
    stretch inharmonicity of a stiff string; ratios replaces the harmonic series altogether
    alive   how much every partial wavers by itself, as it does in anything that is blown
    """
    f0 = np.full(n, float(f0)) if np.isscalar(f0) else pad(np.asarray(f0, float), n)
    grid = np.arange(0, n + CTRL, CTRL)
    t = (grid / SR)[None, :]
    k = np.arange(1, count + 1, dtype=float)
    ratio = k * np.sqrt(1 + stretch * k * k) if ratios is None else np.asarray(ratios, float)
    keep = ratio * f0.min() < max_hz
    k, ratio = k[keep], ratio[keep]
    f = ratio[:, None] * f0[np.minimum(grid, n - 1)][None, :]
    a = np.broadcast_to(amp(k[:, None], f, t), f.shape) / np.sqrt(1 + (f / max_hz) ** 12)
    ph = phase(f0)
    start = r.uniform(0, TAU, len(k)) if r is not None else np.zeros(len(k))
    if alive:
        beat = np.arange(0, n + SR // 8, SR // 14)
        a = a * np.stack([1 + alive * np.interp(grid, beat, w) for w in r.standard_normal((len(k), len(beat)))])
    out = np.zeros(n)
    x = np.arange(n)
    loud = np.abs(a).max() * 1e-4
    for i in range(len(k)):
        live = np.nonzero(np.abs(a[i]) > loud)[0]
        if len(live) == 0:
            continue
        m = min(n, (live[-1] + 2) * CTRL)
        out[:m] += np.interp(x[:m], grid, a[i]) * np.sin(ratio[i] * ph[:m] + start[i])
    return out


def modes(n, freqs, t60s, amps, r=None, phases=None, bend=None):
    """Struck object: a sum of decaying sines. `bend` multiplies all frequencies over time."""
    out = np.zeros(n)
    ph = phase(np.ones(n) if bend is None else pad(np.asarray(bend, float), n))
    if phases is None:
        phases = r.uniform(0, TAU, len(freqs)) if r is not None else np.zeros(len(freqs))
    for f, t, a, p in zip(freqs, t60s, amps, phases):
        if 20 < f < 18000 and a != 0:
            m = min(n, secs(t * 1.35) + 8)
            out[:m] += a * decay(m, t) * np.sin(f * ph[:m] + p)
    return out


def ring(x, freqs, t60s, gains):
    """Excite resonances with a sound (used for boxes, wood, metal, speaking tubes)."""
    out = np.zeros(len(x))
    for f, t, g in zip(freqs, t60s, gains):
        rad = np.exp(-6.9078 / (t * SR))
        out += g * signal.lfilter([(1 - rad) * 2, 0, -(1 - rad) * 2], [1, -2 * rad * np.cos(TAU * f / SR), rad * rad], x)
    return out


# --- filters -----------------------------------------------------------------------------------------------------------

@lru_cache(None)
def _butter(order, f, kind):
    return signal.butter(order, f, kind, fs=SR, output="sos")


def lp(x, f, order=2):
    return signal.sosfilt(_butter(order, f, "low"), x)


def hp(x, f, order=2):
    return signal.sosfilt(_butter(order, f, "high"), x)


def bp(x, lo, hi, order=2):
    return signal.sosfilt(_butter(order, (lo, hi), "band"), x)


def _rbj(kind, f, gain=0.0, q=0.707):
    a, w = 10 ** (gain / 40), TAU * f / SR
    c, al = np.cos(w), np.sin(w) / (2 * q)
    if kind == "peak":
        b, d = [1 + al * a, -2 * c, 1 - al * a], [1 + al / a, -2 * c, 1 - al / a]
    elif kind == "low":
        s = 2 * np.sqrt(a) * al
        b = [a * (a + 1 - (a - 1) * c + s), 2 * a * (a - 1 - (a + 1) * c), a * (a + 1 - (a - 1) * c - s)]
        d = [a + 1 + (a - 1) * c + s, -2 * (a - 1 + (a + 1) * c), a + 1 + (a - 1) * c - s]
    elif kind == "high":
        s = 2 * np.sqrt(a) * al
        b = [a * (a + 1 + (a - 1) * c + s), -2 * a * (a - 1 + (a + 1) * c), a * (a + 1 + (a - 1) * c - s)]
        d = [a + 1 - (a - 1) * c + s, 2 * (a - 1 - (a + 1) * c), a + 1 - (a - 1) * c - s]
    elif kind == "lp":
        b, d = [(1 - c) / 2, 1 - c, (1 - c) / 2], [1 + al, -2 * c, 1 - al]
    elif kind == "hp":
        b, d = [(1 + c) / 2, -1 - c, (1 + c) / 2], [1 + al, -2 * c, 1 - al]
    elif kind == "bp":
        b, d = [al, 0, -al], [1 + al, -2 * c, 1 - al]
    else:
        raise ValueError(kind)
    return np.array(b) / d[0], np.array(d) / d[0]


def eq(x, *bands):
    """Equaliser: ('peak', Hz, dB, Q), ('low', Hz, dB), ('high', Hz, dB), ('hp', Hz), ('lp', Hz)."""
    for kind, f, *rest in bands:
        if kind == "hp":
            x = hp(x, f, *rest)
        elif kind == "lp":
            x = lp(x, f, *rest)
        else:
            x = signal.lfilter(*_rbj(kind, f, *rest), x)
    return x


def sweep(x, fc, q=1.0, kind="lp", block=32):
    """Resonant filter whose cut-off follows a curve."""
    fc = np.broadcast_to(fc, x.shape)
    out, zi = np.empty_like(x), np.zeros(2)
    for i in range(0, len(x), block):
        b, a = _rbj(kind, float(np.clip(fc[min(i + block // 2, len(x) - 1)], 20, 18000)), 0, q)
        out[i:i + block], zi = signal.lfilter(b, a, x[i:i + block], zi=zi)
    return out


def formants(f, peaks):
    """Magnitude of a bank of resonances (Hz, dB, bandwidth Hz) at the frequencies f; for additive voices."""
    out = np.zeros_like(f, dtype=float)
    for fc, g, bw in peaks:
        out += db(g) / np.sqrt(1 + ((f - fc) / (bw / 2)) ** 2)
    return out


def lowpass_gain(f, fc, q=0.7):
    """Magnitude of a resonant two-pole low-pass, to filter partials without a filter."""
    x = f / fc
    return 1 / np.sqrt((1 - x * x) ** 2 + (x / q) ** 2)


# --- colour ------------------------------------------------------------------------------------------------------------

def saturate(x, drive=1.0, bias=0.0, over=4):
    """Warm soft clipping, oversampled. Small signals pass unchanged; bias adds even harmonics."""
    if drive <= 0:
        return x
    u = signal.resample_poly(x, over, 1, axis=-1) if over > 1 else x
    y = (np.tanh(drive * u + bias) - np.tanh(bias)) / (drive * (1 - np.tanh(bias) ** 2))
    return signal.resample_poly(y, 1, over, axis=-1)[..., :x.shape[-1]] if over > 1 else y


# --- dynamics ----------------------------------------------------------------------------------------------------------

def _follow(level, up, down):
    """One-pole follower on control points with separate attack and release."""
    out, y = np.empty(len(level)), float(level[0])
    for i, v in enumerate(level.tolist()):
        y += (v - y) * (up if v > y else down)
        out[i] = y
    return out


def compress(x, threshold=-18.0, ratio=3.0, attack=0.01, release=0.12, knee=6.0, key=None):
    """Feed-forward compressor; `key` lets another sound do the ducking."""
    k = np.atleast_2d(x if key is None else key)
    hop = 32
    m = int(np.ceil(k.shape[-1] / hop))
    power = pad((k ** 2).mean(0), m * hop).reshape(m, hop).mean(1)
    level = 10 * np.log10(np.maximum(uniform_filter1d(power, 5), 1e-10)) + 3
    over = level - threshold
    red = np.where(over <= -knee / 2, 0, np.where(over >= knee / 2, over, (over + knee / 2) ** 2 / (2 * knee)))
    red = _follow(red * (1 - 1 / ratio), 1 - np.exp(-hop / SR / attack), 1 - np.exp(-hop / SR / release))
    return x * db(-np.interp(np.arange(x.shape[-1]), np.arange(m) * hop + hop / 2, red))


def true_peaks(x):
    """Per-sample true peak (4x oversampled) over all channels."""
    x = np.atleast_2d(x)
    u = np.abs(signal.resample_poly(x, 4, 1, axis=-1)).max(0)
    return np.maximum(pad(u, x.shape[-1] * 4).reshape(-1, 4).max(1), np.abs(x).max(0))


def true_peak_db(x):
    return float(to_db(true_peaks(x).max()))


def limiter_gain(x, ceiling=-1.5, look=0.003, release=0.09):
    """Gain curve of a look-ahead true-peak limiter."""
    need = np.minimum(1.0, db(ceiling) / np.maximum(true_peaks(x), 1e-9))
    size = secs(look)
    g = minimum_filter1d(need, 2 * size + 1)
    hop = 16
    m = int(np.ceil(len(g) / hop))
    low = np.minimum.reduceat(g, np.arange(0, len(g), hop))
    up, y, out = 1 - np.exp(-hop / SR / release), 1.0, np.empty(m)
    for i, v in enumerate(low.tolist()):
        y = min(v, y + (1 - y) * up)
        out[i] = y
    held = np.minimum(np.interp(np.arange(len(g)), np.arange(m) * hop + hop / 2, out), g)
    return np.minimum(uniform_filter1d(uniform_filter1d(held, size), size // 2 + 1), 1.0)


# --- space -------------------------------------------------------------------------------------------------------------

@lru_cache(None)
def space(name, t60=1.2, dark=0.5, pre=0.0, size=1.0, early=0.5, low_cut=180.0, build=0.0):
    """Synthetic stereo impulse response.

    t60    decay at 500 Hz in seconds; `dark` 0..1 shortens the highs
    size   spacing of the early reflections; `early` their level against the tail
    build  seconds the tail needs to grow (large halls)
    """
    r = rng("space", name)
    n = secs(pre + t60 * 1.15 + 0.05)
    tail = np.zeros((2, n))
    edges = [60, 180, 360, 720, 1440, 2880, 5760, 11520, 18000]
    for lo, hi in zip(edges, edges[1:]):
        mid = np.sqrt(lo * hi)
        t = t60 * (1.12 if mid < 300 else 1.0) / (1 + dark * (mid / 2600) ** 0.9)
        x = signal.sosfiltfilt(_butter(2, (lo, hi), "band"), r.standard_normal((2, n + 400)))[:, 200:200 + n]
        tail += x * decay(n, t) * (1 - 0.25 * dark) ** max(0, np.log2(mid / 700))
    if build > 0:
        a = secs(build)
        tail[:, :a] *= np.linspace(0, 1, a) ** 1.5
    first = np.zeros((2, n))
    for i in range(14):
        at = secs((0.0035 + 0.0055 * i ** 1.25 * r.uniform(0.75, 1.25)) * size)
        if at < n - 40:
            g, p = 0.85 ** i * r.choice([-1, 1]), r.uniform(0.1, 0.9)
            first[0, at] += g * np.sqrt(1 - p)
            first[1, at + r.integers(0, 18)] += g * np.sqrt(p)
    first = lp(first, 7000 - 3500 * dark, 1)
    tail /= np.sqrt((tail ** 2).sum() / 2)
    first /= np.sqrt((first ** 2).sum() / 2)
    ir = tail * np.sqrt(1 - early ** 2) + first * early
    ir = hp(np.concatenate([np.zeros((2, secs(pre))), ir], axis=1)[:, :n], low_cut)
    return fade(ir, 0, 0.03)


@lru_cache(None)
def spring(name="spring", t60=1.6, chirp=0.016, gap=0.041):
    """Spring reverb: every echo is smeared into a falling chirp, which gives the wet 'drip' of surf guitars."""
    r = rng("space", name)
    n = secs(t60 * 1.1)
    m = fft.next_fast_len(n * 2, real=True)
    f = fft.rfftfreq(m, 1 / SR)
    out = np.zeros((2, n))
    for ch in range(2):
        for s in range(3):  # three springs
            g = gap * (1 + 0.13 * s + 0.05 * ch)
            spec = np.zeros(len(f), complex)
            for e in range(1, int(t60 / g)):
                delay = g * e + chirp * e ** 0.55 * (np.minimum(f, 4600) / 4600) ** 2.2
                spec += np.exp(-1j * TAU * f * delay) * 10 ** (-3 * g * e / t60) * (-1) ** (e * (s % 2)) * (0.6 if e == 1 else 1)
            spec *= 1 / (1 + (f / 4300) ** 8) / (1 + (170 / np.maximum(f, 1)) ** 4)
            out[ch] += fft.irfft(spec, m)[:n] * r.uniform(0.8, 1.2)
    out += 0.12 * np.abs(out).max() * lp(r.standard_normal((2, n)), 3000) * decay(n, t60 * 0.8)
    return fade(out / np.sqrt((out ** 2).sum() / 2), 0, 0.05)


def convolve(x, ir, loop=False):
    """Reverb. With loop=True the tail is wrapped around into the start."""
    x = np.atleast_2d(x)
    n = x.shape[-1]
    if loop:
        k = np.zeros((2, n))
        for i in range(0, ir.shape[-1], n):
            part = ir[:, i:i + n]
            k[:, :part.shape[-1]] += part
        return fft.irfft(fft.rfft(x, n) * fft.rfft(k, n), n)
    return signal.fftconvolve(np.broadcast_to(x, (2, n)), ir, axes=-1)


def pan(x, p):
    """Mono to stereo, equal power. p from -1 (left) to 1 (right)."""
    a = (p + 1) * np.pi / 4
    return np.stack([x * np.cos(a), x * np.sin(a)])


def wrap(x, fn, pre=1.5):
    """Run a causal process over a loop as if it had been running for ever."""
    p = min(x.shape[-1], secs(pre))
    return fn(np.concatenate([x[..., -p:], x], axis=-1))[..., p:]


# --- loudness ----------------------------------------------------------------------------------------------------------

def k_weight(x):
    return signal.lfilter(*_rbj("high", 1500, 4.0, 0.7071), signal.lfilter(*_rbj("hp", 38, 0, 0.5), x))


def _power(x):
    k = k_weight(np.atleast_2d(x))
    return (k ** 2).sum(0) * (2 if len(k) == 1 else 1)


def loudness(x):
    """Integrated loudness in LUFS (BS.1770 gating); a mono sound counts as the same sound on both sides."""
    power = _power(x)
    block, hop = secs(0.4), secs(0.1)
    power = pad(power, max(block, len(power)))
    c = np.concatenate([[0], np.cumsum(power)])
    at = np.arange(0, len(power) - block + 1, hop)
    z = (c[at + block] - c[at]) / block
    z = z[-0.691 + 10 * np.log10(np.maximum(z, 1e-12)) > -70]
    if len(z) == 0:
        return -99.0
    z = z[z > z.mean() * 0.1]
    return float(-0.691 + 10 * np.log10(z.mean()))


def punch(x, window=0.06):
    """Loudest K-weighted moment of a short sound in dB, the measure used to balance effects."""
    w = secs(window)
    power = _power(x)
    c = np.concatenate([[0], np.cumsum(pad(power, max(len(power), 2 * w)))])
    return float(-0.691 + 10 * np.log10(max(1e-12, ((c[w:] - c[:-w]) / w).max())))


# --- files -------------------------------------------------------------------------------------------------------------

@lru_cache(None)
def _crc_table():
    table = []
    for i in range(256):
        c = i << 24
        for _ in range(8):
            c = ((c << 1) ^ 0x04C11DB7 if c & 0x80000000 else c << 1) & 0xFFFFFFFF
        table.append(c)
    return table


def _fix_serial(path, serial):
    """The encoder gives every stream a random serial number. Replace it, so that a rebuild gives the same bytes."""
    data, table, at = bytearray(open(path, "rb").read()), _crc_table(), 0
    while at < len(data):
        count = data[at + 26]
        size = 27 + count + sum(data[at + 27:at + 27 + count])
        data[at + 14:at + 18] = struct.pack("<I", serial)
        data[at + 22:at + 26] = b"\0\0\0\0"
        crc = 0
        for byte in data[at:at + size]:
            crc = ((crc << 8) & 0xFFFFFFFF) ^ table[(crc >> 24) ^ byte]
        data[at + 22:at + 26] = struct.pack("<I", crc)
        at += size
    open(path, "wb").write(data)


def write_ogg(path, x, quality=5.0):
    x = np.atleast_2d(x).T.astype(np.float32)
    with sf.SoundFile(path, "w", SR, x.shape[1], format="OGG", subtype="VORBIS", compression_level=1 - quality / 10) as f:
        for i in range(0, len(x), 4096):
            f.write(x[i:i + 4096])
    _fix_serial(path, zlib.crc32(str(path).rsplit("/", 1)[-1].encode()))


def write_wav(path, x):
    """Mono, 16 bit."""
    sf.write(path, np.clip(np.round(x * 32767), -32767, 32767).astype(np.int16), SR, subtype="PCM_16")


def read(path):
    """File -> (channels, n)."""
    x, rate = sf.read(path, always_2d=True)
    if rate != SR:
        raise ValueError(f"{path}: {rate} Hz")
    return x.T
