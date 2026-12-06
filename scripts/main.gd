extends Control

@onready var game_manager: GameManager = $GameManager
@onready var credits_label: Label = $UI/TopBar/CreditsLabel
@onready var wave_label: Label = $UI/TopBar/WaveLabel
@onready var start_wave_button: Button = $UI/BottomBar/StartWaveButton

func _ready() -> void:
	game_manager.credits_changed.connect(_on_credits_changed)
	game_manager.wave_started.connect(_on_wave_started)
	game_manager.wave_cleared.connect(_on_wave_cleared)
	start_wave_button.pressed.connect(_on_start_wave_pressed)
	_update_ui()

func _on_credits_changed(new_amount: int) -> void:
	_update_ui()

func _on_wave_started(wave_number: int) -> void:
	_update_ui()

func _on_wave_cleared(wave_number: int) -> void:
	_update_ui()

func _on_start_wave_pressed() -> void:
	game_manager.start_next_wave()

func _update_ui() -> void:
	credits_label.text = "⚡ Credits: %d" % game_manager.credits
	wave_label.text = "🌊 Wave: %d" % game_manager.current_wave
