class_name BaseEnemy
extends Area2D

const HIT_FLASH_DURATION: float = 0.08
const ENTRY_OFFSET: float = 60.0
const HUD_MARGIN: float = 72.0
const BOTTOM_MARGIN: float = 48.0
const RETURN_Y_SPREAD: float = 72.0
const HOLD_BRAKE_RATE: float = 3.0
const HOLD_MIN_APPROACH_SPEED: float = 12.0
const IDLE_BOB_HEIGHT: float = 2.0
const IDLE_TILT_DEGREES: float = 4.0
const IDLE_BOB_FREQUENCY: float = 0.8
const SEPARATION_RADIUS_MIN: float = 56.0
const SEPARATION_WIDTH_MULTIPLIER: float = 0.8
const SEPARATION_SPEED: float = 48.0
const STUN_TINT: Color = Color("#60A5FA")
const STUN_JITTER_PX: float = 3.0

@export var enemy_data: EnemyData

var player: Node2D
var enemy_bullet_pool: EnemyBulletPool
var formation_hold_x: float = INF

var _hp: float
var _spawn_y: float
var _elapsed: float
var _hit_flash: Tween
var _hold_x: float
var _seconds_until_shot: float
var _visual_elapsed: float
var _stun_remaining: float = 0.0

@onready var _visual: Sprite2D = $Sprite2D
@onready var _hit_flash_material: ShaderMaterial = _visual.material as ShaderMaterial
@onready var _hitbox: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_hp = enemy_data.max_hp
	_spawn_y = global_position.y
	add_to_group(&"enemies")
	if enemy_data.move_pattern == EnemyData.MovePattern.FORMATION_SHOOTER:
		_hold_x = formation_hold_x
		if is_inf(_hold_x):
			_hold_x = randf_range(enemy_data.hold_x_min, enemy_data.hold_x_max)
	_visual.texture = enemy_data.sprite_texture
	var texture_size: Vector2 = _visual.texture.get_size()
	var visual_scale: float = enemy_data.target_width / texture_size.x
	_visual.scale = Vector2.ONE * visual_scale
	_visual.self_modulate = Color.WHITE
	var hull: CircleShape2D = _hitbox.shape as CircleShape2D
	hull.radius = enemy_data.target_width * 0.41


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	if _stun_remaining > 0.0:
		_stun_remaining = maxf(_stun_remaining - world_delta, 0.0)
		if _stun_remaining > 0.0:
			_visual.position = Vector2(
				randf_range(-STUN_JITTER_PX, STUN_JITTER_PX),
				randf_range(-STUN_JITTER_PX, STUN_JITTER_PX),
			)
			return
		_visual.position = Vector2.ZERO
		_visual.self_modulate = Color.WHITE
	_visual_elapsed += world_delta
	var idle_phase: float = _visual_elapsed * TAU * IDLE_BOB_FREQUENCY
	_visual.position.y = sin(idle_phase) * IDLE_BOB_HEIGHT
	_visual.rotation_degrees = sin(idle_phase) * IDLE_TILT_DEGREES
	_update_chase_lane(world_delta)
	var formation_shooter: bool = enemy_data.move_pattern == EnemyData.MovePattern.FORMATION_SHOOTER
	var movement_y: float = 0.0
	if enemy_data.move_pattern != EnemyData.MovePattern.STRAIGHT:
		_elapsed += world_delta
		movement_y = sin(_elapsed * TAU * enemy_data.sine_frequency) * enemy_data.sine_amplitude

	var next_x: float = global_position.x - enemy_data.speed * world_delta
	if formation_shooter:
		next_x = _get_approach_x(_hold_x, world_delta)
	global_position = Vector2(next_x, _spawn_y + movement_y)
	_apply_enemy_separation(world_delta, movement_y)

	if formation_shooter:
		if next_x == _hold_x and enemy_data.can_shoot:
			_fire_when_ready(world_delta)
	elif next_x < get_viewport_rect().position.x - ENTRY_OFFSET:
		global_position = get_spawn_position(get_viewport_rect(), enemy_data, player)
		_spawn_y = global_position.y
		_elapsed = 0.0


func _update_chase_lane(world_delta: float) -> void:
	if enemy_data.chase_y_speed <= 0.0 or not is_instance_valid(player) or player.is_queued_for_deletion():
		return
	if global_position.x <= player.global_position.x + enemy_data.chase_stop_margin_x:
		return
	var bounds: Vector2 = get_spawn_y_bounds(get_viewport_rect(), enemy_data)
	var target_y: float = clampf(player.global_position.y, bounds.x, bounds.y)
	_spawn_y = move_toward(_spawn_y, target_y, enemy_data.chase_y_speed * world_delta)


