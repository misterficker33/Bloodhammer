extends Control

@onready var game_manager: GameManager = $GameManager
@onready var upgrade_manager: UpgradeManager = $UpgradeManager
@onready var save_manager: SaveManager = $SaveManager
@onready var prestige_manager: PrestigeManager = $PrestigeManager
@onready var shop_manager: ShopManager = $ShopManager
@onready var wave_spawner: WaveSpawner = $WaveSpawner
@onready var wall: Wall = $DefenseView/GameArea/Wall
@onready var island_map: IslandMap = $IslandMap
@onready var credits_label: Label = $UI/TopBar/CreditsLabel
@onready var wave_label: Label = $UI/TopBar/WaveLabel
@onready var wall_hp_label: Label = $UI/TopBar/WallHPLabel
@onready var start_wave_button: Button = $UI/BottomBar/StartWaveButton
@onready var defense_tab: Button = $UI/TopBar/DefenseTab
@onready var map_tab: Button = $UI/TopBar/MapTab
@onready var upgrades_tab: Button = $UI/TopBar/UpgradesTab
@onready var shop_tab: Button = $UI/TopBar/ShopTab
@onready var home_button: Button = $UI/TopBar/HomeButton
@onready var save_button: Button = $UI/TopBar/SaveButton
@onready var load_button: Button = $UI/TopBar/LoadButton
@onready var prestige_button: Button = $UI/TopBar/PrestigeButton
@onready var essence_label: Label = $UI/TopBar/EssenceLabel
@onready var game_over_label: Label = $UI/GameOverLabel
@onready var defense_view: Control = $DefenseView
@onready var map_view: Control = $IslandMap
@onready var upgrades_view: Control = $UpgradesView
@onready var shop_view: Control = $ShopView
@onready var upgrades_container: VBoxContainer = $UpgradesView/ScrollContainer/UpgradesContainer
@onready var shop_container: VBoxContainer = $ShopView/ScrollContainer/ShopContainer
@onready var troop_container: HBoxContainer = $DefenseView/TroopPanel/TroopContainer
@onready var level_up_button: Button = $DefenseView/TroopPanel/LevelUpButton
@onready var place_button: Button = $DefenseView/TroopPanel/PlaceButton
@onready var turret_button: Button = $DefenseView/TroopPanel/TurretButton
@onready var wall_upgrade_button: Button = $UI/BottomBar/WallUpgradeButton

var defender_scene: PackedScene
var current_view: String = "defense"

# 2D layout: shelter left, 4 turret zones behind, 3 troop fields, sand wall, 2x3 front fields
var turret_zones: Array = [Vector2(120, 150), Vector2(180, 150), Vector2(240, 150), Vector2(300, 150)]
var troop_fields_back: Array = [Vector2(140, 320), Vector2(200, 320), Vector2(260, 320)]
var troop_fields_front: Array = [Vector2(440, 280), Vector2(500, 280), Vector2(560, 280), Vector2(440, 440), Vector2(500, 440), Vector2(560, 440)]
var troop_fields: Array = []
var occupied_fields: Dictionary = {}
var occupied_turrets: Dictionary = {}
var turret_scene: PackedScene
var selected_troop: String = "rifle"
var upgrade_buttons: Dictionary = {}
var shop_buttons: Dictionary = {}
var troop_buttons: Dictionary = {}
var auto_save_timer: float = 0.0

var tutorial_step: int = 0

func _start_tutorial() -> void:
	if save_manager.has_save():
		return
	_show_tutorial_hint(0)

func _show_tutorial_hint(step: int) -> void:
	var texts = [
		"👋 Willkommen! Deine Truppen stehen auf den cyan Feldern.\nPlatziere mehr mit ➕ (unten) und starte dann die Welle!",
		"🌊 Monster kommen von rechts! Türme (🔧) sind stark, aber teuer.\nUpgrades & Shop findest du oben in den Tabs.",
		"🗺️ Erobere Inseln für dauerhafte Tribute. Viel Erfolg, Genosse! ☭",
	]
	if step >= texts.size():
		return
	tutorial_step = step
	var lbl = Label.new()
	lbl.text = texts[step]
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", Color(1, 0.95, 0.6, 1))
	lbl.custom_minimum_size = Vector2(500, 0)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	$UI.add_child(lbl)
	lbl.position = Vector2(390, 120)
	lbl.name = "TutorialHint"
	var btn = Button.new()
	btn.text = "OK ➜"
	btn.position = Vector2(600, 220)
	btn.pressed.connect(func():
		lbl.queue_free()
		btn.queue_free()
		_show_tutorial_hint(step + 1)
	)
	$UI.add_child(btn)

