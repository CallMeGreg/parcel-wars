# Total Chaos: design

> **Pick your lane. They get the other one.**

Everyone knows the ad: a little soldier on a bridge, a horde in one lane, crates and "+1" gates in the others. Total Chaos keeps the
one thing that ad gets right, that you can only shoot what you stand in front of, and adds the rule that turns it into a strategy
game: **what you don't take, they take.**

TOTAL CHAOS is a delivery company. It supplies both sides of the same war and does not care who signs. Every parcel you leave on the
road is forwarded to the horde, and the next wave turns up wearing it.

## Pillars

1. **One thumb, one decision.** The only verb is where you stand. Everything else follows from it.
2. **Chaos doesn't pick sides.** Every rule applies to whoever it touches. Gates multiply anyone. Barrels hurt anyone. A parcel does the
   same thing on your belt as on theirs, so one sentence teaches both halves of the game.
3. **Everything comes back.** What you leave behind returns with interest. The last boss is built out of it.
4. **Small now, large later.** No rule is ever replaced. The same few rules get higher stakes.

## The minute: a wave

The squad walks up a three-lane road and fires straight ahead on its own. You hold left or right.

| On the road | What it does | Whoever gets there first |
|---|---|---|
| **Gate** `+3` | Adds people. Shots raise the number. | If the horde walks through it, *they* get the people. |
| **Gate** `-4` | Takes people away. Shots raise it too, past zero. | Leave it to the horde and it takes *theirs*. Shooting it is a mistake. |
| **Parcel** | Has a number. Shoot it to zero to sign for it. | If it passes you, a courier drone picks it up and flies it to them. |
| **Courier drone** | Carries the parcel up the road. | Shoot it down and nobody gets the parcel. |
| **Barrel** | Explodes when shot. | Hurts everything nearby, on both sides. |
| **Divider** | A wall between lanes. | Once it reaches you, you live with your lane. |
| **Steamroller** | Cannot be stopped. | Flattens anyone in its lane. |
| **Coin crate** | Coins. | |

The number over the squad is health and firepower in one: one touch, one person. Firepower grows more slowly than the head count, so a
big squad is wide and safe rather than simply unstoppable, and a small one is not doomed.

**Total Chaos** is the one button. Kills fill it. It is a big, loud, short burst that belongs to your captain.

## The hour: a run

Twenty waves in four zones, a boss every fifth. Between waves you stand in the **Depot**.

| Zone | Waves | Look | What changes |
|---|---|---|---|
| **First Class** | 1-5 | Sunny sea bridge | Their belt has **2** places. |
| **Express** | 6-10 | Desert highway at sunset | **3** places. Faster road, dividers, red tags. |
| **Overnight** | 11-15 | Neon city, rain | **4** places. Triple deliveries: one for you, two for them. |
| **Dead Letter** | 16-20 | A pale world of undelivered paper | **5** places. Everything at once. |

### Two belts

Both sides carry parcels on a belt with a few places. A second copy of a parcel raises its level, up to three.

- **Yours** starts with 4 places and gains one after each boss. You choose what stays.
- **Theirs** is a queue. When it is full, the newest parcel pushes the oldest off the end.

That queue is the heart of the late game. Leaving something harmless is not only harmless: it pushes something dangerous out. The
**Empty Box** does nothing at all, reads like a joke on wave 2, and is one of the best things you can leave behind on wave 18.

### The Depot

Before every wave you see the **manifest**: the name of the wave and exactly which parcels are coming. The thinking happens here,
calmly; the road is where you carry it out.

- **Shelf**: three parcels for coins. From Express on, one can carry a **red tag**: buy it or they will.
- **Hire**: people for coins.
- **Shuffle**: a new shelf, dearer each time.
- **Counter**: now and then one service: raise a parcel a level, take one off *their* belt, add a place to yours.
- **Selling** a parcel pays coins and sends it to them. **Binning** it pays nothing, and nobody gets it.

### Why early choices are light and late ones are heavy

| | Early | Late |
|---|---|---|
| Their belt | 2 places, level 1 | 5 places, level 2-3 |
| Parcels per delivery | 2: one each | 3: one for you, two for them |
| Leftovers | a nuisance | combine with each other |
| Your belt | room for everything | every pick replaces something, and what you sell goes to them |
| Boss | a machine | everything on their belt |

## Parcels

