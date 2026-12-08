extends Node

class_name GameManager

signal credits_changed(new_amount: int)
signal wave_started(wave_number: int)
signal wave_cleared(wave_number: int)
signal game_over
signal defender_cost_changed(cost: int)

@export var starting_credits: int = 100
@export var credits_per_second: float = 1.0
@export var base_defender_cost: int = 50

var credits: int = 0
var current_wave: int = 0
var game_time: float = 0.0
var is_game_over: bool = false
var defender_cost: int = 0
var player_class: String = ""

func _ready() -> void:
	credits = starting_credits
	defender_cost = base_defender_cost
	credits_changed.emit(credits)
	defender_cost_changed.emit(defender_cost)

func _process(delta: float) -> void:
	if is_game_over:
		return
	game_time += delta
	if credits_per_second > 0.0:
		credits += credits_per_second * delta
		credits_changed.emit(int(credits))

func add_credits(amount: float) -> void:
	credits += amount
	credits_changed.emit(int(credits))

func spend_credits(amount: int) -> bool:
	if credits >= amount:
		credits -= amount
		credits_changed.emit(int(credits))
		return true
	return false

func start_next_wave() -> void:
	current_wave += 1
	wave_started.emit(current_wave)

func clear_wave() -> void:
	wave_cleared.emit(current_wave)
	add_credits(20 + current_wave * 5)

func buy_defender() -> bool:
	if spend_credits(defender_cost):
		defender_cost += 10
		defender_cost_changed.emit(defender_cost)
		return true
	return false

func end_game() -> void:
	is_game_over = true
	game_over.emit()

func get_class_damage_multiplier(troop_type: String) -> float:
	match player_class:
		"rifle": return 1.5 if troop_type == "rifle" else 1.0
		"partisan": return 1.5 if troop_type == "partisan" else 1.0
		"melee": return 1.5 if troop_type == "melee" else 1.0
	return 1.0

func get_wall_damage_multiplier() -> float:
	return 0.75 if player_class == "melee" else 1.0

func apply_loaded_state(data: Dictionary) -> void:
	credits = data.get("credits", starting_credits)
	current_wave = data.get("current_wave", 0)
	credits_per_second = data.get("credits_per_second", 1.0)
	defender_cost = data.get("defender_cost", base_defender_cost)
	game_time = data.get("game_time", 0.0)
	credits_changed.emit(int(credits))
	defender_cost_changed.emit(defender_cost)
