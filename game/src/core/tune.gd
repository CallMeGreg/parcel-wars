class_name Tune
## The curves behind the difficulty, in one place. tools/balance plays thousands of runs against them.


## Health of a plain grunt.
static func foe_hp(wave: int) -> float:
	var w := wave - 1
	return (2.0 + 0.33 * w + 0.012 * w * w) * _late(wave)


## From Overnight on both belts count for more, and the horde keeps pace with that. It climbs evenly, so no single wave is a wall.
static func _late(wave: int) -> float:
	return [1.08, 1.16, 1.24, 1.30, 1.20, 1.10, 1.48, 1.85, 2.15, 1.55][clampi(wave - 11, 0, 9)] if wave >= 11 else 1.0


## How many of them a wave brings before parcels and recipes change it.
static func crowd(wave: int) -> float:
	var w := wave - 1
	return (40.0 + 18.0 * w - 0.28 * w * w) * (0.88 if wave in [3, 4] else 1.0)


## Damage a second of a squad that is keeping up. Parcels, couriers, barrels and bosses are measured in seconds of it.
static func pace(wave: int) -> float:
	return (10.0 + 5.1 * (mini(wave, 10) - 1)) * pow(1.078, maxi(wave - 10, 0)) * lerpf(1.0, _late(wave), 0.85)


static func parcel_hp(wave: int) -> float:
	# In seconds of a good squad's fire. Late parcels are so tough that opening all of them means letting the horde come.
	return pace(wave) * (1.6 if wave <= 3 else [2.4, 3.1, 4.2, 5.0][Content.zone(wave)])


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
	return 5 + wave / 5 + (4 if Content.BOSS_WAVES.has(wave) else 0)
