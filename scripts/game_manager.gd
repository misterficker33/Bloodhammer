extends Node

class_name GameManager

signal credits_changed(new_amount: int)
signal wave_started(wave_number: int)
signal wave_cleared(wave_number: int)

@export var starting_credits: int = 100
@export var credits_per_second: float = 0.0

var credits: int = 0
var current_wave: int = 0
var game_time: float = 0.0

func _ready() -> void:
	credits = starting_credits
	credits_changed.emit(credits)

func _process(delta: float) -> void:
	game_time += delta
	if credits_per_second > 0.0:
		add_credits(int(credits_per_second * delta * 60))

func add_credits(amount: int) -> void:
	credits += amount
	credits_changed.emit(credits)

func spend_credits(amount: int) -> bool:
	if credits >= amount:
		credits -= amount
		credits_changed.emit(credits)
		return true
	return false

func start_next_wave() -> void:
	current_wave += 1
	wave_started.emit(current_wave)

func clear_wave() -> void:
	wave_cleared.emit(current_wave)
