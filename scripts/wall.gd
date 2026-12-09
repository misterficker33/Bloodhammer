extends Node2D

class_name Wall

signal wall_destroyed
signal hp_changed(current: int, maximum: int)
signal level_changed(new_level: int)

@export var base_max_hp: int = 200

const MAX_LEVEL: int = 1000
const LEVEL_HP_BONUS: int = 25

var max_hp: int = 200
var hp: int = 0
var level: int = 1
var slots: Array = []
var base_slot_count: int = 5

@onready var hp_bar: ProgressBar = $HPBar
@onready var visuals: Node2D = $Visuals

func _ready() -> void:
	max_hp = base_max_hp
	hp = max_hp
	slots.resize(base_slot_count)
	slots.fill(null)
	_build_visuals()
	_update_visuals()

func upgrade_level() -> bool:
	if level >= MAX_LEVEL:
		return false
	level += 1
	max_hp = base_max_hp + (level - 1) * LEVEL_HP_BONUS
	hp = max_hp
	_build_visuals()
	_update_visuals()
	_play_upgrade_effect()
	level_changed.emit(level)
	return true

func _play_upgrade_effect() -> void:
	VFX.screen_shake(10.0, 0.4)
	VFX.spawn_explosion(global_position + Vector2(0, -200), Color(1, 0.85, 0.3, 1), get_tree().current_scene)
	VFX.spawn_explosion(global_position + Vector2(-20, -100), Color(1, 0.2, 0.2, 1), get_tree().current_scene)
	var tween = create_tween()
	tween.tween_property(visuals, "scale", Vector2(1.15, 1.15), 0.15)
	tween.tween_property(visuals, "scale", Vector2(1.0, 1.0), 0.25)

func _visual_tier() -> int:
	# Early game: new look every 5 levels up to 25; afterwards every 200 levels
	if level <= 25:
		return mini(5, 1 + (level - 1) / 5)
	return mini(5, 1 + (level - 1) / 200)

func _build_visuals() -> void:
	for child in visuals.get_children():
		child.queue_free()
	_add_shelter()
	match _visual_tier():
		1: _build_sandbags()
		2: _build_wood()
		3: _build_stone()
		4: _build_metal()
		5: _build_cyber()
	if level >= 5:
		_add_spikes()

func _add_rect(parent: Node2D, x: float, y: float, w: float, h: float, color: Color) -> ColorRect:
	var r = ColorRect.new()
	r.offset_left = x
	r.offset_top = y
	r.offset_right = x + w
	r.offset_bottom = y + h
	r.color = color
	parent.add_child(r)
	return r

func _add_neon_line(points: Array, color: Color, width: float = 3.0) -> Line2D:
	var line = Line2D.new()
	line.default_color = color
	line.width = width
	for p in points:
		line.add_point(p)
	visuals.add_child(line)
	return line

func _build_sandbags() -> void:
	# Level 1: sand wall (shelter is drawn separately in _build_visuals)
	for row in range(4):
		var off = (row % 2) * 8.0
		for i in range(4):
			_add_rect(visuals, -40 + i * 18 + off, -20 - row * 16, 16, 14, Color(0.55, 0.45, 0.28, 1))
	_add_neon_line([Vector2(-40, -84), Vector2(34, -84)], Color(1, 0.8, 0.4, 0.6), 2.0)
	_add_flag()

func _add_shelter() -> void:
	# Simple hut/shelter behind the wall (left side)
	var hut = Polygon2D.new()
	hut.polygon = PackedVector2Array(Vector2(-110, 0), Vector2(-110, -50), Vector2(-75, -80), Vector2(-40, -50), Vector2(-40, 0))
	hut.color = Color(0.4, 0.3, 0.18, 1)
	visuals.add_child(hut)
	var door = ColorRect.new()
	door.offset_left = -85
	door.offset_top = -30
	door.offset_right = -65
	door.offset_bottom = 0
	door.color = Color(0.15, 0.1, 0.06, 1)
	visuals.add_child(door)

func _build_wood() -> void:
	# Level 2: wooden palisade
	_add_rect(visuals, -30, -160, 60, 160, Color(0.35, 0.22, 0.12, 1))
	for i in range(5):
		_add_rect(visuals, -30 + i * 13, -178, 8, 24, Color(0.42, 0.28, 0.15, 1))
	_add_neon_line([Vector2(-30, -178), Vector2(30, -178)], Color(1, 0.7, 0.3, 0.7), 2.0)
	_add_flag()

