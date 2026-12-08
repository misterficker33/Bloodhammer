extends Node

class_name SFX

static var player: AudioStreamPlayer

static func setup(parent: Node) -> void:
	player = AudioStreamPlayer.new()
	parent.add_child(player)

static func _play(freq: float, duration: float, volume: float = 0.3, type: int = 0) -> void:
	if player == null:
		return
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = 22050
	gen.buffer_length = duration
	player.stream = gen
	player.volume_db = linear_to_db(volume)
	player.play()
	var frames = int(22050 * duration)
	var playback = player.get_stream_playback() as AudioStreamGeneratorPlayback
	var t = 0.0
	for i in range(frames):
		var s = sin(t * TAU * freq) * (1.0 - float(i) / frames)
		if type == 1:
			s = sign(s) * 0.5
		playback.push_frame(Vector2(s, s))
		t += 1.0 / 22050

static func shoot() -> void:
	_play(880, 0.08, 0.15)

static func explosion() -> void:
	_play(120, 0.3, 0.4, 1)

static func hit_wall() -> void:
	_play(70, 0.25, 0.5, 1)

static func coin() -> void:
	_play(1200, 0.1, 0.2)

static func upgrade() -> void:
	_play(660, 0.2, 0.3)