func _ready() -> void:
	defender_scene = preload("res://scenes/defender.tscn")
	turret_scene = preload("res://scenes/defender.tscn")  # turrets reuse defender logic with big stats
	VFX.setup_glow(self)
	VFX.setup_camera(self)
	SFX.setup(self)
	_build_battlefield()
	troop_fields = troop_fields_back + troop_fields_front
	_build_placement_fields()
	# Klasse = 2 Gratis-Starttruppen der gewählten Klasse
	game_manager.player_class = ClassSelectHolder.chosen_class
	if game_manager.player_class != "" and game_manager.current_wave == 0:
		selected_troop = game_manager.player_class
		for i in range(2):
			_place_defender_free()
	game_manager.credits_changed.connect(_on_credits_changed)
	game_manager.wave_started.connect(_on_wave_started)
	game_manager.wave_cleared.connect(_on_wave_cleared)
	game_manager.game_over.connect(_on_game_over)
	game_manager.defender_cost_changed.connect(_on_defender_cost_changed)
	wave_spawner.enemy_spawned.connect(_on_enemy_spawned)
	wall.hp_changed.connect(_on_wall_hp_changed)
	wall.wall_destroyed.connect(_on_wall_destroyed)
	upgrade_manager.upgrade_purchased.connect(_on_upgrade_purchased)
	shop_manager.item_purchased.connect(_on_shop_purchased)
	start_wave_button.pressed.connect(_on_start_wave_pressed)
	level_up_button.pressed.connect(_on_level_up_pressed)
	place_button.pressed.connect(_on_place_pressed)
	turret_button.pressed.connect(_on_turret_pressed)
	wall_upgrade_button.pressed.connect(_on_wall_upgrade_pressed)
	wall.level_changed.connect(_on_wall_level_changed)
	defense_tab.pressed.connect(func(): _switch_view("defense"))
	map_tab.pressed.connect(func(): _switch_view("map"))
	upgrades_tab.pressed.connect(func(): _switch_view("upgrades"))
	shop_tab.pressed.connect(func(): _switch_view("shop"))
	home_button.pressed.connect(_on_home_pressed)
	save_button.pressed.connect(_on_save_pressed)
	load_button.pressed.connect(_on_load_pressed)
	prestige_button.pressed.connect(_on_prestige_pressed)
	island_map.setup(game_manager)
	_build_upgrade_buttons()
	_build_shop_buttons()
	_build_troop_buttons()
	game_over_label.visible = false
	_switch_view("defense")
	_try_auto_load()
	_update_ui()
	_start_tutorial()
	_pulse_red_star()
	# Direkt in die erste Welle werfen (beim ersten Start)
	if game_manager.current_wave == 0 and not save_manager.has_save():
		game_manager.start_next_wave()
	_play_intro_animation()

func _play_intro_animation() -> void:
	# Tutorial-Intro: langsamer Zoom von 1.15 → 1.0 + Fade-in
	var area = $DefenseView/GameArea
	area.scale = Vector2(1.15, 1.15)
	area.modulate.a = 0.0
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(area, "scale", Vector2(1.0, 1.0), 1.5)
	tween.parallel().tween_property(area, "modulate:a", 1.0, 1.0)

var lightning_timer: float = 0.0

