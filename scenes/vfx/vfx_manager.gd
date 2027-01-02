extends Node2D

const PARTICLE_CIRCLE: Texture2D = preload("res://assets/sprites/vfx/particle_circle.svg")
const PARTICLE_STAR: Texture2D = preload("res://assets/sprites/vfx/particle_star.svg")
const GOLD_COLOR: Color = Color("#FFD166")
const TIME_SLOW_COLOR: Color = Color("#60A5FA")
const DOUBLE_ATTACK_COLOR: Color = Color("#FB923C")
const NOVA_CORAL_COLOR: Color = Color("#FF5C77")
const MILK_CORE_COLOR: Color = Color("#FFF7E8")
const WINGMAN_TEAL_COLOR: Color = Color("#2EC4B6")
const FLOATING_TEXT_SCRIPT: Script = preload("res://scenes/vfx/floating_text.gd")

var _camera_shake: Tween
var _ignore_initial_coins_changed: bool = true

@onready var _camera: Camera2D = $"../Camera2D"


func _ready() -> void:
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.coins_changed.connect(_on_coins_changed)
	EventBus.powerup_activated.connect(_on_powerup_activated)
	EventBus.player_hit.connect(_on_player_hit)
	EventBus.boss_beam_fired.connect(_on_boss_beam_fired)
	EventBus.boss_defeated.connect(_on_boss_defeated)
	EventBus.nova_bomb_detonated.connect(_on_nova_bomb_detonated)
	EventBus.spell_cast.connect(_on_spell_cast)
	EventBus.mine_popped.connect(_on_mine_popped)
	EventBus.meteor_destroyed.connect(_on_meteor_destroyed)
	EventBus.callout_requested.connect(_on_callout_requested)
	EventBus.player_grazed.connect(_on_player_grazed)
	EventBus.jackpot_collected.connect(_on_jackpot_collected)
	EventBus.overdrive_activated.connect(_on_overdrive_activated)
	EventBus.elite_killed.connect(_on_elite_killed)


func reset_all() -> void:
	if _camera_shake != null and _camera_shake.is_running():
		_camera_shake.kill()
	_camera_shake = null
	if is_instance_valid(_camera):
		_camera.offset = Vector2.ZERO
	for child: Node in get_children():
		if child is CPUParticles2D or child is FloatingText:
			child.queue_free()
	_ignore_initial_coins_changed = true


func _on_enemy_killed(enemy_data: EnemyData, world_position: Vector2) -> void:
	_emit_burst(world_position, enemy_data.color, 14, PARTICLE_CIRCLE, 55.0, 145.0, 0.55)


func _on_coins_changed(_total: int) -> void:
	if _ignore_initial_coins_changed:
		_ignore_initial_coins_changed = false
		return
	_emit_burst(_get_player_position(), GOLD_COLOR, 7, PARTICLE_STAR, 35.0, 90.0, 0.45)


func _on_powerup_activated(powerup_id: StringName, duration: float) -> void:
	if duration <= 0.0:
		return
	var sparkle_color: Color = _get_powerup_color(powerup_id)
	_emit_burst(_get_player_position(), sparkle_color, 10, PARTICLE_STAR, 45.0, 115.0, 0.55)


func _on_player_hit(_damage: float) -> void:
	_shake_camera(5.0, 0.15)
	_vibrate(45)


func _on_boss_beam_fired() -> void:
	_shake_camera(4.0, 0.2)


func _on_boss_defeated(world_position: Vector2) -> void:
	TimeManager.trigger_hitstop(0.095, 0.06)
	_emit_burst(world_position, GOLD_COLOR, 42, PARTICLE_STAR, 75.0, 240.0, 1.25)
	_emit_burst(world_position + Vector2(16.0, -10.0), Color("#2EC4B6"), 30, PARTICLE_CIRCLE, 55.0, 190.0, 0.95)
	_emit_burst(world_position + Vector2(-14.0, 12.0), Color("#FF5C77"), 26, PARTICLE_STAR, 65.0, 200.0, 0.85)
	_shake_camera(11.5, 0.38)
	_vibrate(110)
	_spawn_callout(world_position + Vector2(0.0, -34.0), "+12 COINS!", GOLD_COLOR)


func _on_elite_killed(world_position: Vector2) -> void:
	_emit_burst(world_position, GOLD_COLOR, 22, PARTICLE_STAR, 65.0, 195.0, 1.05)
	_emit_burst(world_position, MILK_CORE_COLOR, 14, PARTICLE_CIRCLE, 50.0, 150.0, 0.80)
	_shake_camera(6.2, 0.22)
	_vibrate(45)


func _on_nova_bomb_detonated(world_position: Vector2) -> void:
	_emit_burst(world_position, MILK_CORE_COLOR, 30, PARTICLE_CIRCLE, 95.0, 260.0, 1.05)
	_emit_burst(world_position, NOVA_CORAL_COLOR, 26, PARTICLE_STAR, 80.0, 235.0, 0.95)
	_emit_burst(world_position, GOLD_COLOR, 16, PARTICLE_STAR, 60.0, 180.0, 0.8)
	_shake_camera(9.0, 0.30)
	_vibrate(65)


