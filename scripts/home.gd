extends Control

@onready var play_button: Button = $Center/VBox/PlayButton
@onready var credits_label: Label = $TopBar/CreditsLabel

func _ready() -> void:
	play_button.pressed.connect(_on_play)

func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/class_select.tscn")

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ENTER:
		_on_play()
