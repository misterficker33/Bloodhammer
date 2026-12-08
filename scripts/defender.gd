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
	"rifle": "🔫", "partisan": "🧨", "melee": "⚔️", "spear": "🏹", "laser": "⚡", "drone": "🛸",
	"sniper": "🎯", "flame": "🔥", "demo": "💣", "hacker": "👁",
	"dog": "🐕", "rocket": "☢", "melee_nail": "🪓",
}

# Era visuals by wall level: caveman → medieval → modern → nanobots
static func era_for_wall_level(wall_level: int) -> Dictionary:
	if wall_level >= 700:
		return {"icon": "🤖", "body": Color(0.7, 0.75, 0.85, 1), "head": Color(0.2, 1.0, 0.9, 1), "label": "Nanobot"}
	elif wall_level >= 400:
		return {"icon": "🔫", "body": Color(0.25, 0.3, 0.2, 1), "head": Color(0.3, 0.7, 1.0, 1), "label": "Soldat"}
	elif wall_level >= 200:
		return {"icon": "🏹", "body": Color(0.4, 0.3, 0.2, 1), "head": Color(1.0, 0.7, 0.4, 1), "label": "Bogenschütze"}
	else:
		return {"icon": "🏏", "body": Color(0.45, 0.35, 0.25, 1), "head": Color(0.8, 0.6, 0.4, 1), "label": "Höhlenmensch mit Keule"}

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
	SFX.shoot()
	match ability:
		"melee":
			target.take_damage(attack_damage)
			target.apply_slow(0.5)
			VFX.spawn_explosion(target.global_position, Color(1.0, 0.4, 0.2, 1), get_tree().current_scene)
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

func setup(dmg: int, rng: float, cd: float, color: Color = Color(0.2, 0.6, 1.0), t_type: String = "rifle", wall_level: int = 1, milestone_icon: String = "") -> void:
	attack_damage = dmg
	attack_range = rng
	attack_cooldown = cd
	troop_type = t_type
	ability = TroopTypes.get_ability(t_type)
	if head:
		head.color = color
	var base = get_node_or_null("Base") as Polygon2D
	if base:
		base.color = Color(0.25, 0.27, 0.35, 1)
	if icon:
		icon.text = milestone_icon if milestone_icon != "" else TROOP_ICONS.get(t_type, "🔫")
