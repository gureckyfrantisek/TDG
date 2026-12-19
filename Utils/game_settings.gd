extends Node
class_name GameSettings
# Game settings definiton for type safety and intelisense

@export var game_settings = {
	"left": {
		"unit": {
			"1": "res://Units/tank.tscn",
			"2": "res://Units/base_unit.tscn",
			"3": "res://Units/pesek.tscn",
			"4": "res://Units/kamikatze.tscn",
			"5": "",
		},
		"money_per_sec": 10,
		"money_per_sec_k": 1,
		"max_money": 800,
		"input_cooldowns": true,
		"spawner_max_hp": 500,
	},
	"right": {
		"unit": {
			"1": "res://Units/tank.tscn",
			"2": "res://Units/base_unit.tscn",
			"3": "res://Units/pesek.tscn",
			"4": "res://Units/kamikatze.tscn",
			"5": "",
		},
		"money_per_sec": 10,
		"money_per_sec_k": 1,
		"max_money": 800,
		"input_cooldowns": true,
		"spawner_max_hp": 500,
	},
}
