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
	is_wave_active = true
	spawn_timer = 0.5

func spawn_enemy() -> void:
	var enemy: Enemy = enemy_scene.instantiate()
	var hp = 20 + current_wave * 10
	var speed = 30.0 + current_wave * 3.0
	var dmg = 5 + current_wave * 2
	var reward = 5 + current_wave
	enemy.setup(hp, speed, dmg, reward)
	enemy.setup_visual(current_wave)
	enemy.add_to_group("enemies")
	get_tree().current_scene.add_child(enemy)
	enemy.global_position = Vector2(spawn_x, randf_range(spawn_y_min, spawn_y_max))
	enemies_to_spawn -= 1
	enemy_spawned.emit(enemy)

func wave_cleared() -> void:
	is_wave_active = false
	enemies_to_spawn = 0
