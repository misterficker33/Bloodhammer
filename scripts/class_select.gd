extends Control

signal class_chosen(class_id: String)

const CLASSES: Dictionary = {
	"rifle": {"name": "🔫 Schütze", "desc": "+50% Schaden für Riflemen", "color": Color(0.3, 0.7, 1.0)},
	"partisan": {"name": "🧨 Partisan", "desc": "+50% Schaden für Partisanen, +25% Brand-Schaden", "color": Color(1.0, 0.6, 0.2)},
	"melee": {"name": "⚔️ Nahkämpfer", "desc": "+50% Schaden für Nahkämpfer, Mauer nimmt -25% Schaden", "color": Color(0.8, 0.3, 0.3)},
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
