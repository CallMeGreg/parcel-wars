# Sound

The whole soundtrack and all effects of Parcel Wars are computed by this folder: oscillators, noise, filters, resonances. There are no
samples and nothing to license. The same source always gives the same bytes.

    python tools/audio/build.py                     everything (about a minute on eight cores)
    python tools/audio/build.py music title         one or more pieces, `music` alone for all of them
    python tools/audio/build.py sfx pop stamp       one or more effects, `sfx` alone for all of them
    python tools/audio/check.py                     tests the finished files; must pass before a commit
    python tools/audio/look.py game/assets/audio/music/title.ogg      a picture of a piece, for people who cannot listen

Needs Python 3.12 with numpy, scipy, soundfile, pyloudnorm and matplotlib (only for `look.py`). Output goes to `game/assets/audio`, with a
`manifest.json` that says what is there and how to play it.

| Where | What |
|---|---|
| `synth/dsp.py` | envelopes, noise, additive and modal engines, filters, compressor, limiter, rooms, loudness, files |
| `synth/drums.py` | drum line, cymbals, hands, and the post room: cartons, stamps, tape, paper, typewriter |
| `synth/tones.py` | bass, guitars, mallets, electric and prepared piano, brass, choir, whistle |
| `synth/score.py` | the notation (melodies as text, drums as grids), groove, mixing desk, guitar amplifiers, mastering into stems |
| `music/theme.py` | the main theme and what the pieces share |
| `music/*.py` | one score per piece |
| `sfx/*.py` | the effects: `fight`, `bosses` (with the super move), `desk` (the interface); `toolbox` holds what they share |

## The music

On the road it is a drum line with a funk bass, distorted guitars and no time to breathe; in the shop somebody has put on a slow record. The
theme sets the slogan: the call is funk and visits three lanes, the answer is a square little march.

    Pick  your  LANE.                    F C A
    They get the other one.              C A G F Ab G

The cheeky note is always the third of the other mode, and the bell on the counter closes the theme. All zones use the seven notes of F major
with another home, so everything fits together: First Class in F, Express in D minor, Overnight in G dorian, Dead Letter in A phrygian.

| Piece | Key | BPM | Bars | Form |
|---|---|---|---|---|
| `title` | F major | 108 | 28 | groove, theme whistled, middle part on trombone, theme with the whole band |
| `depot` | F major | 80 | 24 | the call on the vibes with a bar of nothing after it (8), middle part (8), the call and its echo (8) |
| `wave_first` | F major | 144 | 16 | theme (8), middle part (8) |
| `wave_express` | D minor | 150 | 16 | theme on guitar (8), the wide tune, whistled (8) |
| `wave_night` | G dorian | 144 | 16 | theme (8), street melody (8) |
| `wave_dead` | A phrygian | 150 | 16 | theme at half speed (8), descending bass (8) |
| `boss` | D minor | 150 | 24 | stomp (8), theme in the basement (8), climb and beeper (8) |
| `boss_final` | D minor | 150 | 28 | omen (4), theme huge (8), middle part in tears (8), theme in canon with itself (8) |

**Loudness** is part of the drama: the shop is at -20 LUFS, a wave at -16.5 while the road is empty, -14.8 with the horde in front of you
and -13 during a Special, a boss just under that. `check.py` holds the pieces to it.

**Stems.** `base`, `heat` and `chaos` of a zone are the same length and start together. Each file is the difference between two finished
mixes, so their sum is exactly the mastered mix: no clipping, and a stem at half volume is simply half way between two mixes. Fade them with
linear amplitude, not in decibels. The game keeps `heat` at 40 % or more. A wave may begin at either of the `starts` in the manifest, the
theme or the middle part. Loops are exact to the sample: tails, reverb and compressor states are wrapped around into the start.

## Effects

Every effect is a function with a line above it that says how it is used:

    @effect("pop", 5, role="medium", level=-18.5, most=6, pitch=.05)

five variants, peak of the file by role, loudness of its loudest moment when played over the music (the build turns that into `gain_db`), how
many may sound at once, random pitch spread. Tuned effects are in F major: `pop` ends on F5, `gate_up` is a C6 to build scales on,
`chaos_ready` is the dominant that `chaos_start` resolves. Effects up to a second and the short loops are WAV, longer ones Ogg.
Loops (`courier`, `copter`, `roller`) are seamless and marked `"loop": true`; the game has to switch looping on, and stop them. `win_wave`,
`lose` and `boss_intro` are pieces of music, but listed among the effects too, because they are played over whatever is running.
