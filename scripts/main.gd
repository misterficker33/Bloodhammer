extends Control

@onready var game_manager: GameManager = $GameManager
@onready var upgrade_manager: UpgradeManager = $UpgradeManager
@onready var save_manager: SaveManager = $SaveManager
@onready var prestige_manager: PrestigeManager = $PrestigeManager
@onready var wave_spawner: WaveSpawner = $WaveSpawner
@onready var wall: Wall = $DefenseView/GameArea/Wall
@onready var island_map: IslandMap = $IslandMap
@onready var credits_label: Label = $UI/TopBar/CreditsLabel
@onready var wave_label: Label = $UI/TopBar/WaveLabel
@onready var wall_hp_label: Label = $UI/TopBar/WallHPLabel
@onready var start_wave_button: Button = $UI/BottomBar/StartWaveButton
@onready var buy_defender_button: Button = $UI/BottomBar/BuyDefenderButton
@onready var defense_tab: Button = $UI/TopBar/DefenseTab
@onready var map_tab: Button = $UI/TopBar/MapTab
@onready var upgrades_tab: Button = $UI/TopBar/UpgradesTab
@onready var save_button: Button = $UI/TopBar/SaveButton
@onready var load_button: Button = $UI/TopBar/LoadButton
@onready var prestige_button: Button = $UI/TopBar/PrestigeButton
@onready var essence_label: Label = $UI/TopBar/EssenceLabel
@onready var game_over_label: Label = $UI/GameOverLabel
@onready var defense_view: Control = $DefenseView
@onready var map_view: Control = $IslandMap
@onready var upgrades_view: Control = $UpgradesView
@onready var upgrades_container: VBoxContainer = $UpgradesView/ScrollContainer/UpgradesContainer

var defender_scene: PackedScene
var current_view: String = "defense"
var upgrade_buttons: Dictionary = {}
var auto_save_timer: float = 0.0

func _ready() -> void:
	defender_scene = preload("res://scenes/defender.tscn")
	VFX.setup_glow(self)
	VFX.setup_camera(self)
	game_manager.credits_changed.connect(_on_credits_changed)
	game_manager.wave_started.connect(_on_wave_started)
	game_manager.wave_cleared.connect(_on_wave_cleared)
	game_manager.game_over.connect(_on_game_over)
	game_manager.defender_cost_changed.connect(_on_defender_cost_changed)
	wave_spawner.enemy_spawned.connect(_on_enemy_spawned)
	wall.hp_changed.connect(_on_wall_hp_changed)
	wall.wall_destroyed.connect(_on_wall_destroyed)
	upgrade_manager.upgrade_purchased.connect(_on_upgrade_purchased)
	start_wave_button.pressed.connect(_on_start_wave_pressed)
	buy_defender_button.pressed.connect(_on_buy_defender_pressed)
	defense_tab.pressed.connect(func(): _switch_view("defense"))
	map_tab.pressed.connect(func(): _switch_view("map"))
	upgrades_tab.pressed.connect(func(): _switch_view("upgrades"))
	save_button.pressed.connect(_on_save_pressed)
	load_button.pressed.connect(_on_load_pressed)
	prestige_button.pressed.connect(_on_prestige_pressed)
	island_map.setup(game_manager)
	_build_upgrade_buttons()
	game_over_label.visible = false
	_switch_view("defense")
	_try_auto_load()
	_update_ui()

func _process(delta: float) -> void:
	auto_save_timer += delta
	if auto_save_timer >= 30.0:
		auto_save_timer = 0.0
		_do_save()

func _switch_view(view: String) -> void:
	current_view = view
	defense_view.visible = view == "defense"
	map_view.visible = view == "map"
	upgrades_view.visible = view == "upgrades"
	defense_tab.disabled = view == "defense"
	map_tab.disabled = view == "map"
	upgrades_tab.disabled = view == "upgrades"
	_update_ui()