func _process(delta: float) -> void:
	# Windsturm-Animation: Sandpartikel bewegen sich nach links
	var wind = $DefenseView/Battlefield/Wind
	for p in wind.get_children():
		p.offset_left -= p.get_meta("wind_speed") * delta
		if p.offset_left < -20:
			p.offset_left = 1300
			p.offset_top = randf_range(60, 700)
	# Gewitterwolken ziehen langsam vorbei
	var clouds = $DefenseView/Battlefield/Clouds
	for c in clouds.get_children():
		c.position.x -= c.get_meta("cloud_speed") * delta
		if c.position.x < -c.size.x:
			c.position.x = 1300 + randf_range(0, 200)
			c.position.y = randf_range(20, 200)
	# Nebel driftet langsam nach links (einsame, düstere Atmosphäre)
	var fog = $DefenseView/Battlefield/Fog
	fog.position.x = fmod(fog.position.x - 12.0 * delta, 200.0) - 100.0
	fog.color.a = 0.3 + sin(Time.get_ticks_msec() / 2000.0) * 0.08
	# Gewitter: zufällige Blitze
	lightning_timer -= delta
	if lightning_timer <= 0:
		lightning_timer = randf_range(2.0, 6.0)
		_flash_lightning()
	auto_save_timer += delta
	if auto_save_timer >= 30.0:
		auto_save_timer = 0.0
		_do_save()

func _pulse_red_star() -> void:
	# Eleganter Puls per Tween-Loop: Stern + Glow skalieren weich auf/ab
	var star = $DefenseView/Battlefield/RedStar
	var glow = $DefenseView/Battlefield/RedStarGlow
	var tween = create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(star, "scale", Vector2(1.08, 1.08), 1.2)
	tween.parallel().tween_property(glow, "color:a", 0.3, 1.2)
	tween.tween_property(star, "scale", Vector2(1.0, 1.0), 1.2)
	tween.parallel().tween_property(glow, "color:a", 0.12, 1.2)

func _flash_lightning() -> void:
	var bolt = $DefenseView/Battlefield/Lightning
	bolt.color.a = 0.35
	SFX.explosion()
	var tween = bolt.create_tween()
	tween.tween_property(bolt, "color:a", 0.0, 0.4)

func _switch_view(view: String) -> void:
	current_view = view
	defense_view.visible = view == "defense"
	map_view.visible = view == "map"
	upgrades_view.visible = view == "upgrades"
	shop_view.visible = view == "shop"
	defense_tab.disabled = view == "defense"
	map_tab.disabled = view == "map"
	upgrades_tab.disabled = view == "upgrades"
	shop_tab.disabled = view == "shop"
	_update_ui()

func _build_placement_fields() -> void:
	var field_layer = $DefenseView/PlacementFields
	for f in troop_fields:
		var marker = ColorRect.new()
		marker.color = Color(0.2, 0.9, 1.0, 0.25)
		marker.offset_left = f.x - 22
		marker.offset_top = f.y - 22
		marker.offset_right = f.x + 22
		marker.offset_bottom = f.y + 22
		field_layer.add_child(marker)
	for z in turret_zones:
		var marker = ColorRect.new()
		marker.color = Color(1.0, 0.6, 0.1, 0.3)
		marker.offset_left = z.x - 22
		marker.offset_top = z.y - 22
		marker.offset_right = z.x + 22
		marker.offset_bottom = z.y + 22
		field_layer.add_child(marker)
		var lbl = Label.new()
		lbl.text = "🔧"
		lbl.offset_left = z.x - 12
		lbl.offset_top = z.y - 14
		lbl.offset_right = z.x + 12
		lbl.offset_bottom = z.y + 14
		lbl.horizontal_alignment = 1
		field_layer.add_child(lbl)

func _build_clouds() -> void:
	var clouds = $DefenseView/Battlefield/Clouds
	for i in range(6):
		var c = ColorRect.new()
		c.color = Color(0.08, 0.05, 0.14, randf_range(0.5, 0.8))
		c.size = Vector2(randf_range(150, 320), randf_range(40, 80))
		c.position = Vector2(randf_range(0, 1300), randf_range(20, 200))
		c.set_meta("cloud_speed", randf_range(8, 20))
		clouds.add_child(c)

func get_free_field() -> Vector2:
	for f in troop_fields:
		if not occupied_fields.has(f):
			return f
	return Vector2.ZERO

func _on_home_pressed() -> void:
	_do_save()
	get_tree().change_scene_to_file("res://scenes/home.tscn")

