"""Pictures of sounds, because whoever works on this may not be able to listen.

    look.py game/assets/audio/music/title.ogg ...     one page per file, written to the scratch folder
"""
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from scipy import signal

sys.path.insert(0, str(Path(__file__).parent))
from synth.dsp import SR, loudness, punch, read, to_db, true_peak_db

OUT = Path.home() / "Library/Caches/total-chaos/audio-work"


def spectrogram(ax, x, top=16000, size=1024, floor=-75):
    f, t, s = signal.stft(x, SR, nperseg=size, noverlap=size * 3 // 4, nfft=max(size, 2048), boundary=None, padded=True)
    d = to_db(np.abs(s))
    ax.pcolormesh(t, f[1:], d[1:], vmin=d.max() + floor, vmax=d.max(), cmap="magma", shading="nearest", rasterized=True)
    ax.set_yscale("log")
    ax.set_ylim(50, top)
    ax.set_yticks([100, 200, 500, 1000, 2000, 5000, 10000], ["100", "200", "500", "1k", "2k", "5k", "10k"], fontsize=6)
    ax.tick_params(axis="x", labelsize=6)


def bands(x):
    """Third-octave spectrum in dB."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    p = np.abs(np.fft.rfft(x)) ** 2 / len(x) ** 2
    mids = 1000 * 2 ** (np.arange(-14, 13) / 3)
    return mids, np.array([10 * np.log10(p[(f >= m * 2 ** (-1 / 6)) & (f < m * 2 ** (1 / 6))].sum() + 1e-14) for m in mids])


def centroid(x):
    p = np.abs(np.fft.rfft(x)) ** 2
    return float((np.fft.rfftfreq(len(x), 1 / SR) * p).sum() / max(p.sum(), 1e-20))


def sheet(sounds, path, cols=4):
    """Contact sheet: waveform and spectrogram of many short sounds."""
    rows = int(np.ceil(len(sounds) / cols))
    fig, axes = plt.subplots(rows * 2, cols, figsize=(cols * 3.6, rows * 2.7), gridspec_kw={"height_ratios": [1, 2.4] * rows}, squeeze=False)
    for ax in axes.flat:
        ax.axis("off")
    for i, (name, x) in enumerate(sounds.items()):
        x = np.atleast_2d(x).mean(0)
        a, b = axes[i // cols * 2, i % cols], axes[i // cols * 2 + 1, i % cols]
        a.axis("on"), b.axis("on")
        a.plot(np.arange(len(x)) / SR, x, lw=0.4)
        a.set_xlim(0, len(x) / SR), a.set_xticks([]), a.tick_params(labelsize=5)
        a.set_title(f"{name}  {len(x) / SR:.2f}s pk {to_db(np.abs(x).max()):.0f} pu {punch(x):.0f} c {centroid(x):.0f}Hz", fontsize=7)
        spectrogram(b, x, size=512 if len(x) < SR else 1024)
    fig.tight_layout(pad=0.4)
    fig.savefig(path, dpi=75)
    plt.close(fig)


def page(x, path, title="", bpm=None):
    """One long piece: spectrogram, short-term loudness, stereo, spectrum."""
    x = np.atleast_2d(x)
    mono = x.mean(0)
    fig = plt.figure(figsize=(15, 9))
    grid = fig.add_gridspec(3, 4, height_ratios=[3, 1.2, 1.8])
    ax = fig.add_subplot(grid[0, :])
    spectrogram(ax, mono, size=2048)
    if bpm:
        bar = 240 / bpm
        for i in range(int(len(mono) / SR / bar) + 1):
            ax.axvline(i * bar, color="w", lw=0.8 if i % 4 == 0 else 0.25, alpha=0.6)
    ax.set_title(f"{title}  {len(mono) / SR:.3f}s  {loudness(x):.1f} LUFS  peak {true_peak_db(x):.1f} dBTP", fontsize=9)
    ax = fig.add_subplot(grid[1, :])
    hop, win = int(0.1 * SR), int(0.4 * SR)
    at = range(0, max(1, len(mono) - win), hop)
    ax.plot([i / SR for i in at], [loudness(x[:, i:i + win]) for i in at], lw=1)
    ax.set_ylim(-40, -5), ax.set_xlim(0, len(mono) / SR), ax.grid(alpha=0.3), ax.set_ylabel("momentary LUFS", fontsize=7)
    ax = fig.add_subplot(grid[2, :2])
    mids, level = bands(mono)
    ax.semilogx(mids, level - level.max(), marker=".", label="mono sum")
    if len(x) == 2:
        ax.semilogx(mids, bands((x[0] - x[1]) / 2)[1] - level.max(), marker=".", lw=0.8, label="side")
    ax.semilogx(mids, -3.2 * np.log2(np.maximum(mids, 120) / 120) - 2, "k--", lw=0.6, label="-3.2 dB/oct")
    ax.set_ylim(-60, 3), ax.grid(alpha=0.3, which="both"), ax.legend(fontsize=7)
    ax = fig.add_subplot(grid[2, 2:])
    ax.plot(np.arange(len(mono)) / SR, mono, lw=0.2)
    ax.set_xlim(0, len(mono) / SR)
    fig.tight_layout(pad=0.6)
    fig.savefig(path, dpi=80)
    plt.close(fig)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[1:]:
        target = OUT / (Path(name).stem + ".png")
        page(read(name), target, Path(name).name, 120 if "wave" in name or "boss" in name else None)
        print(target)
