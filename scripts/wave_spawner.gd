extends Node

class_name WaveSpawner

signal enemy_spawned(enemy: Enemy)

@export var spawn_interval: float = 2.0
@export var enemies_per_wave_base: int = 3
@export var spawn_x: float = 1300.0

var current_wave: int = 0
var enemies_to_spawn: int = 0
var spawn_timer: float = 0.0
var is_wave_active: bool = false

var enemy_scene: PackedScene
var spawn_y_min: float = 100.0
var spawn_y_max: float = 620.0

func _ready() -> void:
	enemy_scene = preload("res://scenes/enemy.tscn")

func _process(delta: float) -> void:
	if not is_wave_active or enemies_to_spawn <= 0:
		return
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_enemy()
		spawn_timer = spawn_interval

func start_wave(wave_number: int) -> void:
	current_wave = wave_number
	enemies_to_spawn = enemies_per_wave_base + wave_number * 2
	if wave_number % 10 == 0:
		enemies_to_spawn = 1  # Boss wave
	is_wave_active = true
	spawn_timer = 0.5

func is_boss_wave(wave_number: int) -> bool:
	return wave_number == 5 or wave_number % 10 == 0

func is_mini_boss(wave_number: int) -> bool:
	return wave_number == 5

func spawn_enemy() -> void:
	var enemy: Enemy = enemy_scene.instantiate()
	var boss = is_boss_wave(current_wave)
	var mini = is_mini_boss(current_wave)
	var hp = (60 + current_wave * 20) if mini else ((200 + current_wave * 60) if boss else (5 + current_wave * 3))
	var speed = (20.0) if boss or mini else (30.0 + current_wave * 3.0)
	var dmg = (15 + current_wave * 3) if mini else ((50 + current_wave * 5) if boss else (5 + current_wave * 2))
	var reward = (50 + current_wave * 10) if mini else ((200 + current_wave * 20) if boss else (5 + current_wave))
	enemy.setup(hp, speed, dmg, reward)
	enemy.setup_visual(current_wave)
	if boss:
		enemy.setup_visual(99)  # max elite look
		enemy.scale = Vector2(3.0, 3.0)
	elif mini:
		enemy.setup_visual(5)
		enemy.scale = Vector2(2.0, 2.0)
	enemy.add_to_group("enemies")
	get_tree().current_scene.add_child(enemy)
	enemy.global_position = Vector2(spawn_x, randf_range(spawn_y_min, spawn_y_max))
	enemies_to_spawn -= 1
	enemy_spawned.emit(enemy)

func wave_cleared() -> void:
	is_wave_active = false
	enemies_to_spawn = 0
