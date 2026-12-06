extends Node

class_name UpgradeManager

signal upgrade_purchased(upgrade_id: String, new_level: int)

var upgrades: Dictionary = {
	"damage": {"name": "🔫 Damage", "desc": "+5 dmg per defender", "base_cost": 75, "max_level": 10, "level": 0},
	"wall_hp": {"name": "🧱 Wall HP", "desc": "+50 max wall HP", "base_cost": 100, "max_level": 10, "level": 0},
	"attack_speed": {"name": "⚡ Attack Speed", "desc": "-10% cooldown", "base_cost": 80, "max_level": 5, "level": 0},
	"extra_slot": {"name": "➕ Extra Slot", "desc": "+1 defender slot", "base_cost": 200, "max_level": 3, "level": 0},
	"tribute": {"name": "💰 Tribute Bonus", "desc": "+50% island tribute", "base_cost": 150, "max_level": 5, "level": 0},
}

func get_cost(upgrade_id: String) -> int:
	var u = upgrades[upgrade_id]
	return int(u["base_cost"] * pow(1.6, u["level"]))

func can_afford(upgrade_id: String, credits: int) -> bool:
	var u = upgrades[upgrade_id]
	return u["level"] < u["max_level"] and credits >= get_cost(upgrade_id)

func purchase(upgrade_id: String) -> bool:
	var u = upgrades[upgrade_id]
	if u["level"] >= u["max_level"]:
		return false
	u["level"] += 1
	upgrade_purchased.emit(upgrade_id, u["level"])
	return true

func get_damage_bonus() -> int:
	return upgrades["damage"]["level"] * 5

func get_wall_hp_bonus() -> int:
	return upgrades["wall_hp"]["level"] * 50

func get_cooldown_multiplier() -> float:
	return pow(0.9, upgrades["attack_speed"]["level"])

func get_extra_slots() -> int:
	return upgrades["extra_slot"]["level"]

func get_tribute_multiplier() -> float:
	return 1.0 + 0.5 * upgrades["tribute"]["level"]

func get_save_data() -> Dictionary:
	var data = {}
	for key in upgrades:
		data[key] = upgrades[key]["level"]
	return data

func load_data(data: Dictionary) -> void:
	for key in data:
		if upgrades.has(key):
			upgrades[key]["level"] = data[key]
