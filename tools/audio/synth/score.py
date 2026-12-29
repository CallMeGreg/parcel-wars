"""Notation, groove and mixing desk.

A bar has 16 steps. Melodies are written as text, one bar between two '|':

    F5:3 C5:3 >A5:8.v r:2 | C6:4 A5:2 G5:2 F5:2 Ab5:2 G5:4

    pitch:steps    chords with '+', rests with 'r', '>' louder, '<' softer, '.xyz' articulation letters of the instrument
                   ('n' everywhere: nicked, a very short note a semitone below comes first)

Drums are written as grids, one character per step: X accent, x normal, o light, g ghost, . nothing; other characters are
looked up in the voice (f flam, d drag, z buzz stroke, R rimshot ...). Bars are checked, a bar of the wrong length is an error.
"""
import numpy as np

from . import drums, tones
from .dsp import (SR, compress, convolve, db, eq, fade, lp, limiter_gain, loudness, midi, hz, pan, rng, saturate, secs, space,
                  true_peak_db, wrap)

STRENGTH = {"X": 1.0, "x": .76, "o": .54, "g": .27}
CABINET = (("hp", 85), ("peak", 430, -3.0, .8), ("peak", 2100, 3.5, .9), ("lp", 4200, 4))  # what a guitar speaker leaves of a distorted sound


def melody(text, bar=16):
    """Text -> [(step, steps, [midi], velocity, articulation)]"""
    out, at, bars = [], 0.0, 0
    for part in text.split("|"):
        start = at
        for token in part.split():
            head, _, art = token.partition(".")
            if art and art[0].isdigit():  # a length like 1.5
                more, _, art2 = art.partition(".")
                head, art = head + "." + more, art2
            v = .8
            while head[0] in "<>":
                v += .2 if head[0] == ">" else -.2
                head = head[1:]
            name, _, steps = head.partition(":")
            steps = float(steps or 1)
            if name != "r":
                out.append((at, steps, [midi(p) for p in name.split("+")], v, art))
            at += steps
        if part.strip():
            bars += 1
            if abs((at - start) / bar - round((at - start) / bar)) > 1e-6:
                raise ValueError(f"bar {bars} has {at - start} steps: {part.strip()}")
    return out


def grid(text, bar=16):
    """Text -> [(step, character)], bars separated by blanks or '|'."""
    bars = text.replace("|", " ").split()
    for i, b in enumerate(bars):
        if len(b) != bar:
            raise ValueError(f"drum bar {i + 1} has {len(b)} steps: {b}")
    return [(i, c) for i, c in enumerate("".join(bars)) if c != "."], len(bars) * bar


def shift(text, semitones):
    """Transpose a melody text."""
    names = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]

    def token(tok):
        lead = tok[:len(tok) - len(tok.lstrip("<>"))]
        name, colon, rest = tok[len(lead):].partition(":")
        if name == "r":
            return tok
        moved = [midi(p) + semitones for p in name.split("+")]
        return lead + "+".join(f"{names[m % 12]}{m // 12 - 1}" for m in moved) + colon + rest

    return " | ".join(" ".join(token(t) for t in bar.split()) for bar in text.split("|"))


def bars(text, start, stop):
    """Some bars of a melody text."""
    return " | ".join(b.strip() for b in text.replace("\n", " ").split("|")[start:stop])


