extends Node2D

class_name Wall

signal wall_destroyed
signal hp_changed(current: int, maximum: int)

@export var base_max_hp: int = 200

var max_hp: int = 200
var hp: int = 0
var slots: Array = []
var base_slot_count: int = 5

@onready var hp_bar: ProgressBar = $HPBar
@onready var castle_body: Node2D = $CastleBody
@onready var neon_edge: Line2D = $CastleBody/NeonEdge
@onready var neon_top: Line2D = $CastleBody/NeonTop
@onready var battlements: Node2D = $CastleBody/Battlements
@onready var brick_lines: Node2D = $CastleBody/BrickLines

func _ready() -> void:
	max_hp = base_max_hp
	hp = max_hp
	slots.resize(base_slot_count)
	slots.fill(null)
	_build_castle_visuals()
	_update_visuals()

func _build_castle_visuals() -> void:
	for i in range(6):
		var merlon = ColorRect.new()
		merlon.color = Color(0.22, 0.2, 0.26, 1)
		merlon.offset_left = -42.0 + i * 9.0
		merlon.offset_top = -356.0
		merlon.offset_right = merlon.offset_left + 5.0
		merlon.offset_bottom = -340.0
		battlements.add_child(merlon)
	for row in range(8):
		var line = ColorRect.new()
		line.color = Color(0.1, 0.09, 0.12, 0.8)
		line.offset_left = -42.0
		line.offset_top = -330.0 + row * 38.0
		line.offset_right = 12.0
		line.offset_bottom = line.offset_top + 2.0
		brick_lines.add_child(line)
	neon_edge.clear_points()
	neon_edge.add_point(Vector2(-42, 0))
	neon_edge.add_point(Vector2(-42, -356))
	neon_edge.add_point(Vector2(12, -356))
	neon_edge.add_point(Vector2(12, 0))
	neon_top.clear_points()
	neon_top.add_point(Vector2(-42, -356))
	neon_top.add_point(Vector2(12, -356))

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
	if castle_body:
		var body = castle_body.get_node("MainBody") as ColorRect
		if body:
			body.color = Color(0.16 * ratio + 0.05, 0.1, 0.14, 1)