func _apply_enemy_separation(world_delta: float, movement_y: float) -> void:
	var separation_radius: float = maxf(SEPARATION_RADIUS_MIN, enemy_data.target_width * SEPARATION_WIDTH_MULTIPLIER)
	var separation_direction: Vector2 = Vector2.ZERO
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		if node == self or node is BossEnemy or node.is_queued_for_deletion():
			continue
		if node is not BaseEnemy:
			continue
		var other: BaseEnemy = node as BaseEnemy
		if not other.is_physics_processing():
			continue
		var away: Vector2 = global_position - other.global_position
		var distance: float = away.length()
		if distance >= separation_radius:
			continue
		if distance == 0.0:
			away = Vector2.UP if get_instance_id() < other.get_instance_id() else Vector2.DOWN
		else:
			away /= distance
		var influence: float = (separation_radius - distance) / separation_radius
		separation_direction += away * influence
	if separation_direction == Vector2.ZERO:
		return
	var maximum_step: float = SEPARATION_SPEED * world_delta
	var separation_step: Vector2 = (separation_direction * maximum_step).limit_length(maximum_step)
	var bounds: Vector2 = get_spawn_y_bounds(get_viewport_rect(), enemy_data)
	_spawn_y = clampf(_spawn_y + separation_step.y, bounds.x, bounds.y)
	var viewport: Rect2 = get_viewport_rect()
	var extent: float = enemy_data.target_width * 0.5
	var top: float = viewport.position.y + HUD_MARGIN + extent
	var bottom: float = viewport.end.y - BOTTOM_MARGIN - extent
	var actual_y: float = clampf(_spawn_y + movement_y, top, bottom)
	global_position = Vector2(global_position.x + separation_step.x, actual_y)


static func get_spawn_position(viewport_rect: Rect2, data: EnemyData, target: Node2D = null) -> Vector2:
	var bounds: Vector2 = get_spawn_y_bounds(viewport_rect, data)
	var min_y: float = bounds.x
	var max_y: float = bounds.y
	if is_instance_valid(target) and not target.is_queued_for_deletion():
		var target_y: float = clampf(target.global_position.y, min_y, max_y)
		min_y = maxf(min_y, target_y - RETURN_Y_SPREAD)
		max_y = minf(max_y, target_y + RETURN_Y_SPREAD)
	return Vector2(viewport_rect.end.x + ENTRY_OFFSET, randf_range(min_y, max_y))


static func get_spawn_y_bounds(viewport_rect: Rect2, data: EnemyData) -> Vector2:
	var extent: float = data.target_width * 0.5
	if data.move_pattern != EnemyData.MovePattern.STRAIGHT:
		extent += absf(data.sine_amplitude)
	return Vector2(
		viewport_rect.position.y + HUD_MARGIN + extent,
		viewport_rect.end.y - BOTTOM_MARGIN - extent,
	)


func _get_approach_x(goal_x: float, world_delta: float) -> float:
	var distance: float = absf(global_position.x - goal_x)
	var approach_speed: float = minf(enemy_data.speed, maxf(distance * HOLD_BRAKE_RATE, HOLD_MIN_APPROACH_SPEED))
	return move_toward(global_position.x, goal_x, approach_speed * world_delta)


func _fire_when_ready(world_delta: float) -> void:
	if not is_instance_valid(player) or player.is_queued_for_deletion():
		return
	if not is_instance_valid(enemy_bullet_pool):
		return
	_seconds_until_shot -= world_delta
	if _seconds_until_shot > 0.0:
		return
	var muzzle: Vector2 = global_position + Vector2.LEFT * enemy_data.size
	var direction: Vector2 = muzzle.direction_to(player.global_position)
	enemy_bullet_pool.spawn_bullet(muzzle, direction * enemy_data.projectile_speed)
	_seconds_until_shot = enemy_data.fire_interval


func get_contact_damage() -> int:
	return 0 if is_queued_for_deletion() else enemy_data.contact_damage


func apply_stun(duration: float) -> void:
	if is_queued_for_deletion() or duration <= 0.0:
		return
	_stun_remaining = maxf(_stun_remaining, duration)
	_visual.self_modulate = STUN_TINT


func take_damage(amount: float) -> void:
	if is_queued_for_deletion():
		return
	if _hit_flash != null:
		_hit_flash.kill()
	_hit_flash_material.set_shader_parameter("flash_amount", 1.0)
	_hit_flash = create_tween()
	_hit_flash.tween_property(_hit_flash_material, "shader_parameter/flash_amount", 0.0, HIT_FLASH_DURATION)
	AudioManager.play_sfx("enemy_hit")
	_hp = maxf(_hp - amount, 0.0)
	if _hp == 0.0:
		set_physics_process(false)
		queue_free()
		_on_health_changed()
		EventBus.enemy_killed.emit(enemy_data, global_position)
		return
	_on_health_changed()


func _on_health_changed() -> void:
	pass
