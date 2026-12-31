# Parcel Wars: design

> **Pick your lane wisely.**

Everyone knows the ad: a little soldier on a bridge, a horde in one lane, crates and "+1" gates in the others. Parcel Wars keeps the
one thing that ad gets right, that you can only shoot what you stand in front of, and adds the rule that turns it into a strategy
game: **what you don't take, your enemies take.**

PARCEL WARS is a delivery company. It supplies both sides of the same war and does not care who signs. Every parcel you leave on the
road is flown to the horde, and whoever comes over the hill after that is wearing it.

## Pillars

1. **One thumb, one decision.** The only verb is where you stand. Everything else follows from it.
2. **Chaos doesn't pick sides.** Every rule applies to whoever it touches. Gates multiply anyone. Barrels hurt anyone. A parcel does the
   same thing for your enemies as it does for you, so one sentence teaches both halves of the game.
3. **Everything comes back.** What you leave behind returns with interest. The last boss is built out of it.
4. **Small now, large later.** No rule is ever replaced. The same few rules get higher stakes.

## The minute: a wave

The squad walks up a three-lane road and fires straight ahead, always and by itself. You hold left or right.

| On the road | What it does | Whoever gets there first |
|---|---|---|
| **Gate** `+3` | Adds people. Shots raise the number, up to double. A row of small ones stays as it is. | If the horde walks through it, *they* get the people. |
| **Gate** `-4` | Takes people away. Shots raise it too, past zero. | Leave it to the horde and it takes *theirs*. |
| **Parcel** | Has a number. Shoot it to zero to sign for it: it works for the whole squad from that moment. | If it passes you, a courier drone picks it up and flies it to them. |
| **Courier drone** | Carries the parcel up the road. Its number is never higher than what was left on the parcel. When it arrives, everybody who is still far away puts it on. | Shoot it down and nobody gets the parcel. |
| **Barrel** | Explodes when shot or touched. | Hurts everything nearby, on both sides. |
| **Divider** | A wall between lanes. | Once it reaches you, you live with your lane. |
| **Steamroller** | Cannot be stopped. | Flattens anyone in its lane. |
| **Strongbox** | Coins, if you shoot it open. | |

A delivery comes early enough for its courier to reach the last and largest crowd. So a wave ends with what you refused in the middle of
it, and the lesson is never more than half a minute away.

The number over the squad is health and firepower in one: one touch, one person. Firepower grows more slowly than the head count (with its
0.55th power), so a big squad is wide and safe rather than simply unstoppable, and a small one is not doomed. The squad has room for 25
people and ten more after each boss, and a *Family Tent* makes room for a few more. Every two who come through a gate and don't fit leave
a coin instead, so a blue gate is worth something to a full squad as well.

As long as the horde fights, you have to walk into a coin, and what you pass is gone. Once the last enemy or the boss has fallen, every
coin that is still on the road flies to the squad.

The **Special** is the one button. Kills fill it. It is a big, loud, short burst that belongs to your captain, and has a name of its own for
each of them. In the code it is called chaos.

Mix's is the one that reaches for the enemy's belt. For ten seconds everything on it works for you, and nobody on the road has anything from
it, bosses included: hats and the like don't count, nobody is tougher or bigger than usual, and whoever came along with a parcel (the
helicopter, marksmen, more brutes or pitchers) leaves the road. Then it all goes back, unless the parcel has dropped off their belt by then.

## The hour: a run

Twenty waves in four zones, a boss every fifth. Between waves you stand in the **Depot**.

| Zone | Waves | Look | Enemy Upgrades | A crate holds | What is new |
|---|---|---|---|---|---|
| **First Class** | 1-5 | Sunny sea bridge | 2 slots | 1 | |
| **Express** | 6-10 | Desert highway at sunset | 3 slots | 1 | Faster road, dividers, red tags, the first triple deliveries |
| **Overnight** | 11-15 | Neon city, rain | 4 slots | 2 of the same | Deliveries of three: one for you, two for the enemy. The counter never closes. |
| **Dead Letter** | 16-20 | A pale world of undelivered paper | 5 slots | 3 of the same | Everything at once |

### Your Upgrades and Enemy Upgrades

Both sides keep their parcels in a few slots. Copies of a parcel share a slot and add up, to five at most: `3×` is three coffees. A
*Mirror*, a *Priority Sticker* and the *Bubble Wrap* stamp add to that, past five as well: `(5 + 1)×` works like six. In the code the two
rows are still called belts.