One sentence each, true for whoever holds it. Each run draws a **catalogue** of about a dozen from the unlocked pool, so the same
names keep coming back and can be planned around. The full list with numbers is in `game/src/core/content.gd` and in the in-game
Catalogue.

- **Wanted by both**: Coffee, Hard Hats, Dumbbells, Now Hiring, Nesting Dolls, Bandages, Better Offer, Clover.
- **Better on your belt**: Fireworks, Hot Sauce, Ice Pops, Boxing Gloves, Knitting Needles, Bouncy Balls.
- **Good to leave**: Empty Box, Party Hats, Magnet, Goose.
- **It depends**: Dynamite, Bricks, Jumbo Size, Megaphone.
- **Mail-order help** (a unit, not a rule): Marksman, Muscle, Helicopter, Goose.
- **Belt tricks**: Mirror, Priority Sticker, Ticking Parcel, Chain Letter.

Some conversations between the two belts that nobody has to be told about:

- *Party Hats* and *Nesting Dolls* on their belt: twice the falls, a coin each.
- *Dynamite* on their belt is a gift at thirty metres and a disaster at two.
- *Now Hiring* on theirs feeds *Better Offer* on yours.
- The *Goose* attacks whoever is nearest. On their belt it starts on their side.

What they carry is visible. If you leave them hard hats, three hundred red helmets come over the hill.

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

### Bosses

1. **The Forklift** (5) hides behind a stack of crates and charges down a lane.
2. **The Convoy** (10): three trucks in three lanes, each with its own trouble. You decide the order.
3. **The Carrier** (15): a drone the size of a house. It steals parcels *from your belt*; shoot the thief to get it back.
4. **Return to Sender** (20): built from the parcels you refused. Whatever is on their belt that day, it uses.

## The month: meta progression

- **Loyalty card.** Every wave you clear punches one hole. Five holes: pick one of two **stamps** to keep for good. They get the other
  one, for your next run only. No currency, no grind screen, and no run without progress.
- **Stamps** go on your envelope before a run. Places are limited, duplicates raise a stamp's level, so a collection is not a power bar
  but a set of plans. Some are plain (start with more people), some are strategic (*Junk Mail*: an Empty Box takes two places on their
  belt).
- **Captains.** Each has a starting parcel, a trait and a different Total Chaos. They unlock by reaching milestones.
- **Catalogue.** A dozen parcels at first, the rest arrive in small batches as you get further. Complexity is earned.
- **Chaos levels.** Every win unlocks the next: one more rule against you, eight in all.

## Difficulty

Twenty waves should be rare and earned. Targets, checked by bots that play the real simulation (`tools/balance`):

| Who | Reaches | Clears wave 20 |
|---|---|---|
| First run, picks at random | wave 5-8 | never |
| Good hands, no stamps, takes what helps *them* only | wave 11-14 | about 1 in 50 |
| Good hands, full album, thinks about one belt | wave 14-17 | about 1 in 8 |
| Good hands, full album, thinks about both belts | wave 17-20 | about 1 in 3 |

The gap between the last two rows is the point of the game.

## First run

The first three waves teach by doing, one idea each, with no page of text: hold to move; shoot a parcel; look what they are wearing.
Everything later explains itself once, on a note, the first time it appears.

## Controls

- **Hold** (default): hold the left or right half of the screen to walk that way. The last finger down wins.
- **Tilt**: lean the phone. Sensitivity and a "this is level" button.
- Keyboard, mouse and gamepad on a Mac or PC.

## Look

A toy war run by a parcel service. Rounded little people with dark outlines, blue and red, on a road that curls away over the horizon.
Everything the company touches is **cardboard, tape, stencil and labels**, and so is the whole interface.

- Meaning by colour, never broken: **blue** yours, **red** theirs, **yellow stripes** danger, **cardboard** parcels, **gold** coins.
- Four zones with four palettes, ending in a world of blank paper where only red and blue are left.
- Every model is built in code from simple shapes, so a parcel looks the same on the road, on a belt and in the catalogue.

## Sound

A drum line with a funk bass. Layers join as the horde gets closer, everything drops out when the parcel arrives, and Total Chaos is
all of it at once. The horde marches on the beat. The interface sounds like a post room: tape, stamps, cardboard.

## Tech

Godot 4.8, Compatibility renderer, GDScript. The simulation (`game/src/core`) knows nothing about nodes or drawing: it runs at a fixed
60 steps a second in the game and as fast as it can in tests and bots, and a seed always gives the same run. The view reads its arrays
and draws crowds as instanced meshes.
