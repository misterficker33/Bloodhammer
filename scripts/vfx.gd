extends Node

class_name VFX

static var world_env: WorldEnvironment
static var camera: Camera2D

static func setup_glow(parent: Node) -> void:
	world_env = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.02, 0.05, 1)
	env.glow_enabled = true
	env.glow_intensity = 1.3
	env.glow_bloom = 0.2
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.glow_hdr_threshold = 0.8
	world_env.environment = env
	parent.add_child(world_env)

static func setup_camera(parent: Node) -> void:
	camera = Camera2D.new()
	camera.position = Vector2(640, 360)
	camera.enabled = true
	parent.add_child(camera)

static func screen_shake(strength: float = 8.0, duration: float = 0.25) -> void:
	if camera == null:
		return
	var tween = camera.create_tween()
	for i in range(4):
		tween.tween_property(camera, "offset", Vector2(randf_range(-strength, strength), randf_range(-strength, strength)), duration / 4.0)
	tween.tween_property(camera, "offset", Vector2.ZERO, 0.05)

static func spawn_explosion(pos: Vector2, color: Color, parent: Node) -> void:
	var particles = GPUParticles2D.new()
	particles.position = pos
	particles.amount = 24
	particles.lifetime = 0.6
	particles.one_shot = true
	particles.explosiveness = 0.9
	var mat = ParticleProcessMaterial.new()
	mat.direction = Vector3(0, -1, 0)
	mat.spread = 180.0
	mat.initial_velocity_min = 80.0
	mat.initial_velocity_max = 220.0
	mat.gravity = Vector3(0, 300, 0)
	mat.scale_min = 0.5
	mat.scale_max = 1.5
	mat.color = color
	particles.process_material = mat
	parent.add_child(particles)
	particles.emitting = true
	particles.finished.connect(particles.queue_free)