- **Your Upgrades** start with 4 slots and gain one after each boss. You choose what stays. A new parcel goes into an empty slot; only when
  there is none does it have to be swapped for another. What you sign for with every slot taken works out of your hands until the wave is
  over; then the Depot stays open until it has a slot. Equipped upgrades can't be reordered directly, so think about which slot to fill
  or replace. Order matters to a few parcels and stamps: *Priority Sticker* raises the one before it, *Ticking Parcel* takes both
  neighbours with it, an enemy *Mirror* copies your last one, and *Bubble Wrap* raises the first.
- **Enemy Upgrades** are a queue. When it is full, the newest parcel pushes the oldest off the end. A stack that grows counts as the newest
  again.

That queue is the heart of the late game. Leaving something harmless is not only harmless: it pushes something dangerous out. The
**Empty Box** does nothing at all, reads like a joke on wave 2, and is one of the best things you can leave behind on wave 18.

### The Depot

Before every wave you see the **manifest**: the name of the wave and exactly which parcels are coming. The thinking happens here,
calmly; the road is where you carry it out.

- **Shelf**: three parcels for coins, but never a sixth copy of one. From Express on, one can carry a **red tag**: buy it or they will.
- **Hire**: people for coins.
- **Shuffle**: a new shelf, dearer each time. A red tag stays.
- **Counter**: one service at a time: copy a parcel you have, take one away from your enemies, or add a slot to Your Upgrades. Now and then
  at first; from Overnight on it is always open and serves up to three times, for more each time. It glows green while you can pay for it.
- **Selling** a parcel pays a fifth of its price, rounded down. Nobody else gets it.

### Why early choices are light and late ones are heavy

| | Early | Late |
|---|---|---|
| Enemy Upgrades | 2 slots, one of each | 5 slots, stacks of three and more |
| Parcels per delivery | 2: one each | 3: one for you, two for the enemy |
| Leftovers | a nuisance | combine with each other |
| Your Upgrades | room for everything | every pick replaces something |
| Boss | a machine | every upgrade your enemies have |

Bots can measure it. A good player with a full album clears wave 20 in 30% of all runs. The same player, choosing at random in one zone
only:

| Chooses at random in | Clears wave 20 |
|---|---|
| waves 1-5 | 26% |
| waves 6-10 | 16% |
| waves 11-15 | 6% |
| waves 16-20 | 10% |

## Parcels

One sentence each, true for whoever holds it. Each run draws a **catalogue** of about a dozen from the unlocked pool, so the same
names keep coming back and can be planned around. The full list with numbers is in `game/src/core/content.gd` and in the in-game
Catalogue.

What points at something else says in brackets what that is right now: "1× of the newest Enemy Upgrade. (Now (3 + 1)× Coffee: You run and
shoot 39% faster.)" A Mirror also shows it in its glass, in the Depot and on the road.

- **Wanted by both**: Coffee, Hard Hats, Dumbbells, Now Hiring, Family Tent, Nesting Dolls, Bandages, Better Offer, Clover.
- **Better for you**: Fireworks, Hot Sauce, Ice Pops, Boxing Gloves, Knitting Needles, Bouncy Balls.
- **Good to leave**: Empty Box, Party Hats, Magnet, Goose.
- **It depends**: Dynamite, Bricks, Jumbo Size, Megaphone.
- **Mail-order help** (a unit, not a rule): Marksman, Muscle, Helicopter, Goose.
- **Tricks with other parcels**: Mirror, Priority Sticker, Ticking Parcel, Chain Letter.

Some conversations between the two sides that nobody has to be told about:

- *Party Hats* and *Nesting Dolls* as Enemy Upgrades: twice the falls, a coin each.
- *Dynamite* is a gift to you when they carry it at thirty metres, and a disaster at two.
- Their *Now Hiring* feeds your *Better Offer*.
- The *Goose* attacks whoever is nearest. If your enemies have it, it starts on their side.
- *Mirror* copies whatever the other side got last, so you may want to leave the enemy something good.

What enemies carry is visible. If you leave them hard hats, three hundred red helmets come over the hill.

## The foes

Same people, other colour. Each has one trait and one answer.

| Foe | Trait | Answer |
|---|---|---|
| Grunt | Many | Stand in front of them |
| Runner | Quick, in files | Meet them early |
| Pitcher | Lobs at where you stand; a ring shows where | Step aside |
| Brute | Slow, takes several people | Start shooting early |
| Doorman | Carries a door; everything behind it is safe | Break the door, or go round |
| Porch Pirate | Sprints for the nearest parcel and carries it off | Drop him and the parcel drops too |
| Drummer | Everyone near him marches faster | Shoot him first |
| Marksman | Only by mail: aims along a line, then fires | Don't stand on it |

