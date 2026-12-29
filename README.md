![A squad of couriers in hard hats on a desert highway at sunset. A crate of dumbbells and one of ice pops stand side by side, and the horde behind them wears party hats and clover](docs/screenshots/wide.jpg)

# Total Chaos

You know the ad: a little squad on a bridge, a horde in one lane, crates and "+1" gates in the others. This is a game made out of it.

**Pick your lane. They get the other one.**

| | | | |
|---|---|---|---|
| ![Two parcels come up the bridge, and there is time for one](docs/screenshots/lane.jpg) | ![The Depot: their belt, the next delivery, the shelf and your belt](docs/screenshots/depot.jpg) | ![Total Chaos: the squad stampedes through a crowd](docs/screenshots/total-chaos.jpg) | ![The last boss, built from the parcels you refused](docs/screenshots/last-boss.jpg) |

## How it plays

- Hold the left or right half of the screen to walk that way, or switch to tilt in the settings. The squad shoots straight ahead by itself.
- Parcels come up the road side by side. What you sign for works for your whole squad at once. What you leave is flown to the horde, and
  they turn up wearing it.
- Between waves, the Depot shows both belts and the next delivery, and sells parcels, people and favours. What you sell goes to them, too.
- Twenty waves, a boss every fifth. The last one is made of everything you refused.
- Most runs end early. Stamps, captains and new parcels stay.

## Run it

On a Mac with Xcode:

```sh
tools/build/setup.sh                # downloads Godot 4.8 and its export templates (1.3 GB)
tools/build/ios.sh test sim         # iPhone simulator
tools/build/desktop.sh test macos   # Mac
```

Made with Godot for iPhone, iPad and Mac. More: [how it is designed](docs/DESIGN.md), [building and releasing](docs/RELEASING.md).
