extends Control

class_name IslandMap

signal tribute_changed(total_per_second: int)

@onready var islands_container: Node2D = $Islands
@onready var total_tribute_label: Label = $TributeLabel

var island_scene: PackedScene
var islands: Array[Island] = []
var game_manager: GameManager

func _ready() -> void:
	island_scene = preload("res://scenes/island.tscn")

func setup(gm: GameManager) -> void:
	game_manager = gm
	_create_islands()

func _create_islands() -> void:
	var configs = [
		{"name": "Data Mine Alpha", "tribute": 2, "cost": 100, "pos": Vector2(300, 200)},
		{"name": "Server Farm Beta", "tribute": 4, "cost": 250, "pos": Vector2(600, 350)},
		{"name": "Ad Spire Gamma", "tribute": 7, "cost": 500, "pos": Vector2(900, 200)},
		{"name": "Cloud Bastion", "tribute": 12, "cost": 1000, "pos": Vector2(450, 500)},
		{"name": "The Core", "tribute": 25, "cost": 2500, "pos": Vector2(1000, 500)},
	]
	for cfg in configs:
		var island: Island = island_scene.instantiate()
		island.island_name = cfg["name"]
		island.tribute_per_second = cfg["tribute"]
		island.conquest_cost = cfg["cost"]
		island.position = cfg["pos"]
		islands_container.add_child(island)
		island.clicked.connect(_on_island_clicked)
		island.conquered.connect(_on_island_conquered)
		islands.append(island)
	_update_tribute()

func _on_island_clicked(island: Island) -> void:
	if island.is_conquered or island.is_being_conquered:
		return
	if game_manager.spend_credits(island.conquest_cost):
		island.start_conquest()
		var won = island.resolve_battle(island.conquest_cost)
		if not won:
			# Lost: island stays hostile, refund half
			game_manager.add_credits(int(island.conquest_cost * 0.5))
			island.is_being_conquered = false
			island.conquest_progress = 0.0
			island.progress_bar.visible = false
			island._update_visuals()

func _on_island_conquered(island: Island) -> void:
	_update_tribute()

func _update_tribute() -> void:
	var total = 0
	for island in islands:
		if island.is_conquered:
			total += island.tribute_per_second
	game_manager.credits_per_second = 1.0 + total
	total_tribute_label.text = "💰 Community Tribute: +%d ⚡/s" % total
	tribute_changed.emit(total)

func get_conquered_count() -> int:
	var count = 0
	for island in islands:
		if island.is_conquered:
			count += 1
	return count

func load_island_data(data: Array, tribute_multiplier: float) -> void:
	for entry in data:
		for island in islands:
			if island.island_name == entry.get("name", ""):
				if entry.get("conquered", false):
					island.is_conquered = true
					island._update_visuals()
	_update_tribute()

func apply_tribute_multiplier(mult: float) -> void:
	_update_tribute()
