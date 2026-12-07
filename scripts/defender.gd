extends Node2D

class_name Defender

@export var attack_damage: int = 10
@export var attack_range: float = 200.0
@export var attack_cooldown: float = 1.0

var cooldown_timer: float = 0.0
var troop_type: String = "rifle"

@onready var head: ColorRect = $Head
@onready var icon: Label = $Icon

const TROOP_ICONS: Dictionary = {
	"rifle": "🔫", "partisan": "🧨", "laser": "⚡", "drone": "🛸",
	"sniper": "🎯", "flame": "🔥", "demo": "💣", "hacker": "👁",
	"dog": "🐕", "rocket": "☢",
}

func _process(delta: float) -> void:
	cooldown_timer -= delta
	if cooldown_timer <= 0.0:
		var target = find_target()
		if target:
			attack(target)
			cooldown_timer = attack_cooldown

func find_target() -> Enemy:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var closest: Enemy = null
	var closest_dist: float = attack_range
	for enemy in enemies:
		if enemy.is_dead:
			continue
		var dist = global_position.distance_to(enemy.global_position)
		if dist < closest_dist and enemy.global_position.x > global_position.x:
			closest = enemy
			closest_dist = dist
	return closest

var ability: String = "none"

func attack(target: Enemy) -> void:
	match ability:
		"aoe":
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if not enemy.is_dead and global_position.distance_to(enemy.global_position) < 80.0:
					enemy.take_damage(attack_damage)
				VFX.spawn_explosion(enemy.global_position, Color(1.0, 0.5, 0.1, 1), get_tree().current_scene)
		"slow":
			target.take_damage(attack_damage)
			target.apply_slow(1.5)
		"burn":
			target.take_damage(attack_damage)
			target.apply_burn(int(attack_damage * 0.5) + 3, 2.0)
		_:
			target.take_damage(attack_damage)
	if ability != "aoe":
		VFX.spawn_explosion(global_position + Vector2(10, -12), Color(0.3, 0.8, 1.0, 1), get_tree().current_scene)
		_shoot_beam(target)
	_flash()

func _shoot_beam(target: Enemy) -> void:
	var line = Line2D.new()
	line.default_color = Color(0.4, 0.9, 1.0, 0.9)
	line.width = 2.5
	line.add_point(Vector2(10, -30))
	line.add_point(target.global_position - global_position + Vector2(10, -30))
	get_tree().current_scene.add_child(line)
	var tween = line.create_tween()
	tween.tween_property(line, "modulate:a", 0.0, 0.15)
	tween.tween_callback(line.queue_free)

func _flash() -> void:
	if head:
		var base_color = head.color
		head.color = Color(1.0, 1.0, 1.0, 1)
		await get_tree().create_timer(0.08).timeout
		if head:
			head.color = base_color

func setup(dmg: int, rng: float, cd: float, color: Color = Color(0.2, 0.6, 1.0), t_type: String = "rifle") -> void:
	attack_damage = dmg
	attack_range = rng
	attack_cooldown = cd
	troop_type = t_type
	ability = TroopTypes.get_ability(t_type)
	if head:
		head.color = color
	if icon:
		icon.text = TROOP_ICONS.get(t_type, "🔫")