func _build_stone() -> void:
	# Level 3: stone wall with battlements
	_add_rect(visuals, -30, -260, 60, 260, Color(0.25, 0.24, 0.28, 1))
	for row in range(7):
		_add_rect(visuals, -30, -250 + row * 36, 60, 2, Color(0.15, 0.14, 0.18, 0.9))
	for i in range(5):
		_add_rect(visuals, -34 + i * 13, -276, 8, 18, Color(0.3, 0.29, 0.34, 1))
	_add_neon_line([Vector2(-34, -276), Vector2(32, -276)], Color(1, 0.3, 0.3, 0.8), 2.5)
	_add_flag()

func _build_metal() -> void:
	# Level 4: armored metal plates
	_add_rect(visuals, -32, -300, 64, 300, Color(0.3, 0.32, 0.38, 1))
	for row in range(4):
		for col in range(2):
			_add_rect(visuals, -32 + col * 32, -290 + row * 72, 30, 70, Color(0.36, 0.38, 0.45, 1))
	_add_neon_line([Vector2(-32, 0), Vector2(-32, -300), Vector2(32, -300), Vector2(32, 0)], Color(0.3, 0.8, 1.0, 0.9), 3.0)
	_add_flag()

func _build_cyber() -> void:
	# Level 5: full cyber base with towers + heavy neon
	_add_rect(visuals, -30, -320, 60, 320, Color(0.14, 0.13, 0.2, 1))
	_add_rect(visuals, -44, -360, 14, 360, Color(0.18, 0.17, 0.25, 1))
	_add_rect(visuals, 30, -360, 14, 360, Color(0.18, 0.17, 0.25, 1))
	for row in range(8):
		_add_rect(visuals, -44, -350 + row * 42, 88, 2, Color(0.08, 0.08, 0.13, 0.9))
	for i in range(6):
		_add_rect(visuals, -44 + i * 15, -376, 9, 18, Color(0.2, 0.19, 0.28, 1))
	_add_neon_line([Vector2(-44, 0), Vector2(-44, -376)], Color(1, 0.15, 0.15, 1), 3.0)
	_add_neon_line([Vector2(44, 0), Vector2(44, -376)], Color(1, 0.15, 0.15, 1), 3.0)
	_add_neon_line([Vector2(-44, -376), Vector2(44, -376)], Color(1, 0.2, 0.2, 1), 3.0)
	_add_neon_line([Vector2(-30, -320), Vector2(30, -320)], Color(0.2, 0.9, 1.0, 0.8), 2.0)
	_add_flag()

func _add_spikes() -> void:
	# Nagelbrett: spikes in front of the wall, damage enemies on reach
	var spike_rows = 2 if level >= 10 else 1
	for row in range(spike_rows):
		for i in range(5):
			var spike = Polygon2D.new()
			var base_y = 10.0 + row * 14.0
			var x = 6.0 + i * 10.0
			spike.polygon = PackedVector2Array(Vector2(x, base_y), Vector2(x + 4, base_y - 16), Vector2(x + 8, base_y))
			spike.color = Color(0.75, 0.75, 0.8, 1) if level >= 10 else Color(0.5, 0.45, 0.4, 1)
			visuals.add_child(spike)

func spike_damage() -> int:
	# Nagelbrett damage when enemies reach the wall
	if level >= 10:
		return 60
	elif level >= 5:
		return 25
	return 0

func _add_flag() -> void:
	_add_rect(visuals, -17, -440, 4, 100, Color(0.6, 0.6, 0.65, 1))
	_add_rect(visuals, -13, -440, 70, 44, Color(0.85, 0.05, 0.05, 1))
	var label = Label.new()
	label.text = "☭"
	label.offset_left = -9
	label.offset_top = -438
	label.offset_right = 53
	label.offset_bottom = -398
	label.horizontal_alignment = 1
	label.vertical_alignment = 1
	label.add_theme_font_size_override("font_size", 30)
	label.add_theme_color_override("font_color", Color(1, 0.85, 0.3, 1))
	visuals.add_child(label)

func apply_upgrades(extra_slots: int, hp_bonus: int) -> void:
	max_hp = base_max_hp + (level - 1) * LEVEL_HP_BONUS + hp_bonus
	hp = min(hp + hp_bonus, max_hp)
	hp = min(hp, max_hp)
	var new_count = base_slot_count + extra_slots
	if new_count > slots.size():
		slots.resize(new_count)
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
	# Truppen stehen HINTER der Mauer (in der Festung), schießen über sie hinweg
	defender.position = Vector2(-55, -40 - slot_index * 55)
	return true

func take_damage(amount: int) -> void:
	hp -= amount
	SFX.hit_wall()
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
