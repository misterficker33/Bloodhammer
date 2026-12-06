extends Node2D

class_name Wall

signal wall_destroyed
signal hp_changed(current: int, maximum: int)

@export var base_max_hp: int = 200

var max_hp: int = 200
var hp: int = 0
var slots: Array = []
var base_slot_count: int = 5

@onready var sprite: ColorRect = $Sprite
@onready var hp_bar: ProgressBar = $HPBar

func _ready() -> void:
	max_hp = base_max_hp
	hp = max_hp
	slots.resize(base_slot_count)
	slots.fill(null)
	_update_visuals()

func apply_upgrades(extra_slots: int, hp_bonus: int) -> void:
	max_hp = base_max_hp + hp_bonus
	hp = min(hp + hp_bonus, max_hp)
	var new_count = base_slot_count + extra_slots
	if new_count > slots.size():
		slots.resize(new_count)
		for i in range(slots.size()):
			if i >= new_count:
				slots[i] = null
	_update_visuals()

func get_free_slot() -> int:
	for i in range(slots.size()):
		if slots[i] == null:
			return i
	return -1

func place_defender(slot_index: int, defender: Defender) -> bool:
	if slot_index < 0 or slot_index >= slots.size():
		return false
	if slots[slot_index] != null:
		return false
	slots[slot_index] = defender
	add_child(defender)
	defender.position = Vector2(0, -40 - slot_index * 60)
	return true

func take_damage(amount: int) -> void:
	hp -= amount
	VFX.screen_shake(6.0 + amount * 0.3, 0.25)
	VFX.spawn_explosion(global_position + Vector2(15, -100), Color(1.0, 0.6, 0.1, 1), get_tree().current_scene)
	_update_visuals()
	if hp <= 0:
		hp = 0
		wall_destroyed.emit()

func repair(amount: int) -> void:
	hp = min(hp + amount, max_hp)
	_update_visuals()

func restore(hp_value: int, max_value: int) -> void:
	max_hp = max_value
	hp = hp_value
	_update_visuals()

func _update_visuals() -> void:
	hp_changed.emit(hp, max_hp)
	if hp_bar:
		hp_bar.max_value = max_hp
		hp_bar.value = hp
	var ratio = float(hp) / float(max_hp) if max_hp > 0 else 0.0
	if sprite:
		sprite.color = Color(0.6 * ratio + 0.2, 0.2, 0.2, 1)
