class_name Tune
## The curves behind the difficulty, in one place. tools/balance plays thousands of runs against them.


## Health of a plain grunt.
static func foe_hp(wave: int) -> float:
	var w := wave - 1
	return 2.0 + 0.33 * w + 0.012 * w * w


## How many of them a wave brings before parcels and recipes change it.
static func crowd(wave: int) -> float:
	var w := wave - 1
	return 40.0 + 18.0 * w - 0.28 * w * w


## Damage a second of a squad that is keeping up. Parcels, couriers, barrels and bosses are measured in seconds of it.
static func pace(wave: int) -> float:
	return (10.0 + 5.1 * (mini(wave, 10) - 1)) * pow(1.078, maxi(wave - 10, 0))


static func parcel_hp(wave: int) -> float:
	return pace(wave) * (1.6 if wave <= 3 else 2.3)


static func courier_hp(wave: int) -> float:
	return pace(wave) * 1.15


## People a plain gate offers.
static func gate(wave: int) -> int:
	return roundi(1.0 + wave * 0.12)


## Shots for one more on a gate.
static func gate_need(wave: int) -> float:
	return 7.0 + 2.3 * wave


## The highest a gate can be shot up to.
static func gate_top(value: int, wave: int) -> int:
	if value < 0:
		return 1 + wave / 5
	return value * 2


## Kills to fill Total Chaos.
static func meter(wave: int) -> float:
	return 42.0 + 7.0 * wave


## Seconds from the first step to the last of them arriving.
static func length(wave: int) -> float:
	return minf(21.0 + wave * 2.4, 47.0)


## Coins for clearing a wave.
static func wage(wave: int) -> int:
	return 5 + wave / 4 + (6 if Content.BOSS_WAVES.has(wave) else 0)
