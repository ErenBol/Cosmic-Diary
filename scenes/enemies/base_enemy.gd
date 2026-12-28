class_name BaseEnemy
extends Area2D

const HIT_FLASH_DURATION: float = 0.08
const ENTRY_OFFSET: float = 60.0
const HUD_MARGIN: float = 72.0
const BOTTOM_MARGIN: float = 48.0
const RETURN_Y_SPREAD: float = 72.0
const HOLD_BRAKE_RATE: float = 3.0
const HOLD_MIN_APPROACH_SPEED: float = 12.0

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

@onready var _visual: Sprite2D = $Sprite2D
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
	_visual.self_modulate = enemy_data.color
	var hull: CircleShape2D = _hitbox.shape as CircleShape2D
	hull.radius = enemy_data.target_width * 0.41


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	var formation_shooter: bool = enemy_data.move_pattern == EnemyData.MovePattern.FORMATION_SHOOTER
	var movement_y: float = 0.0
	if enemy_data.move_pattern != EnemyData.MovePattern.STRAIGHT:
		_elapsed += world_delta
		movement_y = sin(_elapsed * TAU * enemy_data.sine_frequency) * enemy_data.sine_amplitude

	var next_x: float = global_position.x - enemy_data.speed * world_delta
	if formation_shooter:
		next_x = _get_approach_x(_hold_x, world_delta)
	global_position = Vector2(next_x, _spawn_y + movement_y)

	if formation_shooter:
		if next_x == _hold_x and enemy_data.can_shoot:
			_fire_when_ready(world_delta)
	elif next_x < get_viewport_rect().position.x - ENTRY_OFFSET:
		global_position = get_spawn_position(get_viewport_rect(), enemy_data, player)
		_spawn_y = global_position.y
		_elapsed = 0.0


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


func take_damage(amount: float) -> void:
	if is_queued_for_deletion():
		return
	_hp = maxf(_hp - amount, 0.0)
	if _hp == 0.0:
		set_physics_process(false)
		queue_free()
		_on_health_changed()
		EventBus.enemy_killed.emit(enemy_data, global_position)
		return
	if _hit_flash != null:
		_hit_flash.kill()
	_visual.self_modulate = Color.WHITE
	_hit_flash = create_tween()
	_hit_flash.tween_property(_visual, "self_modulate", get_hit_flash_return_color(), HIT_FLASH_DURATION)
	_on_health_changed()


func get_hit_flash_return_color() -> Color:
	return enemy_data.color


func _on_health_changed() -> void:
	pass
