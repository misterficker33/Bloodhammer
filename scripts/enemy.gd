extends CharacterBody2D

class_name Enemy

signal died(enemy: Enemy)
signal reached_wall(enemy: Enemy)

@export var max_hp: int = 30
@export var speed: float = 40.0
@export var damage_to_wall: int = 10
@export var credit_reward: int = 5

var hp: int = 0
var is_dead: bool = false
var slow_timer: float = 0.0
var burn_timer: float = 0.0
var burn_dps: int = 0

@onready var hp_bar: ProgressBar = $HPBar
@onready var sprite: ColorRect = $Sprite

func _ready() -> void:
	hp = max_hp
	_update_hp_bar()

func setup(enemy_max_hp: int, enemy_speed: float, enemy_damage: int, reward: int) -> void:
	max_hp = enemy_max_hp
	hp = max_hp
	speed = enemy_speed
	damage_to_wall = enemy_damage
	credit_reward = reward
	_update_hp_bar()

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	var current_speed = speed
	if slow_timer > 0.0:
		slow_timer -= delta
		current_speed *= 0.5
	if burn_timer > 0.0:
		burn_timer -= delta
		hp -= burn_dps * delta
		if hp <= 0:
			die()
			return
	velocity.x = -current_speed
	move_and_slide()

func take_damage(amount: int) -> void:
	if is_dead:
		return
	hp -= amount
	_update_hp_bar()
	if hp <= 0:
		die()

func apply_slow(duration: float) -> void:
	slow_timer = max(slow_timer, duration)

func apply_burn(dps: int, duration: float) -> void:
	burn_dps = max(burn_dps, dps)
	burn_timer = max(burn_timer, duration)

func die() -> void:
	if is_dead:
		return
	is_dead = true
	VFX.spawn_explosion(global_position, Color(1.0, 0.3, 0.1, 1), get_tree().current_scene)
	died.emit(self)
	queue_free()

func reach_wall() -> void:
	if is_dead:
		return
	reached_wall.emit(self)
	die()

func _update_hp_bar() -> void:
	if hp_bar:
		hp_bar.max_value = max_hp
		hp_bar.value = hp