func _build_battlefield() -> void:
	var stars = $DefenseView/Battlefield/Stars
	for i in range(40):
		var s = ColorRect.new()
		s.color = Color(1, 1, 1, randf_range(0.2, 0.8))
		s.offset_left = randf_range(0, 1280)
		s.offset_top = randf_range(0, 460)
		s.offset_right = s.offset_left + randf_range(1, 2.5)
		s.offset_bottom = s.offset_top + randf_range(1, 2.5)
		stars.add_child(s)
	var skyline = $DefenseView/Battlefield/Skyline
	var x = 0.0
	while x < 1280:
		var w = randf_range(40, 110)
		var h = randf_range(60, 220)
		var b = ColorRect.new()
		b.color = Color(0.04, 0.05, 0.1, 1)
		b.offset_left = x
		b.offset_top = 480 - h
		b.offset_right = x + w
		b.offset_bottom = 480
		skyline.add_child(b)
		for wnd in range(int(w / 18)):
			var win = ColorRect.new()
			win.color = Color(1, 0.2, 0.25, randf_range(0.3, 0.9)) if randf() > 0.5 else Color(0.2, 0.8, 1.0, randf_range(0.2, 0.7))
			win.offset_left = x + 6 + wnd * 18
			win.offset_top = 480 - h + randf_range(10, h - 20)
			win.offset_right = win.offset_left + 6
			win.offset_bottom = win.offset_top + 8
			skyline.add_child(win)
		x += w + randf_range(4, 20)
	_build_clouds()
	# Wüsten-Windsturm: Sandpartikel, die von rechts nach links wehen
	var wind = $DefenseView/Battlefield/Wind
	for i in range(50):
		var p = ColorRect.new()
		p.color = Color(0.75, 0.6, 0.35, randf_range(0.2, 0.6))
		p.offset_left = randf_range(0, 1280)
		p.offset_top = randf_range(60, 700)
		p.offset_right = p.offset_left + randf_range(4, 14)
		p.offset_bottom = p.offset_top + 1.5
		p.set_meta("wind_speed", randf_range(150, 350))
		wind.add_child(p)
	var grid = $DefenseView/Battlefield/Grid
	for i in range(9):
		var hl = ColorRect.new()
		hl.color = Color(1, 0.1, 0.2, 0.25)
		hl.offset_left = 0
		hl.offset_top = 490 + i * i * 3.2 + i * 18
		hl.offset_right = 1280
		hl.offset_bottom = hl.offset_top + 1.5
		grid.add_child(hl)
	for i in range(17):
		var vl = ColorRect.new()
		vl.color = Color(1, 0.1, 0.2, 0.18)
		vl.offset_left = 640 + (i - 8) * (60 + abs(i - 8) * 12)
		vl.offset_top = 490
		vl.offset_right = vl.offset_left + 1.5
		vl.offset_bottom = 720
		grid.add_child(vl)

# --- Troop types ---
func _build_troop_buttons() -> void:
	for child in troop_container.get_children():
		child.queue_free()
	troop_buttons.clear()
	for t in TroopTypes.types:
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(160, 60)
		btn.pressed.connect(func(): _on_troop_selected(t))
		troop_container.add_child(btn)
		troop_buttons[t] = btn
	_refresh_troop_buttons()

func _refresh_troop_buttons() -> void:
	for t in troop_buttons:
		var btn: Button = troop_buttons[t]
		var info = TroopTypes.types[t]
		if TroopTypes.is_unlocked(t):
			btn.text = "%s Lv.%d | Skill: %s%s" % [info["name"], TroopTypes.levels[t], TroopTypes.get_skill_name(t), " ✓" if t == selected_troop else ""]
			btn.disabled = t == selected_troop
		else:
			btn.text = "🔒 %s (%d ⚡)" % [info["name"], info["unlock_cost"]]
			btn.disabled = game_manager.credits < info["unlock_cost"]
	var next_lv = TroopTypes.levels[selected_troop] + 1
	var milestone = " → 🪓 NAGELKEULE!" if selected_troop == "melee" and next_lv == 10 else ""
	level_up_button.text = "⬆ %s auf Lv.%d%s (%d ⚡)" % [TroopTypes.types[selected_troop]["name"], next_lv, milestone, TroopTypes.level_up_cost(selected_troop)]
	level_up_button.disabled = game_manager.credits < TroopTypes.level_up_cost(selected_troop)
	place_button.text = "➕ Truppe setzen (%d ⚡)" % game_manager.defender_cost
	place_button.disabled = game_manager.credits < game_manager.defender_cost or get_free_field() == Vector2.ZERO
	turret_button.text = "🔧 Turret (150 ⚡)"
	turret_button.disabled = game_manager.credits < 150 or occupied_turrets.size() >= turret_zones.size()

