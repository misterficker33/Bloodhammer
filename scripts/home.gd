extends Control

@onready var play_button: Button = $Center/VBox/PlayButton
@onready var skyline: Node2D = $Background/Skyline
@onready var stars: Node2D = $Background/Stars
@onready var moon: ColorRect = $Background/Moon

func _ready() -> void:
	play_button.pressed.connect(_on_play)
	_build_background()

func _build_background() -> void:
	for i in range(60):
		var s = ColorRect.new()
		s.color = Color(1, 1, 1, randf_range(0.2, 0.9))
		s.offset_left = randf_range(0, 1280)
		s.offset_top = randf_range(0, 420)
		s.offset_right = s.offset_left + randf_range(1, 2.5)
		s.offset_bottom = s.offset_top + randf_range(1, 2.5)
		stars.add_child(s)
	var x = 0.0
	while x < 1280:
		var w = randf_range(50, 120)
		var h = randf_range(80, 280)
		var b = ColorRect.new()
		b.color = Color(0.04, 0.05, 0.11, 1)
		b.offset_left = x
		b.offset_top = 500 - h
		b.offset_right = x + w
		b.offset_bottom = 500
		skyline.add_child(b)
		for wnd in range(int(w / 20)):
			var win = ColorRect.new()
			win.color = Color(1, 0.2, 0.25, randf_range(0.3, 0.9)) if randf() > 0.5 else Color(0.2, 0.8, 1.0, randf_range(0.2, 0.7))
			win.offset_left = x + 6 + wnd * 20
			win.offset_top = 500 - h + randf_range(10, h - 20)
			win.offset_right = win.offset_left + 7
			win.offset_bottom = win.offset_top + 9
			skyline.add_child(win)
		x += w + randf_range(4, 20)

func _process(delta: float) -> void:
	# Mond pulsiert leicht, Sterne funkeln
	if moon:
		moon.color.a = 0.6 + sin(Time.get_ticks_msec() / 800.0) * 0.2

func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/class_select.tscn")

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ENTER:
		_on_play()
