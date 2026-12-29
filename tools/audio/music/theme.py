"""The main theme and what every piece shares.

It sets the slogan of the game. The call is funk (3+3+2) and visits the three lanes, middle, left, right:

    "Pick   your   LANE."                      F  C  A
    "They get the other one."                  C  A G F Ab G        a square little march

The cheeky note is always the third borrowed from the other mode: a minor third in the major pieces, a major third in the
minor ones. They get the other one.

All zones use the seven notes of F major, each with another home: First Class F, Express D, Overnight G, Dead Letter A.
"""
from synth.dsp import midi

CALL = "F5:3 C5:3 >A5:8.n r:2"
ANSWER = "C6:4 A5:2 G5:2 F5:2 >Ab5:2 G5:4"

THEME = f"""{CALL} | {ANSWER} | G5:3 D5:3 >Bb5:8.n r:2 | D6:4 Bb5:2 A5:2 G5:2 E5:2 F5:4 |
    {CALL} | C6:4 A5:2 G5:2 A5:2 C6:2 >Eb6:4 | D6:3 Bb5:3 >F6:6 D6:4 | C6:4 Ab5:2 A5:2 G5:2 E5:2 F5:4"""
# F6 | Dm7 G7b9 | C9 | C9 F | F6 | F7 | Bb Bdim | F/C C7 F

# The middle part, broad and singing, in the subdominant like the trio of a march; the rhythm of the call at half speed.
TRIO = """D5:6 F5:6 >A5:4 | G5:6 E5:2 C#5:8 | D5:6 F5:6 >A5:4 | C6:6 A5:2 F#5:8 |
    Bb5:6 A5:2 G5:8 | >Db6:6 C6:2 Bb5:8 | A5:4 C6:4 A5:4 F#5:4 | G5:3 B5:3 D6:2 C6:2 Bb5:2 G5:2 E5:2"""
# Bb | A7 | Dm | D7/F# | Gm | Bbm6 | F/C D7 | G7 C7

# The same theme at home in D minor (Express, bosses), G dorian (Overnight) and A phrygian (Dead Letter).
MINOR = """D5:3 A4:3 >F5:8.n r:2 | A5:4 F5:2 E5:2 D5:2 >F#5:2 E5:4 | E5:3 Bb4:3 >G5:8.n r:2 | Bb5:4 G5:2 F5:2 E5:2 C#5:2 D5:4 |
    D5:3 A4:3 >F5:8.n r:2 | A5:4 F5:2 E5:2 F5:2 A5:2 >C6:4 | Bb5:3 G5:3 >D6:6 Bb5:4 | A5:4 F#5:2 F5:2 E5:2 C#5:2 D5:4"""
# Dm | F A7 | Gm6 | A7 Dm | Dm | F F7 | Gm Bb | A7 Dm

# Second voice under the theme, for a pair of trumpets.
SECOND = """C5:3 A4:3 F5:8 r:2 | A5:4 F5:2 E5:2 D5:2 F5:2 D5:4 | E5:3 Bb4:3 G5:8 r:2 | Bb5:4 G5:2 F5:2 E5:2 C5:2 A4:4 |
    C5:3 A4:3 F5:8 r:2 | A5:4 F5:2 Eb5:2 F5:2 A5:2 C6:4 | Bb5:3 F5:3 D6:6 Ab5:4 | A5:4 F5:2 F5:2 E5:2 C5:2 A4:4"""

# The band's bass line under the theme: funk under the call, a march under the answer.
BASS = """>F1:3 F2:1.p r:2 C2:2 F1:1.g r:1 Eb2:1 E2:1 F2:2 r:1 F1:1.g | >D2:3 D2:1.g r:2 A1:2 >G1:3 G1:1.g G2:2.p B1:2 |
    >C2:3 C3:1.p r:2 G1:2 C2:1.g r:1 Bb1:1 B1:1 C2:2 r:1 C2:1.g | >C2:3 C2:1.g E2:2 G2:2 >C2:3 C2:1.g >F1:2 F2:1.p Eb2:1 |
    >F1:3 F2:1.p r:2 C2:2 F1:1.g r:1 C2:1 D2:1 F2:2 r:1 F1:1.g | >F1:3 F2:1.p r:1 F1:1.g Eb2:2 >C2:2 r:1 C2:1.g Eb2:2 F2:1.p A1:1 |
    >Bb1:3 Bb2:1.p r:2 F2:2 >B1:3 B1:1.g B2:1.p r:1 F2:1 B1:1 | >C2:3 C2:1.g F1:2 C2:2 >C2:2 E2:2 F1:2 C2:1 A1:1"""


