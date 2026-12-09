extends Control

signal class_chosen(class_id: String)

const CLASSES: Dictionary = {
	"melee": {"name": "⚔️ Keulenmann", "desc": "2 Nahkämpfer. Sinnvoll wenn Gegner schnell durchbrechen – tanky, hoher Schaden, aber kurze Reichweite."},
	"stone": {"name": "🪨 Steinwerfer", "desc": "2 Fernkämpfer (320 Reichweite). Sinnvoll für sicheres Early-Game – Monster sterben bevor sie die Mauer erreichen."},
	"spear": {"name": "🏹 Speerwerfer", "desc": "2 Speere (260 Reichweite). Ausgewogen: gute Reichweite + solider Schaden."},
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
