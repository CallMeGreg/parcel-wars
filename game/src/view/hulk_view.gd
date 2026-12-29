class_name HulkView
extends Node3D
## Draws a boss. Filled in with the bosses' models.

var view: BattleView
var boss: Boss


func _init(view_: BattleView, boss_: Boss) -> void:
	view = view_
	boss = boss_


func tick(_dt: float) -> void:
	for p in boss.parts:
		view.shadow(p.x + 0.3, -p.d - 0.3, p.hw * 2.6, p.hd * 3.0, true)


func react(_e: Array) -> void:
	pass