func _on_troop_selected(t: String) -> void:
	if not TroopTypes.is_unlocked(t):
		if game_manager.spend_credits(TroopTypes.types[t]["unlock_cost"]):
			TroopTypes.unlock(t)
	else:
		selected_troop = t
	_refresh_troop_buttons()
	_update_ui()

func _on_level_up_pressed() -> void:
	var cost = TroopTypes.level_up_cost(selected_troop)
	if game_manager.spend_credits(cost):
		TroopTypes.level_up(selected_troop)
	_refresh_troop_buttons()
	_update_ui()

func _on_place_pressed() -> void:
	_place_defender()

func _on_turret_pressed() -> void:
	_place_turret()

func _place_turret() -> void:
	for z in turret_zones:
		if not occupied_turrets.has(z):
			var stats = TroopTypes.get_stats("laser", upgrade_manager.get_damage_bonus() + prestige_manager.get_essence_bonus_damage(), 1.0)
			var turret: Defender = turret_scene.instantiate()
			turret.setup(int(stats["dmg"] * 3 * shop_manager.get_damage_multiplier()), 400.0, 1.5, Color(1.0, 0.6, 0.1), "laser", wall.level)
			$DefenseView/GameArea.add_child(turret)
			turret.global_position = z
			occupied_turrets[z] = turret
			game_manager.spend_credits(150)
			SFX.upgrade()
			_update_ui()
			return
	game_manager.add_credits(150)

func wall_upgrade_cost() -> int:
	return 50 + wall.level * 10

func _on_wall_upgrade_pressed() -> void:
	var cost = wall_upgrade_cost()
	if game_manager.spend_credits(cost) and wall.upgrade_level():
		SFX.upgrade()
		_update_ui()

func _on_wall_level_changed(_new_level: int) -> void:
	_update_ui()

# --- Upgrades ---
func _build_upgrade_buttons() -> void:
	for child in upgrades_container.get_children():
		child.queue_free()
	upgrade_buttons.clear()
	for upgrade_id in upgrade_manager.upgrades:
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(420, 50)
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
			btn.text = "%s Lv.%d — %s — %d ⚡" % [u["name"], u["level"], u["desc"], cost]
			btn.disabled = game_manager.credits < cost

func _on_upgrade_button_pressed(upgrade_id: String) -> void:
	var cost = upgrade_manager.get_cost(upgrade_id)
	if game_manager.spend_credits(cost) and upgrade_manager.purchase(upgrade_id):
		_apply_upgrade_effects()
		_refresh_upgrade_buttons()
		_update_ui()

func _apply_upgrade_effects() -> void:
	wall.apply_upgrades(upgrade_manager.get_extra_slots(), upgrade_manager.get_wall_hp_bonus() + shop_manager.get_wall_hp_bonus())

func _on_upgrade_purchased(_id: String, _level: int) -> void:
	pass

# --- Shop ---
func _build_shop_buttons() -> void:
	for child in shop_container.get_children():
		child.queue_free()
	shop_buttons.clear()
	for item_id in shop_manager.items:
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(420, 50)
		btn.pressed.connect(func(): _on_shop_button_pressed(item_id))
		shop_container.add_child(btn)
		shop_buttons[item_id] = btn
	_refresh_shop_buttons()

func _refresh_shop_buttons() -> void:
	for item_id in shop_buttons:
		var item = shop_manager.items[item_id]
		var btn: Button = shop_buttons[item_id]
		if item["owned"]:
			btn.text = "%s — ✓ gekauft" % item["name"]
			btn.disabled = true
		else:
			btn.text = "%s — %s — %d ⚡" % [item["name"], item["desc"], item["cost"]]
			btn.disabled = game_manager.credits < item["cost"]

func _on_shop_button_pressed(item_id: String) -> void:
	var cost = shop_manager.items[item_id]["cost"]
	if game_manager.spend_credits(cost) and shop_manager.purchase(item_id):
		_apply_upgrade_effects()
		island_map.apply_tribute_multiplier(shop_manager.get_tribute_multiplier() * upgrade_manager.get_tribute_multiplier())
		_refresh_shop_buttons()
		_update_ui()