class Bus:
    def __init__(self, song, name, level, stem, place, send, bands, drive, squeeze, late, loose, width, sway, speaker):
        self.song, self.name, self.level, self.stem, self.place, self.send = song, name, level, stem, place, send or {}
        self.bands, self.drive, self.squeeze, self.late, self.loose, self.width, self.sway = bands, drive, squeeze, late, loose, width, sway
        self.speaker = speaker
        self.r = rng(song.name, name)
        self.sound = np.zeros((2, song.n))

    def add(self, at, x, place=0.0):
        """Mix a sound in at a sample position. In a loop whatever hangs over the end comes in at the start again."""
        x = pan(x, float(np.clip(self.place + place, -1, 1))) if x.ndim == 1 else x
        at, n = int(round(at)), self.song.n
        if self.song.loop:
            at %= n
            while x.shape[1]:
                m = min(n - at, x.shape[1])
                self.sound[:, at:at + m] += x[:, :m]
                x, at = x[:, m:], 0
        else:
            if at < 0:
                x, at = x[:, -at:], 0
            m = min(n - at, x.shape[1])
            if m > 0:
                self.sound[:, at:at + m] += x[:, :m]

    def when(self, step):
        return self.song.at(step) + (self.late + self.r.normal(0, self.loose)) * SR

    def render(self):
        x = self.sound
        if not np.abs(x).any():
            return x
        x = wrap(x, self._chain) if self.song.loop else self._chain(x)
        if self.width != 1:
            m, s = (x[0] + x[1]) / 2, (x[0] - x[1]) / 2 * self.width
            x = np.stack([m + s, m - s])
        if self.sway:  # stereo tremolo, a whole number of swings per loop
            rate, depth = self.sway
            turns = max(1, round(rate * x.shape[1] / SR))
            w = depth / 2 * np.sin(2 * np.pi * turns * np.arange(x.shape[1]) / x.shape[1])
            x = x * np.stack([1 - depth / 2 + w, 1 - depth / 2 - w])
        return x * db(self.level - loudness(x))

    def _chain(self, x):
        x = eq(x, *self.bands) if self.bands else x
        if self.squeeze or self.drive:
            x = x * db(-18 - loudness(x))
        if self.squeeze:
            x = compress(x, -20, self.squeeze, .008, .10)
        if self.drive:
            x = saturate(x, self.drive, .1)
        return eq(x, *self.speaker) if self.speaker else x


