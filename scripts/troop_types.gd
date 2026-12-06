extends Node

class_name TroopTypes

static var types: Dictionary = {
	"rifle": {
		"name": "🔫 Rifleman", "desc": "Schnell, günstig, mittlerer Schaden",
		"unlock_cost": 0, "base_dmg": 8, "base_cd": 0.8, "range": 220.0, "color": Color(0.3, 0.7, 1.0),
	},
	"laser": {
		"name": "⚡ Laser", "desc": "Langsam, hoher Schaden, große Reichweite",
		"unlock_cost": 300, "base_dmg": 35, "base_cd": 2.0, "range": 350.0, "color": Color(1.0, 0.3, 0.3),
	},
	"drone": {
		"name": "🛸 Drone", "desc": "Mittlerer Schaden, automatisch, sehr schnell",
		"unlock_cost": 800, "base_dmg": 15, "base_cd": 0.35, "range": 280.0, "color": Color(0.9, 0.8, 0.2),
	},
}

static var unlocked: Dictionary = {"rifle": true, "laser": false, "drone": false}
static var levels: Dictionary = {"rifle": 1, "laser": 1, "drone": 1}

static func is_unlocked(t: String) -> bool:
	return unlocked.get(t, false)

static func unlock(t: String) -> bool:
	if unlocked.get(t, false):
		return false
	unlocked[t] = true
	return true

static func get_stats(t: String, bonus_dmg: int = 0, cd_mult: float = 1.0) -> Dictionary:
	var base = types[t]
	var lvl = levels.get(t, 1)
	return {
		"dmg": int(base["base_dmg"] * (1.0 + 0.25 * (lvl - 1))) + bonus_dmg,
		"cd": base["base_cd"] * cd_mult,
		"range": base["range"],
		"color": base["color"],
	}

static func level_up_cost(t: String) -> int:
	return 100 * levels.get(t, 1)

static func level_up(t: String) -> void:
	levels[t] = levels.get(t, 1) + 1

static func get_save_data() -> Dictionary:
	return {"unlocked": unlocked, "levels": levels}

static func load_data(data: Dictionary) -> void:
	if data.has("unlocked"):
		unlocked = data["unlocked"]
	if data.has("levels"):
		levels = data["levels"]
