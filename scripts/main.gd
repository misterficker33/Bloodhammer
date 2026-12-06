extends Control

@onready var game_manager: GameManager = $GameManager
@onready var wave_spawner: WaveSpawner = $WaveSpawner
@onready var wall: Wall = $GameArea/Wall
@onready var island_map: IslandMap = $IslandMap
@onready var credits_label: Label = $UI/TopBar/CreditsLabel
@onready var wave_label: Label = $UI/TopBar/WaveLabel
@onready var wall_hp_label: Label = $UI/TopBar/WallHPLabel
@onready var start_wave_button: Button = $UI/BottomBar/StartWaveButton
@onready var buy_defender_button: Button = $UI/BottomBar/BuyDefenderButton
@onready var defense_tab: Button = $UI/TopBar/DefenseTab
@onready var map_tab: Button = $UI/TopBar/MapTab
@onready var game_over_label: Label = $UI/GameOverLabel
@onready var defense_view: Control = $DefenseView
@onready var map_view: Control = $IslandMap

var defender_scene: PackedScene
var current_view: String = "defense"

func _ready() -> void:
	defender_scene = preload("res://scenes/defender.tscn")
	game_manager.credits_changed.connect(_on_credits_changed)
	game_manager.wave_started.connect(_on_wave_started)
	game_manager.wave_cleared.connect(_on_wave_cleared)
	game_manager.game_over.connect(_on_game_over)
	game_manager.defender_cost_changed.connect(_on_defender_cost_changed)
	wave_spawner.enemy_spawned.connect(_on_enemy_spawned)
	wall.hp_changed.connect(_on_wall_hp_changed)
	wall.wall_destroyed.connect(_on_wall_destroyed)
	start_wave_button.pressed.connect(_on_start_wave_pressed)
	buy_defender_button.pressed.connect(_on_buy_defender_pressed)
	defense_tab.pressed.connect(func(): _switch_view("defense"))
	map_tab.pressed.connect(func(): _switch_view("map"))
	island_map.setup(game_manager)
	game_over_label.visible = false
	_switch_view("defense")
	_update_ui()

func _switch_view(view: String) -> void:
	current_view = view
	defense_view.visible = view == "defense"
	map_view.visible = view == "map"
	defense_tab.disabled = view == "defense"
	map_tab.disabled = view == "map"

func _on_credits_changed(_new_amount: int) -> void:
	_update_ui()

func _on_defender_cost_changed(cost: int) -> void:
	buy_defender_button.text = "🛡 Buy Defender (%d ⚡)" % cost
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
	game_over_label.text = "💀 THE SPIRE HAS FALLEN\nWave %d | Islands liberated: %d\n\nRefresh to try again" % [game_manager.current_wave, island_map.get_conquered_count()]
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
	var wave_bonus = game_manager.current_wave
	defender.setup(10 + wave_bonus * 2, 250.0, 1.0)
	wall.place_defender(slot, defender)

func _update_ui() -> void:
	credits_label.text = "⚡ Credits: %d (+%d/s)" % [game_manager.credits, int(game_manager.credits_per_second)]
	wave_label.text = "🌊 Wave: %d" % game_manager.current_wave
	buy_defender_button.disabled = game_manager.credits < game_manager.defender_cost or not defense_view.visible