func _on_shop_purchased(_id: String) -> void:
	pass

# --- Game flow ---
func _on_credits_changed(_new_amount: int) -> void:
	_update_ui()
	_refresh_upgrade_buttons()
	_refresh_shop_buttons()
	_refresh_troop_buttons()

func _on_defender_cost_changed(cost: int) -> void:
	_update_ui()

func _on_wave_started(wave_number: int) -> void:
	wave_spawner.start_wave(wave_number)
	start_wave_button.disabled = true
	if wave_spawner.is_boss_wave(wave_number):
		VFX.screen_shake(12.0, 0.6)
		SFX.explosion()
	_show_wave_banner(wave_number)
	_update_ui()

func _show_wave_banner(wave_number: int) -> void:
	var banner = Label.new()
	var text = "🌊 WELLE %d" % wave_number
	if wave_spawner.is_mini_boss(wave_number):
		text = "👹 MINI-BOSS! WELLE 5!"
	elif wave_spawner.is_boss_wave(wave_number):
		text = "👹 BOSS-WELLE %d!" % wave_number
	elif wave_number == 1:
		text = "🌊 WELLE 1 — Keule/Nahkampf: hoher Schaden, kurze Reichweite!"
	elif wave_number == 2:
		text = "🌊 WELLE 2 — Fernkampf (Speer/Stein): große Reichweite, sicher!"
	elif wave_number == 3:
		text = "🌊 WELLE 3 — Türme (🔧) in den hinteren Zonen platzieren!"
	elif wave_number == 4:
		text = "🌊 WELLE 4 — Upgrades & Shop (Tabs oben) nutzen!"
	banner.text = text
	banner.add_theme_font_size_override("font_size", 48)
	banner.add_theme_color_override("font_color", Color(1, 0.3, 0.3, 1) if wave_spawner.is_boss_wave(wave_number) else Color(0.4, 0.8, 1.0, 1))
	$UI.add_child(banner)
	banner.position = Vector2(440, 250)
	banner.modulate.a = 0.0
	var tween = banner.create_tween()
	tween.tween_property(banner, "modulate:a", 1.0, 0.3)
	tween.tween_interval(1.2)
	tween.tween_property(banner, "modulate:a", 0.0, 0.5)
	tween.tween_callback(banner.queue_free)

func _on_wave_cleared(_wave_number: int) -> void:
	start_wave_button.disabled = false
	_update_ui()

func _on_enemy_spawned(enemy: Enemy) -> void:
	enemy.died.connect(_on_enemy_died)
	enemy.reached_wall.connect(_on_enemy_reached_wall)

func _on_enemy_died(enemy: Enemy) -> void:
	SFX.coin()
	game_manager.add_credits(enemy.credit_reward * shop_manager.get_kill_reward_multiplier())
	_check_wave_cleared()

func _on_enemy_reached_wall(enemy: Enemy) -> void:
	wall.take_damage(enemy.damage_to_wall + wall.spike_damage())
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

func _on_start_wave_pressed() -> void:
	game_manager.start_next_wave()

func _place_defender_free() -> void:
	var field = get_free_field()
	if field == Vector2.ZERO:
		return
	var stats = TroopTypes.get_stats(selected_troop, upgrade_manager.get_damage_bonus() + prestige_manager.get_essence_bonus_damage(), upgrade_manager.get_cooldown_multiplier() * shop_manager.get_cooldown_multiplier())
	var defender: Defender = defender_scene.instantiate()
	defender.setup(int(stats["dmg"] * shop_manager.get_damage_multiplier()), stats["range"], stats["cd"], stats["color"], selected_troop, wall.level, stats.get("milestone_icon", ""))
	$DefenseView/GameArea.add_child(defender)
	defender.global_position = field
	occupied_fields[field] = defender

