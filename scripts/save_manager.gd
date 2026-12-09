extends Node

class_name SaveManager

const SAVE_PATH := "user://bloodhammer_save.json"

func has_save() -> bool:
	if OS.has_feature("web"):
		return _web_has_save()
	return FileAccess.file_exists(SAVE_PATH)

func _web_has_save() -> bool:
	# On web, user:// maps to IndexedDB; check via JavaScript bridge
	if OS.has_feature("web"):
		var js = "localStorage.getItem('bloodhammer_save') !== null"
		return JavaScriptBridge.eval(js) == true
	return false

func save_game(game_manager: GameManager, upgrade_manager: UpgradeManager, island_map: IslandMap, wall: Wall, prestige_manager: PrestigeManager = null) -> void:
	var data = {
		"timestamp": Time.get_unix_time_from_system(),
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
	var json = JSON.stringify(data, "  ")
	if OS.has_feature("web"):
		# Persist to localStorage as fallback for web builds
		JavaScriptBridge.eval("localStorage.setItem('bloodhammer_save', %s)" % JSON.stringify(json))
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(json)
		file.close()

func get_offline_earnings(data: Dictionary, credits_per_second: float, max_hours: float = 8.0) -> int:
	# Idle: Credits für die Zeit seit dem letzten Speichern
	if not data.has("timestamp"):
		return 0
	var elapsed = Time.get_unix_time_from_system() - float(data["timestamp"])
	elapsed = min(elapsed, max_hours * 3600.0)
	return int(elapsed * credits_per_second)

func load_game() -> Dictionary:
	if OS.has_feature("web"):
		var js = "localStorage.getItem('bloodhammer_save')"
		var raw = JavaScriptBridge.eval(js)
		if raw != null and raw != "null" and raw != "":
			var data = JSON.parse_string(str(raw))
			if data:
				return data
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
