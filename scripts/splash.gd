extends Control

signal finished

@onready var studio_label: Label = $StudioLabel
@onready var game_label: Label = $GameLabel

var _done: bool = false

func _ready() -> void:
	finished.connect(_on_finished)
	studio_label.modulate.a = 0.0
	game_label.modulate.a = 0.0
	_show_sequence()

func _show_sequence() -> void:
	var tween = create_tween()
	tween.tween_property(studio_label, "modulate:a", 1.0, 0.8)
	tween.tween_interval(1.2)
	tween.tween_property(studio_label, "modulate:a", 0.0, 0.5)
	tween.tween_property(game_label, "modulate:a", 1.0, 0.6)
	tween.tween_interval(1.5)
	tween.tween_property(game_label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(func(): finished.emit())

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_on_finished()

func _on_finished() -> void:
	if _done:
		return
	_done = true
	get_tree().change_scene_to_file("res://scenes/main.tscn")