func _place_defender() -> void:
	var field = get_free_field()
	if field == Vector2.ZERO:
		game_manager.add_credits(game_manager.defender_cost)
		return
	var stats = TroopTypes.get_stats(selected_troop, upgrade_manager.get_damage_bonus() + prestige_manager.get_essence_bonus_damage(), upgrade_manager.get_cooldown_multiplier() * shop_manager.get_cooldown_multiplier())
	var defender: Defender = defender_scene.instantiate()
	defender.setup(int(stats["dmg"] * shop_manager.get_damage_multiplier()), stats["range"], stats["cd"], stats["color"], selected_troop, wall.level, stats.get("milestone_icon", ""))
	$DefenseView/GameArea.add_child(defender)
	defender.global_position = field
	occupied_fields[field] = defender
	game_manager.spend_credits(game_manager.defender_cost)
	game_manager.defender_cost += 10
	game_manager.defender_cost_changed.emit(game_manager.defender_cost)
	_update_ui()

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
	wall.restore(wall.base_max_hp, wall.base_max_hp + shop_manager.get_wall_hp_bonus())
	for island in island_map.islands:
		island.is_conquered = false
		island.is_being_conquered = false
		island.conquest_progress = 0.0
		island._update_visuals()
	island_map._update_tribute()
	game_over_label.visible = false
	start_wave_button.disabled = false

func _on_save_pressed() -> void:
	_do_save()

func _on_load_pressed() -> void:
	_do_load()

func _do_save() -> void:
	save_manager.save_game(game_manager, upgrade_manager, island_map, wall, prestige_manager)

func _do_load() -> void:
	var data = save_manager.load_game()
	if data.is_empty():
		return
	var offline = save_manager.get_offline_earnings(data, game_manager.credits_per_second)
	game_manager.apply_loaded_state(data)
	if offline > 0:
		game_manager.add_credits(offline)
		_show_offline_popup(offline)
	upgrade_manager.load_data(data.get("upgrades", {}))
	if data.has("prestige"):
		prestige_manager.load_data(data["prestige"])
	essence_label.text = "🔥 Essence: %d" % prestige_manager.essence
	wall.restore(data.get("wall_hp", 200), wall.base_max_hp + upgrade_manager.get_wall_hp_bonus() + shop_manager.get_wall_hp_bonus())
	wall.apply_upgrades(upgrade_manager.get_extra_slots(), upgrade_manager.get_wall_hp_bonus() + shop_manager.get_wall_hp_bonus())
	island_map.load_island_data(data.get("islands", []), shop_manager.get_tribute_multiplier() * upgrade_manager.get_tribute_multiplier())
	_refresh_upgrade_buttons()
	_refresh_shop_buttons()
	_refresh_troop_buttons()
	_update_ui()

func _show_offline_popup(amount: int) -> void:
	var lbl = Label.new()
	lbl.text = "💤 Willkommen zurück! +%d ⚡ offline verdient" % amount
	lbl.add_theme_font_size_override("font_size", 24)
	lbl.add_theme_color_override("font_color", Color(0.5, 0.9, 1.0, 1))
	$UI.add_child(lbl)
	lbl.position = Vector2(340, 300)
	var tween = lbl.create_tween()
	tween.tween_interval(3.0)
	tween.tween_property(lbl, "modulate:a", 0.0, 0.5)
	tween.tween_callback(lbl.queue_free)

func _try_auto_load() -> void:
	if save_manager.has_save():
		_do_load()

func _update_ui() -> void:
	credits_label.text = "⚡ %d (+%.0f/s)" % [int(game_manager.credits), game_manager.credits_per_second]
	wave_label.text = "🌊 Wave: %d" % game_manager.current_wave
	essence_label.text = "🔥 Essence: %d" % prestige_manager.essence
	var can_prestige = prestige_manager.can_prestige(game_manager.current_wave)
	prestige_button.disabled = not can_prestige
	prestige_button.text = "🔥 Systemumsturz (+%d)" % prestige_manager.calculate_essence_gain(game_manager.current_wave, island_map.get_conquered_count()) if can_prestige else "🔥 Systemumsturz (ab Wave %d)" % prestige_manager.prestige_min_wave
	load_button.disabled = not save_manager.has_save()
	wall_upgrade_button.text = "🧱 Wall Lv.%d → %d (%d ⚡)" % [wall.level, wall.level + 1, wall_upgrade_cost()] if wall.level < 1000 else "🧱 Wall MAX"
	wall_upgrade_button.disabled = wall.level >= 1000 or game_manager.credits < wall_upgrade_cost()
