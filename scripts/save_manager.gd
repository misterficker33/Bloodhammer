extends Node

class_name SaveManager

const SAVE_PATH := "user://bloodhammer_save.json"

func save_game(game_manager: GameManager, upgrade_manager: UpgradeManager, island_map: IslandMap, wall: Wall, prestige_manager: PrestigeManager = null) -> void:
	var data = {
		"credits": game_manager.credits,
		"current_wave": game_manager.current_wave,
		"credits_per_second": game_manager.credits_per_second,
		"defender_cost": game_manager.defender_cost,
		"wall_hp": wall.hp,
		"wall_max_hp": wall.max_hp,
		"upgrades": upgrade_manager.get_save_data(),
		"islands": _get_island_data(island_map),
		"game_time": game_manager.game_time,
	}
	if prestige_manager:
		data["prestige"] = prestige_manager.get_save_data()
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "  "))
		file.close()

func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var text = file.get_as_text()
		file.close()
		var data = JSON.parse_string(text)
		if data:
			return data
	return {}

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)

func _get_island_data(island_map: IslandMap) -> Array:
	var data = []
	for island in island_map.islands:
		data.append({
			"name": island.island_name,
			"conquered": island.is_conquered,
		})
	return data
