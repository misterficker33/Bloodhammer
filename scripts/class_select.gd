extends Control

signal class_chosen(class_id: String)

const CLASSES: Dictionary = {
	"melee": {"name": "⚔️ Keulenmann", "desc": "Starte mit 2 Nahkämpfern (kurze Reichweite, hoher Schaden)"},
	"stone": {"name": "🪨 Steinwerfer", "desc": "Starte mit 2 Fernkämpfern (große Reichweite)"},
	"spear": {"name": "🏹 Speerwerfer", "desc": "Starte mit 2 primitiven Fernkämpfern (Speer)"},
}

@onready var container: HBoxContainer = $Center/Cards

func _ready() -> void:
	class_chosen.connect(_on_chosen)
	for class_id in CLASSES:
		var c = CLASSES[class_id]
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(280, 160)
		btn.text = "%s\n\n%s" % [c["name"], c["desc"]]
		btn.pressed.connect(func(): class_chosen.emit(class_id))
		container.add_child(btn)

func _on_chosen(class_id: String) -> void:
	ClassSelectHolder.chosen_class = class_id
	get_tree().change_scene_to_file("res://scenes/main.tscn")