class Song:
    """A piece: buses that instruments play into, rooms they send to, and one master per stem."""

    def __init__(self, name, bpm, bars, swing=.5, loop=True, tail=0.0, rooms=None):
        self.name, self.bpm, self.bars, self.swing, self.loop = name, bpm, bars, swing, loop
        self.step = SR * 60 / bpm / 4
        self.length = bars * 16 * self.step
        if loop and abs(self.length - round(self.length)) > 1e-6:
            raise ValueError("the loop is not a whole number of samples")
        self.zero = 0 if loop else secs(.03)  # room for whoever has to breathe in before the first beat
        self.n = int(round(self.length)) + self.zero + secs(tail)
        self.buses, self.log = {}, []
        self.rooms = {"room": space("room", .42, .45, .0, .8, .75), "plate": space("plate", 1.3, .35, .012, 1, .25),
                      "hall": space("hall", 2.3, .7, .028, 1.6, .35, build=.03)} | (rooms or {})

    def at(self, step):
        """Step -> sample. Swing moves every second sixteenth note."""
        pair = np.floor(step / 2) * 2
        u = step - pair
        u = u * 2 * self.swing if u < 1 else 2 * self.swing + (u - 1) * 2 * (1 - self.swing)
        return (pair + u) * self.step + self.zero

    def bus(self, name, level, stem="base", place=0.0, send=None, bands=(), drive=0.0, squeeze=0.0, late=0.0, loose=.003, width=1.0, sway=None,
            speaker=()):
        """A channel of the desk. `level` is its loudness in LUFS, measured only while it plays, `send` {room: dB},
        `late` and `loose` how far behind the beat and how unsteady it plays in seconds, `sway` (Hz, depth) of a stereo tremolo,
        `speaker` an equaliser behind the drive."""
        self.buses[name] = Bus(self, name, level, stem, place, send, bands, drive, squeeze, late, loose, width, sway, speaker)
        return self.buses[name]

    # --- playing -------------------------------------------------------------------------------------------------------

    def amp(self, name, level, stem="base", place=0.0, drive=5.0, **kw):
        """A guitar amplifier: what is played into it together is distorted together, and comes out of a speaker."""
        return self.bus(name, level, stem, place, kw.pop("send", {"room": -14}), (("hp", 70), ("peak", 700, 3.0, .7)), drive, 3.0, speaker=CABINET, **kw)

    def play(self, bus, fn, text, bar=0, times=1, gain=1.0, short=1.0, place=0.0, players=((0.0, 0.0),), strum=0.0, art="", octave=0, **kw):
        """Notes on an instrument. players: (place, cents) for every member of a section; strum: seconds between chord notes."""
        b, part = self.buses[bus], melody(text) if isinstance(text, str) else text
        size = np.ceil(max(s + d for s, d, *_ in part) / 16 - 1e-9) * 16
        early = tones.lead(fn, kw)
        for turn in range(times):
            for s, d, pitches, v, a in part:
                step = bar * 16 + turn * size + s
                for i, m in enumerate(pitches):
                    m = m + 12 * octave
                    self.log.append((bus, step, d, m, v))
                    for where, cents in players:
                        vel = float(np.clip(v * gain * (1 + b.r.normal(0, .05)), .05, 1.0))
                        start = b.when(step) + (strum * i - early) * SR
                        end = self.at(step + d)
                        dur = max(.03, (end - self.at(step)) / SR * short)
                        side = place + where + (i - (len(pitches) - 1) / 2) * .12 * (len(pitches) > 1)
                        if "n" in a:  # nicked by the note a semitone below
                            b.add(start - .048 * SR, fn(hz(m - 1 + cents / 100), .05, vel * .55, b.r, "", **kw), side)
                        b.add(start, fn(hz(m + cents / 100 + b.r.normal(0, .02)), dur, vel, b.r, a.replace("n", "") + art, **kw), side)

    def sing(self, bus, fn, text, bar=0, times=1, gain=1.0, place=0.0, octave=0, glide=.05, scoop=.5, vibrato=(5.3, .22, .22), **kw):
        """A melody in one breath per phrase (phrases end at rests), for instruments that slide from note to note."""
        b, part = self.buses[bus], melody(text)
        size = np.ceil(max(s + d for s, d, *_ in part) / 16 - 1e-9) * 16
        phrases = []
        for note in part:
            if phrases and abs(phrases[-1][-1][0] + phrases[-1][-1][1] - note[0]) < 1e-6 and "'" not in note[4]:
                phrases[-1].append(note)
            else:
                phrases.append([note])
        for turn in range(times):
            for ph in phrases:
                first = bar * 16 + turn * size + ph[0][0]
                zero = self.at(first)
                notes = []
                for s, d, pitches, v, a in ph:
                    step = bar * 16 + turn * size + s
                    self.log.append((bus, step, d, pitches[0] + 12 * octave, v))
                    notes.append(((self.at(step) - zero) / SR, (self.at(step + d) - self.at(step)) / SR - .001, pitches[0] + 12 * octave,
                                  float(np.clip(v * gain * (1 + b.r.normal(0, .05)), .05, 1))))
                b.add(b.when(first) - tones.lead(fn, kw) * SR, fn(*tones.line(notes, glide, scoop, vibrato), b.r, **kw), place)

    def hit(self, bus, voice, text, bar=0, times=1, gain=1.0, place=0.0, sway=0.0):
        """Drum grid. `voice` is a function (velocity, random) or a dict {character: function or (function, velocity)}."""
        b = self.buses[bus]
        part, size = grid(text)
        for turn in range(times):
            for s, c in part:
                fn, v = voice, STRENGTH.get(c, .8)
                if isinstance(voice, dict):
                    fn = voice.get(c, voice.get("*"))
                    fn, v = fn if isinstance(fn, tuple) else (fn, v)
                x = fn(float(np.clip(v * gain * (1 + b.r.normal(0, .06)), .04, 1)), b.r)
                x, lead = x if isinstance(x, tuple) else (x, 0.0)
                b.add(b.when(bar * 16 + turn * size + s) - lead * SR, x, place + b.r.uniform(-sway, sway))

    def roll(self, bus, voice, bar, step, steps, v0, v1, rate=2, place=0.0):
        """Closed roll: press strokes from alternating hands, `rate` per step, growing from v0 to v1."""
        b, count = self.buses[bus], int(steps * rate)
        press = voice["z"] if isinstance(voice, dict) else voice
        press = press[0] if isinstance(press, tuple) else press
        for i in range(count):
            u = i / max(1, count - 1)
            v = (v0 + (v1 - v0) * u ** 1.4) * (1.06 if i % 2 == 0 else .94) * (1 + b.r.normal(0, .05))
            b.add(b.when(bar * 16 + step + i / rate), press(float(np.clip(v, .04, 1)), b.r), place + (.05 if i % 2 else -.05))

    def sound(self, bus, x, bar, step=0.0, place=0.0, gain=1.0):
        """Any sound at a place in the score."""
        b = self.buses[bus]
        b.add(b.when(bar * 16 + step), x * gain, place)

    # --- desk ----------------------------------------------------------------------------------------------------------

    def stems(self):
        """Dry sounds plus their reverbs, summed per stem."""
        out = {}
        self.meters = {}
        for stem in dict.fromkeys(b.stem for b in self.buses.values()):
            total, sends = np.zeros((2, self.n)), {}
            for b in self.buses.values():
                if b.stem != stem:
                    continue
                x = b.render()
                self.meters[b.name] = x
                total += x
                for room, g in b.send.items():
                    sends[room] = sends.get(room, 0) + x * db(g)
            for room, x in sends.items():
                total += convolve(x, self.rooms[room], self.loop)[:, :self.n]
            out[stem] = total
        return out

    def master(self, targets=(-18.0,), ceiling=-2.0, bands=(), glue=1.8, warmth=.35):
        """Finished audio. With several targets the stems are laid on top of each other one by one; every stem file is the
        difference between two finished mixes, so the sum of the files is exactly the mastered mix and never clips."""
        parts, out, below, under = self.stems(), {}, None, None

        def chain(x):
            y = eq(x, ("hp", 28), *bands, ("lp", 15000, 1))
            y = compress(y, -17, glue, .018, .16, 10)
            return saturate(y, warmth, .06, 2)

        def limit(x, top):
            return wrap(x, lambda z: limiter_gain(z, top)[None, :]) if self.loop else limiter_gain(x, top)

        def finish(x, top):
            y = wrap(x, chain) if self.loop else chain(x)
            return y * limit(y, top)

        for layer, ((stem, x), target) in enumerate(zip(parts.items(), targets)):
            top = ceiling - .35 * layer  # every further file adds a little coding noise to the sum
            gain = db(target - loudness(x)) if under is None else db(target - 4.3 - loudness(x))
            for _ in range(7):
                total = x * gain if under is None else under + x * gain
                done = finish(total, top)
                miss = target - loudness(done)
                if abs(miss) < .04:
                    break
                gain *= db(miss * (1.4 if under is None else 3.0))
            self.report = getattr(self, "report", []) + [f"{stem}: {loudness(done):.1f} LUFS, {true_peak_db(done):.1f} dBTP"]
            out[stem] = done if below is None else done - below
            below, under = done, total
        if len(out) == 3:  # the top layer must also fit on the bottom one alone
            first, _, last = out.values()
            for _ in range(4):
                last *= limit(first + last, top)
        return out if self.loop else {k: fade(x, 0, .35) for k, x in out.items()}