func _on_spell_cast(spell_id: String) -> void:
	match spell_id:
		"emp_zap":
			_emit_burst(_get_player_position(), TIME_SLOW_COLOR, 18, PARTICLE_STAR, 75.0, 210.0, 0.85)
			_shake_camera(3.5, 0.16)
			_vibrate(30)
		"orbital_wingman":
			_emit_burst(_get_player_position(), WINGMAN_TEAL_COLOR, 14, PARTICLE_STAR, 45.0, 130.0, 0.7)


func _on_callout_requested(world_position: Vector2, text: String, tint: Color) -> void:
	_spawn_callout(world_position, text, tint)


func _spawn_callout(world_position: Vector2, text: String, tint: Color) -> void:
	var floating_text: FloatingText = FLOATING_TEXT_SCRIPT.new() as FloatingText
	floating_text.position = to_local(world_position)
	add_child(floating_text)
	floating_text.setup(text, tint)


func _vibrate(duration_ms: int) -> void:
	if not GameState.is_haptics_enabled() or DisplayServer.get_name() == "headless":
		return
	if OS.get_name() == "Android" or OS.get_name() == "iOS":
		Input.vibrate_handheld(duration_ms)


func _on_mine_popped(world_position: Vector2, tint: Color) -> void:
	_emit_burst(world_position, tint, 9, PARTICLE_CIRCLE, 40.0, 110.0, 0.48)


func _on_meteor_destroyed(world_position: Vector2, tint: Color) -> void:
	_emit_burst(world_position, tint, 12, PARTICLE_CIRCLE, 55.0, 155.0, 0.62)


func _on_player_grazed(world_position: Vector2, _graze_count: int) -> void:
	_emit_burst(world_position, Color("#60A5FA"), 8, PARTICLE_STAR, 40.0, 105.0, 0.48)
	_vibrate(15)


func _on_jackpot_collected(world_position: Vector2, _bonus_coins: int, _bonus_text: String) -> void:
	_emit_burst(world_position, GOLD_COLOR, 32, PARTICLE_STAR, 70.0, 210.0, 1.1)
	_emit_burst(world_position, Color("#4ADE80"), 20, PARTICLE_CIRCLE, 55.0, 170.0, 0.85)
	_emit_burst(world_position, MILK_CORE_COLOR, 16, PARTICLE_STAR, 50.0, 150.0, 0.8)
	_shake_camera(5.5, 0.22)
	_vibrate(55)


func _on_overdrive_activated(_duration: float) -> void:
	var pos: Vector2 = _get_player_position()
	_emit_burst(pos, GOLD_COLOR, 26, PARTICLE_STAR, 80.0, 230.0, 1.0)
	_emit_burst(pos, NOVA_CORAL_COLOR, 16, PARTICLE_CIRCLE, 60.0, 180.0, 0.8)
	_shake_camera(4.5, 0.20)
	_vibrate(45)


func _get_player_position() -> Vector2:
	var player_node: Node = get_tree().get_first_node_in_group(&"player")
	if player_node is Node2D:
		var player: Node2D = player_node as Node2D
		return player.global_position
	return _camera.get_screen_center_position()


func _get_powerup_color(powerup_id: StringName) -> Color:
	match powerup_id:
		&"time_slow":
			return TIME_SLOW_COLOR
		&"double_attack":
			return DOUBLE_ATTACK_COLOR
		_:
			return Color("#4ADE80")


func _emit_burst(world_position: Vector2, tint: Color, particle_count: int, particle_texture: Texture2D, speed_min: float, speed_max: float, particle_scale: float) -> void:
	var particles: CPUParticles2D = CPUParticles2D.new()
	particles.position = world_position
	particles.amount = particle_count
	particles.lifetime = 0.42
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.texture = particle_texture
	particles.direction = Vector2.UP
	particles.spread = 180.0
	particles.gravity = Vector2.ZERO
	particles.initial_velocity_min = speed_min
	particles.initial_velocity_max = speed_max
	particles.scale_amount_min = particle_scale * 0.65
	particles.scale_amount_max = particle_scale
	particles.color = tint
	particles.finished.connect(particles.queue_free)
	add_child(particles)
	particles.emitting = true


func _shake_camera(strength: float, duration: float) -> void:
	if not GameState.is_screen_shake_enabled() or not is_instance_valid(_camera):
		return
	if _camera_shake != null:
		_camera_shake.kill()
	var shake_angle: float = randf_range(0.0, TAU)
	_camera.offset = Vector2.from_angle(shake_angle) * strength
	_camera_shake = create_tween()
	_camera_shake.tween_property(_camera, "offset", Vector2.ZERO, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
