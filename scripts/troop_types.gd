extends Node

class_name TroopTypes

static var types: Dictionary = {
	# --- STARTER (2 free) ---
	"rifle": {
		"name": "🔫 Rifleman", "desc": "Schnell, günstig, solider Schaden",
		"unlock_cost": 0, "base_dmg": 8, "base_cd": 0.8, "range": 220.0,
		"color": Color(0.3, 0.7, 1.0), "ability": "none",
	},
	"spear": {
		"name": "🏹 Speerwerfer", "desc": "Starter-Fernkampf (primitiv): mittlere Reichweite, solider Schaden",
		"unlock_cost": 0, "base_dmg": 16, "base_cd": 1.1, "range": 260.0,
		"color": Color(0.7, 0.5, 0.3), "ability": "none",
	},
	"partisan": {
		"name": "🧨 Partisan", "desc": "Molotov: kurze Reichweite, hoher Schaden (später freischaltbar)",
		"unlock_cost": 150, "base_dmg": 20, "base_cd": 1.6, "range": 140.0,
		"color": Color(1.0, 0.6, 0.2), "ability": "none",
	},
	"melee": {
		"name": "⚔️ Keulenmann", "desc": "Level 1: nur Fell + Keule, 3 Schaden pro Hit, alle 3s",
		"unlock_cost": 0, "base_dmg": 3, "base_cd": 3.0, "range": 70.0,
		"color": Color(0.45, 0.35, 0.25, 1), "ability": "melee",
	},
	"stone": {
		"name": "🪨 Steinwerfer", "desc": "Starter-Fernkampf: große Reichweite, mittlerer Schaden",
		"unlock_cost": 0, "base_dmg": 14, "base_cd": 1.0, "range": 320.0,
		"color": Color(0.6, 0.6, 0.65), "ability": "none",
	},
	# --- 8 UNLOCKABLES ---
	"laser": {
		"name": "⚡ Laser-Trooper", "desc": "Hoher Schaden, große Reichweite, langsam",
		"unlock_cost": 300, "base_dmg": 35, "base_cd": 2.0, "range": 350.0,
		"color": Color(1.0, 0.3, 0.3), "ability": "none",
	},
	"drone": {
		"name": "🛸 Kampf-Drohne", "desc": "Sehr schnell, mittlerer Schaden",
		"unlock_cost": 800, "base_dmg": 15, "base_cd": 0.35, "range": 280.0,
		"color": Color(0.9, 0.8, 0.2), "ability": "none",
	},
	"sniper": {
		"name": "🎯 Sniper", "desc": "Extreme Reichweite, riesiger Schaden, sehr langsam",
		"unlock_cost": 1500, "base_dmg": 120, "base_cd": 3.5, "range": 600.0,
		"color": Color(0.6, 1.0, 0.5), "ability": "none",
	},
	"flame": {
		"name": "🔥 Flammenwerfer", "desc": "Kurze Reichweite, brennt (DoT)",
		"unlock_cost": 2500, "base_dmg": 12, "base_cd": 0.4, "range": 120.0,
		"color": Color(1.0, 0.4, 0.1), "ability": "burn",
	},
	"demo": {
		"name": "💣 Demolitionist", "desc": "Flächenschaden (AoE)",
		"unlock_cost": 4000, "base_dmg": 45, "base_cd": 2.5, "range": 250.0,
		"color": Color(1.0, 0.5, 0.8), "ability": "aoe",
	},
	"hacker": {
		"name": "👁 Signal-Hacker", "desc": "Verlangsamt Gegner",
		"unlock_cost": 6000, "base_dmg": 6, "base_cd": 1.2, "range": 300.0,
		"color": Color(0.2, 1.0, 0.9), "ability": "slow",
	},
	"dog": {
		"name": "🐕 Kriegshund", "desc": "Blitzschnell, niedriger Schaden",
		"unlock_cost": 9000, "base_dmg": 5, "base_cd": 0.2, "range": 180.0,
		"color": Color(0.7, 0.5, 0.3), "ability": "none",
	},
	"rocket": {
		"name": "☢ Raketenwerfer", "desc": "Massiver Schaden, sehr langsam",
		"unlock_cost": 15000, "base_dmg": 300, "base_cd": 5.0, "range": 400.0,
		"color": Color(0.8, 0.2, 0.9), "ability": "aoe",
	},
}

static var unlocked: Dictionary = {}
static var levels: Dictionary = {}

static func _init_types() -> void:
	if unlocked.is_empty():
		for t in types:
			unlocked[t] = types[t]["unlock_cost"] == 0
			levels[t] = 1

static func is_unlocked(t: String) -> bool:
	_init_types()
	return unlocked.get(t, false)

static func unlock(t: String) -> bool:
	_init_types()
	if unlocked.get(t, false):
		return false
	unlocked[t] = true
	return true

static func get_ability(t: String) -> String:
	return types.get(t, {}).get("ability", "none")

static func get_skill_name(t: String) -> String:
	_init_types()
	var lvl = levels.get(t, 1)
	if lvl >= 10:
		return "Mastery (Milestone)"
	elif lvl >= 5:
		return "Verstärkte Fähigkeit"
	return "—"

static func get_skill_multiplier(t: String) -> float:
	_init_types()
	var lvl = levels.get(t, 1)
	if lvl >= 10:
		return 2.0
	elif lvl >= 5:
		return 1.5
	return 1.0

static func get_stats(t: String, bonus_dmg: int = 0, cd_mult: float = 1.0) -> Dictionary:
	_init_types()
	var base = types[t]
	var lvl = levels.get(t, 1)
	var dmg = int(base["base_dmg"] * (1.0 + 0.25 * (lvl - 1))) + bonus_dmg
	var icon = ""
	# Milestone: Keulenmann bekommt ab Level 10 die Nagelkeule
	if t == "melee" and lvl >= 10:
		dmg = int(dmg * 3.0)
		icon = "🪓"
	# Ab Level 20: kommunistischer Kreuzritter
	if lvl >= 20:
		icon = "🛡️"
		base = base.duplicate()
		base["color"] = Color(0.85, 0.05, 0.05, 1)
	return {
		"dmg": dmg,
		"cd": base["base_cd"] * cd_mult,
		"range": base["range"],
		"color": base["color"],
		"milestone_icon": icon,
	}

static func level_up_cost(t: String) -> int:
	_init_types()
	return 100 * levels.get(t, 1)

static func level_up(t: String) -> void:
	_init_types()
	levels[t] = levels.get(t, 1) + 1

static func get_save_data() -> Dictionary:
	_init_types()
	return {"unlocked": unlocked, "levels": levels}

static func load_data(data: Dictionary) -> void:
	if data.has("unlocked"):
		unlocked = data["unlocked"]
	if data.has("levels"):
		levels = data["levels"]
