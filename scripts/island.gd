extends Node2D

class_name Island

signal clicked(island: Island)
signal conquered(island: Island)

@export var island_name: String = "Island"
@export var tribute_per_second: int = 2
@export var conquest_cost: int = 100
@export var conquest_time: float = 5.0

var is_conquered: bool = false
var is_being_conquered: bool = false
var conquest_progress: float = 0.0

@onready var sprite: ColorRect = $Sprite
@onready var name_label: Label = $NameLabel
@onready var status_label: Label = $StatusLabel
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var click_area: Area2D = $ClickArea

func _ready() -> void:
	name_label.text = island_name
	progress_bar.visible = false
	_update_visuals()
	click_area.input_event.connect(_on_input_event)

func _process(delta: float) -> void:
	if is_being_conquered and not is_conquered:
		conquest_progress += delta
		progress_bar.value = (conquest_progress / conquest_time) * 100.0
		if conquest_progress >= conquest_time:
			_complete_conquest()

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(self)

func start_conquest() -> void:
	if is_conquered or is_being_conquered:
		return
	is_being_conquered = true
	conquest_progress = 0.0
	progress_bar.visible = true
	_update_visuals()

func resolve_battle(attack_power: int) -> bool:
	# Defender strength scales with island cost; attack power = credits spent
	var defense = conquest_cost * 2
	var roll = attack_power + randf_range(0, attack_power * 0.5)
	return roll >= defense

func _complete_conquest() -> void:
	is_conquered = true
	is_being_conquered = false
	progress_bar.visible = false
	conquered.emit(self)
	_update_visuals()

func _update_visuals() -> void:
	if is_conquered:
		sprite.color = Color(0.8, 0.1, 0.1, 1)
		status_label.text = "+ %d ⚡/s" % tribute_per_second
		status_label.add_theme_color_override("font_color", Color(1, 0.4, 0.4, 1))
	elif is_being_conquered:
		sprite.color = Color(0.9, 0.7, 0.1, 1)
		status_label.text = "Conquering..."
		status_label.add_theme_color_override("font_color", Color(1, 0.9, 0.3, 1))
	else:
		sprite.color = Color(0.2, 0.2, 0.3, 1)
		status_label.text = "Cost: %d ⚡" % conquest_cost
		status_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.8, 1))
