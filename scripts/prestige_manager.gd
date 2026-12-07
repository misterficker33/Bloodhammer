extends Node

class_name PrestigeManager

signal prestige_performed(essence: int)

@export var base_essence_per_wave: int = 1
@export var prestige_min_wave: int = 1000

var total_prestiges: int = 0
var essence: int = 0
var essence_multiplier: float = 1.0

func calculate_essence_gain(current_wave: int, islands_conquered: int) -> int:
	return int((current_wave * base_essence_per_wave + islands_conquered * 2) * essence_multiplier)

func can_prestige(current_wave: int) -> bool:
	return current_wave >= prestige_min_wave

func perform_prestige(current_wave: int, islands_conquered: int) -> int:
	var gained = calculate_essence_gain(current_wave, islands_conquered)
	essence += gained
	total_prestiges += 1
	essence_multiplier = 1.0 + 0.25 * total_prestiges
	prestige_performed.emit(gained)
	return gained

func get_essence_bonus_damage() -> int:
	return essence * 2

func get_save_data() -> Dictionary:
	return {"essence": essence, "total_prestiges": total_prestiges, "essence_multiplier": essence_multiplier}

func load_data(data: Dictionary) -> void:
	essence = data.get("essence", 0)
	total_prestiges = data.get("total_prestiges", 0)
	essence_multiplier = data.get("essence_multiplier", 1.0)