# --- drum voices shared by the pieces ----------------------------------------------------------------------------------

def snare_voice(name, takes=5, **kw):
    """All strokes of a snare drummer."""
    p = drums.Pool(drums.snare, name, takes, **kw)
    r = drums.Pool(drums.snare, name + "-rim", 4, 4, **{**kw, "rim": 1.0})
    return {"X": (r, .95), "x": (p, .76), "o": (p, .46), "g": (p, .17), "R": (r, 1.0), "*": p,
            "f": (lambda v, rnd: drums.flam(v, rnd, p), .95), "d": (lambda v, rnd: drums.drag(v, rnd, p), .85),
            "z": (lambda v, rnd: drums.buzz(v, rnd, lambda a: p(a, rnd)), .5)}


def bass_line(name, tunes=(52, 61, 71, 84, 100), **kw):
    """Five marching bass drums, '1' the lowest .. '5' the highest, for split runs; X/x/o play the lowest."""
    pools = [drums.Pool(drums.bass_drum, f"{name}{i}", 4, 5, f=f, t60=.40 - .045 * i, **kw) for i, f in enumerate(tunes)]
    return {str(i + 1): (p, .82) for i, p in enumerate(pools)} | {"X": (pools[0], 1.0), "x": (pools[0], .78), "o": (pools[1], .55),
        "g": (pools[1], .3)}


def tenor_line(name, tunes=(118, 146, 181, 225, 284)):
    """Marching tenors, '1' low .. '5' high, capitals A..E the same with an accent."""
    pools = [drums.Pool(drums.tenor, f"{name}{i}", 4, 5, f=f, t60=.30 - .03 * i) for i, f in enumerate(tunes)]
    return {str(i + 1): (p, .62) for i, p in enumerate(pools)} | {"ABCDE"[i]: (p, .95) for i, p in enumerate(pools)}


def pool(fn, name, takes=5, layers=6, **kw):
    return drums.Pool(fn, name, takes, layers, **kw)


def echo(song, steps=3, feedback=.42, dark=2600.0, name="echo"):
    """Tape echo in time with the piece, as one more room."""
    gap = song.step * steps
    n = int(gap * 7)
    out, g, tap = np.zeros((2, n + 400)), 1.0, np.zeros(400)
    tap[40] = 1.0
    for i in range(1, 7):
        tap = lp(tap, dark, 1)
        at, p = int(gap * i) - 40, .28 if i % 2 else -.28
        out[:, at:at + 400] += pan(tap * g, p)
        g *= feedback
    song.rooms[name] = fade(out, 0, .01)
    return name