func _build_upgrade_buttons() -> void:
	for child in upgrades_container.get_children():
		child.queue_free()
	upgrade_buttons.clear()
	for upgrade_id in upgrade_manager.upgrades:
		var u = upgrade_manager.upgrades[upgrade_id]
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(400, 50)
		btn.pressed.connect(func(): _on_upgrade_button_pressed(upgrade_id))
		upgrades_container.add_child(btn)
		upgrade_buttons[upgrade_id] = btn
	_refresh_upgrade_buttons()

func _refresh_upgrade_buttons() -> void:
	for upgrade_id in upgrade_buttons:
		var u = upgrade_manager.upgrades[upgrade_id]
		var btn: Button = upgrade_buttons[upgrade_id]
		if u["level"] >= u["max_level"]:
			btn.text = "%s Lv.%d/%d — MAX" % [u["name"], u["level"], u["max_level"]]
			btn.disabled = true
		else:
			var cost = upgrade_manager.get_cost(upgrade_id)
			btn.text = "%s Lv.%d/%d — %s — %d ⚡" % [u["name"], u["level"], u["max_level"], u["desc"], cost]
			btn.disabled = game_manager.credits < cost

func _on_upgrade_button_pressed(upgrade_id: String) -> void:
	var cost = upgrade_manager.get_cost(upgrade_id)
	if game_manager.spend_credits(cost) and upgrade_manager.purchase(upgrade_id):
		_apply_upgrade_effects(upgrade_id)
		_refresh_upgrade_buttons()
		_update_ui()

func _apply_upgrade_effects(upgrade_id: String) -> void:
	match upgrade_id:
		"wall_hp":
			wall.apply_upgrades(upgrade_manager.get_extra_slots(), upgrade_manager.get_wall_hp_bonus())
		"extra_slot":
			wall.apply_upgrades(upgrade_manager.get_extra_slots(), upgrade_manager.get_wall_hp_bonus())

func _on_upgrade_purchased(_id: String, _level: int) -> void:
	pass

func _on_credits_changed(_new_amount: int) -> void:
	_update_ui()
	_refresh_upgrade_buttons()

func _on_defender_cost_changed(cost: int) -> void:
	buy_defender_button.text = "🛡 Defender (%d ⚡)" % cost
	_update_ui()

func _on_wave_started(wave_number: int) -> void:
	wave_spawner.start_wave(wave_number)
	start_wave_button.disabled = true
	_update_ui()

func _on_wave_cleared(_wave_number: int) -> void:
	start_wave_button.disabled = false
	_update_ui()

func _on_enemy_spawned(enemy: Enemy) -> void:
	enemy.died.connect(_on_enemy_died)
	enemy.reached_wall.connect(_on_enemy_reached_wall)

func _on_enemy_died(enemy: Enemy) -> void:
	game_manager.add_credits(enemy.credit_reward)
	_check_wave_cleared()

func _on_enemy_reached_wall(enemy: Enemy) -> void:
	wall.take_damage(enemy.damage_to_wall)
	_check_wave_cleared()

func _check_wave_cleared() -> void:
	var alive = get_tree().get_nodes_in_group("enemies").filter(func(e): return not e.is_dead)
	if alive.is_empty() and wave_spawner.enemies_to_spawn <= 0 and game_manager.current_wave > 0:
		wave_spawner.wave_cleared()
		game_manager.clear_wave()

func _on_wall_hp_changed(current: int, maximum: int) -> void:
	wall_hp_label.text = "🧱 Wall: %d/%d" % [current, maximum]

func _on_wall_destroyed() -> void:
	game_manager.end_game()

func _on_game_over() -> void:
	game_over_label.visible = true
	game_over_label.text = "💀 THE SPIRE HAS FALLEN\nWave %d | Islands: %d\n\nRefresh to retry" % [game_manager.current_wave, island_map.get_conquered_count()]
	start_wave_button.disabled = true
	buy_defender_button.disabled = true

