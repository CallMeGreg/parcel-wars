#!/usr/bin/env python3
"""Makes the stationery of the interface in game/assets/art: cardboard, paper, tape and the wear of rubber stamps.

    ~/Library/Caches/parcel-wars/venv/bin/python tools/art/paper.py

Needs numpy and Pillow. Same input, same bytes.
"""
import pathlib
import numpy as np
from PIL import Image, ImageFilter

OUT = pathlib.Path(__file__).resolve().parents[2] / "game/assets/art"
rng = np.random.default_rng(7)


def noise(n, cells, seed):
    """Smooth noise that tiles, 0 to 1."""
    g = np.random.default_rng(seed).random((cells, cells))
    t = np.linspace(0, cells, n, endpoint=False)
    i, f = np.floor(t).astype(int), t - np.floor(t)
    f = f * f * (3 - 2 * f)
    j = (i + 1) % cells
    a = g[np.ix_(i, i)] * (1 - f)[None, :] + g[np.ix_(i, j)] * f[None, :]
    b = g[np.ix_(j, i)] * (1 - f)[None, :] + g[np.ix_(j, j)] * f[None, :]
    return a * (1 - f)[:, None] + b * f[:, None]


def fibres(n, count, length, seed):
    """Short strands in all directions, wrapping round the edges."""
    r = np.random.default_rng(seed)
    out = np.zeros((n, n))
    for _ in range(count):
        x, y, a = r.random() * n, r.random() * n, r.random() * np.pi
        bend, w = (r.random() - 0.5) * 0.05, r.choice([-1, 1]) * (0.4 + 0.6 * r.random())
        for _ in range(int(length * (0.4 + r.random()))):
            out[int(y) % n, int(x) % n] += w
            x, y, a = x + np.cos(a), y + np.sin(a), a + bend
    return np.clip(out, -1.5, 1.5)


def save(name, rgb, alpha=None):
    a = np.clip(rgb, 0, 255).astype(np.uint8)
    im = Image.fromarray(a, "RGB")
    if alpha is not None:
        im.putalpha(Image.fromarray(np.clip(alpha, 0, 255).astype(np.uint8), "L"))
    im.save(OUT / name, optimize=True)
    print(name, im.size)


def hexc(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)


N = 512
# Cardboard: warm brown, cloudy, with fibres and the faint ribs of the corrugation.
v = (noise(N, 5, 1) - 0.5) * 9 + (noise(N, 23, 2) - 0.5) * 7 + (noise(N, 120, 3) - 0.5) * 7
v += np.asarray(Image.fromarray(np.uint8(fibres(N, 1500, 26, 4) * 40 + 128)).filter(ImageFilter.GaussianBlur(0.7)), float) * 0.16 - 0.16 * 128
v += np.sin(np.arange(N) * 2 * np.pi * 32 / N)[None, :] * 1.5
save("kraft.png", hexc("d3a263")[None, None, :] + v[..., None] * np.array([1.0, 0.95, 0.8]))
# Paper: nearly white, a little tooth.
v = (noise(N, 6, 5) - 0.5) * 3 + (noise(N, 160, 6) - 0.5) * 5 + fibres(N, 500, 18, 7) * 1.6
save("paper.png", hexc("fff8ea")[None, None, :] + v[..., None])
# Tape: a strip with torn ends, for nine-slicing (ends 32 px).
w, h = 256, 64
x, y = np.meshgrid(np.arange(w), np.arange(h))
tear = np.array([rng.integers(0, 9) if k % 5 else rng.integers(6, 14) for k in range(h)], float)
tear = np.convolve(np.r_[tear[-2:], tear, tear[:2]], np.ones(3) / 3, "same")[2:-2]
other = np.roll(tear, 21)
alpha = np.clip((x - tear[:, None]) * 1.0, 0, 1) * np.clip((w - 1 - x - other[:, None]) * 1.0, 0, 1)
v = 6 * np.sin(x * 0.11 + np.sin(y * 0.2)) + (noise(256, 40, 8)[:h, :w] - 0.5) * 14 - 14 * (np.abs(y - h / 2) > h / 2 - 3)
save("tape.png", hexc("f0dcae")[None, None, :] + v[..., None], alpha * 226)
# Wear: what a rubber stamp leaves out. White where there is ink.
v = noise(N, 9, 9) * 0.5 + noise(N, 40, 10) * 0.3 + noise(N, 170, 11) * 0.35
mask = np.clip((v - 0.33) * 7, 0, 1)
Image.fromarray(np.uint8(mask * 255), "L").resize((256, 256), Image.LANCZOS).save(OUT / "wear.png", optimize=True)
print("wear.png")
