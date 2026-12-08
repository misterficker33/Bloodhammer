extends Node

class_name SFX

static var player: AudioStreamPlayer
static var sounds: Dictionary = {}

static func setup(parent: Node) -> void:
	player = AudioStreamPlayer.new()
	parent.add_child(player)
	sounds = {
		"shoot": preload("res://assets/sfx/shoot.wav"),
		"explosion": preload("res://assets/sfx/explosion.wav"),
		"hit": preload("res://assets/sfx/hit.wav"),
		"coin": preload("res://assets/sfx/coin.wav"),
		"upgrade": preload("res://assets/sfx/upgrade.wav"),
	}

static func _play(name: String, volume: float = 0.5) -> void:
	if player == null or not sounds.has(name):
		return
	player.stream = sounds[name]
	player.volume_db = linear_to_db(volume)
	player.play()

static func shoot() -> void:
	_play("shoot", 0.25)

static func explosion() -> void:
	_play("explosion", 0.5)

static func hit_wall() -> void:
	_play("hit", 0.6)

static func coin() -> void:
	_play("coin", 0.35)

static func upgrade() -> void:
	_play("upgrade", 0.5)