### Bosses

1. **The Forklift** (5) hides behind a stack of crates and charges down a lane.
2. **The Convoy** (10): three trucks in three lanes, each with its own trouble. You decide the order.
3. **The Carrier** (15): a drone the size of a house. It steals *your* parcels; shoot the thief to get it back. Its four missiles come a
   second apart, each aimed at where you stand by then, and never while its light sweeps the lanes.
4. **Return to Sender** (20): built from the parcels you refused. Whatever your enemies have that day, it uses. Now and then it throws one
   of them back on the road: sign for it, and the boss is hurt, the parcel is yours and the trick that came with it is gone.

When a boss falls, the gates that are still on the road fall with it, and its coins fly to you. Then at least eight people join, and enough
to fill two thirds of the squad, so nobody starts a new zone already beaten. A fight that drags on gets faster and faster.

## The month: meta progression

- **Loyalty card.** Every wave you clear punches one hole. Ten holes: pick one of two **stamps** to keep for good. It is a reward, so the
  enemy gets nothing out of it. No currency, no grind screen, and no run without progress.
- **Stamps** go on your envelope before a run. Places are limited, duplicates raise a stamp's level, so a collection is not a power bar
  but a set of plans. Some are plain (start with more people), some are strategic (*Junk Mail*: an Empty Box fills two Enemy Upgrade
  slots).
- **Captains.** Each has a starting parcel, a trait and a Special. They unlock by reaching milestones. The envelope shows the furthest wave
  each of them has reached, and a green tick for whoever has beaten wave 20. The screen after a win shows who it was, and with which stamps.
- **Catalogue.** Thirteen parcels at first, the rest arrive in small batches as you get further. Complexity is earned.
- **Chaos levels.** Every win unlocks the next: one more rule against you, eight in all. On the sixth, each boss learns one more trick.

## Difficulty

Twenty waves should be rare and earned. Bots play the real simulation (`tools/balance`), 400 runs a row and 2,000 for the second, so read
the percentages as give or take four points:

| Who | Half the runs end by | Clears wave 20 |
|---|---|---|
| First run: slow hands, chooses at random | wave 6 | never |
| Good hands, no stamps, looks only at its own upgrades | wave 8 | 1 in 100 |
| Good hands, six stamps at their best, looks only at its own upgrades | wave 15 | 17% |
| The same, and weighs what the enemy gets | wave 18 | 30% |
| The same, but leaves the enemy what helps it most | wave 12 | 2% |

Most parcels are good for either side, so taking what is best for yourself already keeps it from the enemy. That is why thinking about both
sides adds some ten points to thinking about your own, while getting it backwards costs nearly all of the wins.

## First run

The first run is guided: a smaller horde until the first boss, waves in a fixed order, and on wave 2 a choice between Coffee and Hard Hats.
There is no page of text. Everything explains itself once, the first time it matters: the world stops, a label points at the thing itself, and
you tap to continue. The same notes introduce what only shows up much later.

## Controls

- **Hold** (default): hold the left or right half of the screen to walk that way. The last finger down decides, and any other finger can
  press the buttons meanwhile.
- **Tilt**: lean the phone. Sensitivity and a "This is level" button.
- Keyboard, mouse and gamepad on a Mac or PC.

## Look

A toy war run by a parcel service. Rounded little people with dark outlines, blue and red, on a road that curls away over the horizon.
Everything the company touches is **cardboard, tape, stencil and labels**, and so is the whole interface.

- Meaning by colour, never broken: **blue** yours, **red** theirs, **yellow stripes** danger, **cardboard** parcels, **gold** coins.
- Four zones with four palettes, ending in a world of blank paper where only red and blue are left.
- Every model is built in code from simple shapes, so a parcel looks the same on the road, in a slot and in the catalogue.

## Sound

The road is chaos: a drum line, a funk bass and distorted guitars at 144 to 150 beats a minute, and they never let up. More layers join as
the horde gets closer, and a Special is all of it at once. The Depot is where you breathe: a slow record, half as fast and much quieter.
The interface sounds like a post room: tape, stamps, cardboard.

## Tech

Godot 4.8, Compatibility renderer, GDScript. The simulation (`game/src/core`) knows nothing about nodes or drawing: it runs at a fixed
60 steps a second in the game and as fast as it can in tests and bots, and a seed always gives the same run. The view reads its arrays
and draws crowds as instanced meshes.
