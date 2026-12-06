extends Node2D

class_name Wall

signal wall_destroyed
signal hp_changed(current: int, maximum: int)

@export var max_hp: int = 200
@export var slot_count: int = 5

var hp: int = 0
var slots: Array = []

@onready var sprite: ColorRect = $Sprite
@onready var hp_bar: ProgressBar = $HPBar

func _ready() -> void:
	hp = max_hp
	slots.resize(slot_count)
	slots.fill(null)
	_update_visuals()

func get_free_slot() -> int:
	for i in range(slot_count):
		if slots[i] == null:
			return i
	return -1

func place_defender(slot_index: int, defender: Defender) -> bool:
	if slot_index < 0 or slot_index >= slot_count:
		return false
	if slots[slot_index] != null:
		return false
	slots[slot_index] = defender
	add_child(defender)
	defender.position = Vector2(0, -40 - slot_index * 60)
	return true

func take_damage(amount: int) -> void:
	hp -= amount
	_update_visuals()
	if hp <= 0:
		hp = 0
		wall_destroyed.emit()

func repair(amount: int) -> void:
	hp = min(hp + amount, max_hp)
	_update_visuals()

func _update_visuals() -> void:
	hp_changed.emit(hp, max_hp)
	if hp_bar:
		hp_bar.max_value = max_hp
		hp_bar.value = hp
	var ratio = float(hp) / float(max_hp)
	if sprite:
		sprite.color = Color(0.6 * ratio + 0.2, 0.2, 0.2, 1)