def chug(roots, grid):
    """Power chords for a distorted guitar, the engine under everything that has to run.

    roots   one word per bar, 'D2' or, for as many equal parts as you like, 'D2/G2'. A root brings its fifth; 'B2o' a tritone, 'F#2-' only
            its octave, for chords in which a fifth would be wrong
    grid    one word per bar, used in turn: 'X' rings until the next stroke, 'x' is damped with the palm, '.' waits
    """
    names, grids, out = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"], grid.split(), []
    for i, bar in enumerate(roots.split()):
        parts, g, tokens = bar.split("/"), grids[i % len(grids)], []
        strokes = [k for k in range(16) if g[k] != "."]
        if strokes[0]:
            tokens.append(f"r:{strokes[0]}")
        for k, after in zip(strokes, strokes[1:] + [16]):
            root = parts[k * len(parts) // 16]
            low, up = midi(root.rstrip("o-")), {"o": 6, "-": 12}.get(root[-1], 7)
            chord, ring = "+".join(f"{names[m % 12]}{m // 12 - 1}" for m in (low, low + up)), after - k if g[k] == "X" else 1
            tokens += [f">{chord}:{ring}" if g[k] == "X" else f"{chord}:1.m"] + [f"r:{after - k - ring}"] * (after - k > ring)
        out.append(" ".join(tokens))
    return " | ".join(out)


SECTION = ((-.34, -5), (.30, 6))  # two players: place, cents
WIDE = ((-.55, -7), (.05, 2), (.58, 6))

# The minor theme at full tilt for a pair of trumpets, repeated notes double-tongued.
MINOR_RIFF = """>D5:2 D5:1 >A4:2 A4:1 >F5:4 F5:1 A5:1 F5:2 D5:1 E5:1 | >A5:2 A5:1 A5:1 F5:2 E5:2 D5:1 D5:1 >F#5:2 >E5:3.f r:1 |
    >E5:2 E5:1 >Bb4:2 Bb4:1 >G5:4 G5:1 Bb5:1 G5:2 E5:1 F5:1 | >Bb5:2 Bb5:1 Bb5:1 G5:2 F5:2 E5:1 E5:1 C#5:2 >D5:2 A4:1 C#5:1 |
    >D5:2 D5:1 >A4:2 A4:1 >F5:4 F5:1 A5:1 D6:2 A5:1 F5:1 | >A5:2 A5:1 A5:1 F5:2 E5:2 F5:1 F5:1 A5:2 >C6:4.f |
    >Bb5:2 Bb5:1 >G5:2 G5:1 >D6:4 D6:1 D6:1 >Bb5:2 Bb5:1 Bb5:1 | >A5:2 A5:1 A5:1 F#5:2 F5:2 E5:1 E5:1 C#5:2 >D5:2 >D5:2.d"""
MINOR_RIFF_2 = """>A4:2 A4:1 >F4:2 F4:1 >D5:4 D5:1 F5:1 D5:2 A4:1 C5:1 | >F5:2 F5:1 F5:1 C5:2 C5:2 A4:1 A4:1 >C#5:2 >C#5:3.f r:1 |
    >Bb4:2 Bb4:1 >G4:2 G4:1 >E5:4 E5:1 G5:1 E5:2 Bb4:1 D5:1 | >G5:2 G5:1 G5:1 E5:2 C#5:2 C#5:1 C#5:1 G4:2 >F4:2 F4:1 G4:1 |
    >A4:2 A4:1 >F4:2 F4:1 >D5:4 D5:1 F5:1 A5:2 F5:1 D5:1 | >F5:2 F5:1 F5:1 C5:2 C5:2 C5:1 C5:1 Eb5:2 >A5:4.f |
    >G5:2 G5:1 >D5:2 D5:1 >Bb5:4 Bb5:1 Bb5:1 >F5:2 F5:1 F5:1 | >F5:2 F5:1 F5:1 D5:2 D5:2 C#5:1 C#5:1 G4:2 >F4:2 >F4:2"""
