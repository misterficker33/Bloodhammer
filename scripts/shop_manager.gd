extends Node

class_name ShopManager

signal item_purchased(item_id: String)

var items: Dictionary = {
	"ammo": {"name": "📦 Better Ammo", "desc": "+25% Defender-Schaden", "cost": 200, "owned": false},
	"plating": {"name": "🧱 Wall Plating", "desc": "+100 Wall max HP", "cost": 250, "owned": false},
	"magnet": {"name": "🧲 Credit Magnet", "desc": "+50% Insel-Tribute", "cost": 300, "owned": false},
	"boots": {"name": "🥾 Fast Boots", "desc": "-20% Angriffs-Cooldown", "cost": 350, "owned": false},
	"core": {"name": "🔥 Reactor Core", "desc": "+50% Kredite pro Kill", "cost": 600, "owned": false},
}

func can_afford(item_id: String, credits: int) -> bool:
	return not items[item_id]["owned"] and credits >= items[item_id]["cost"]

func purchase(item_id: String) -> bool:
	if items[item_id]["owned"]:
		return false
	items[item_id]["owned"] = true
	item_purchased.emit(item_id)
	return true

func get_damage_multiplier() -> float:
	return 1.25 if items["ammo"]["owned"] else 1.0

func get_wall_hp_bonus() -> int:
	return 100 if items["plating"]["owned"] else 0

func get_tribute_multiplier() -> float:
	return 1.5 if items["magnet"]["owned"] else 1.0

func get_cooldown_multiplier() -> float:
	return 0.8 if items["boots"]["owned"] else 1.0

func get_kill_reward_multiplier() -> float:
	return 1.5 if items["core"]["owned"] else 1.0

func get_save_data() -> Dictionary:
	var data = {}
	for key in items:
		data[key] = items[key]["owned"]
	return data

func load_data(data: Dictionary) -> void:
	for key in data:
		if items.has(key):
			items[key]["owned"] = data[key]