func _on_start_wave_pressed() -> void:
	game_manager.start_next_wave()

func _on_buy_defender_pressed() -> void:
	if game_manager.buy_defender():
		_place_defender()

func _place_defender() -> void:
	var slot = wall.get_free_slot()
	if slot == -1:
		game_manager.add_credits(game_manager.defender_cost)
		return
	var defender: Defender = defender_scene.instantiate()
	var dmg = 10 + game_manager.current_wave * 2 + upgrade_manager.get_damage_bonus() + prestige_manager.get_essence_bonus_damage()
	var cd = 1.0 * upgrade_manager.get_cooldown_multiplier()
	defender.setup(dmg, 250.0, cd)
	wall.place_defender(slot, defender)

func _on_save_pressed() -> void:
	_do_save()

func _on_load_pressed() -> void:
	_do_load()

func _on_prestige_pressed() -> void:
	if not prestige_manager.can_prestige(game_manager.current_wave):
		return
	var gained = prestige_manager.perform_prestige(game_manager.current_wave, island_map.get_conquered_count())
	_reset_run()
	essence_label.text = "🔥 Essence: %d (+%d)" % [prestige_manager.essence, gained]
	_update_ui()

func _reset_run() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	wave_spawner.wave_cleared()
	game_manager.credits = game_manager.starting_credits
	game_manager.current_wave = 0
	game_manager.credits_per_second = 1.0
	game_manager.defender_cost = game_manager.base_defender_cost
	game_manager.is_game_over = false
	game_manager.credits_changed.emit(int(game_manager.credits))
	game_manager.defender_cost_changed.emit(game_manager.defender_cost)
	for i in range(wall.slots.size()):
		if wall.slots[i] != null:
			wall.slots[i].queue_free()
			wall.slots[i] = null
	wall.restore(wall.base_max_hp, wall.base_max_hp)
	for island in island_map.islands:
		island.is_conquered = false
		island.is_being_conquered = false
		island.conquest_progress = 0.0
		island._update_visuals()
	island_map._update_tribute()
	game_over_label.visible = false
	start_wave_button.disabled = false

func _do_save() -> void:
	save_manager.save_game(game_manager, upgrade_manager, island_map, wall, prestige_manager)

func _do_load() -> void:
	var data = save_manager.load_game()
	if data.is_empty():
		return
	game_manager.apply_loaded_state(data)
	upgrade_manager.load_data(data.get("upgrades", {}))
	if data.has("prestige"):
		prestige_manager.load_data(data["prestige"])
	essence_label.text = "🔥 Essence: %d" % prestige_manager.essence
	wall.restore(data.get("wall_hp", 200), wall.base_max_hp + upgrade_manager.get_wall_hp_bonus())
	wall.apply_upgrades(upgrade_manager.get_extra_slots(), upgrade_manager.get_wall_hp_bonus())
	island_map.load_island_data(data.get("islands", []), upgrade_manager.get_tribute_multiplier())
	_refresh_upgrade_buttons()
	_update_ui()

func _try_auto_load() -> void:
	if save_manager.has_save():
		_do_load()

func _update_ui() -> void:
	credits_label.text = "⚡ %d (+%.0f/s)" % [int(game_manager.credits), game_manager.credits_per_second]
	wave_label.text = "🌊 Wave: %d" % game_manager.current_wave
	essence_label.text = "🔥 Essence: %d" % prestige_manager.essence
	prestige_button.disabled = not prestige_manager.can_prestige(game_manager.current_wave)
	prestige_button.text = "🔥 Systemumsturz (+%d)" % prestige_manager.calculate_essence_gain(game_manager.current_wave, island_map.get_conquered_count()) if prestige_manager.can_prestige(game_manager.current_wave) else "🔥 Systemumsturz (Wave 5+)"
	buy_defender_button.disabled = game_manager.credits < game_manager.defender_cost or current_view != "defense"
	load_button.disabled = not save_manager.has_save()
