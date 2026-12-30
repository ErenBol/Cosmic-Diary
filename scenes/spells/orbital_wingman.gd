class_name OrbitalWingman
extends Node2D

signal expired(wingman: OrbitalWingman)

const BOLT_SCENE: PackedScene = preload("res://scenes/spells/wingman_bolt.tscn")
const TARGET_WIDTH: float = 52.0
const DURATION: float = 10.0
const FIRE_INTERVAL: float = 0.45
const BASE_OFFSET: Vector2 = Vector2(-24.0, -56.0)
const SLOT_OFFSETS: Array[Vector2] = [
	Vector2(-24.0, -56.0),
	Vector2(-24.0, 56.0),
	Vector2(-24.0, -108.0),
]
const ORBIT_RADIUS_X: float = 16.0
const ORBIT_RADIUS_Y: float = 12.0
const ORBIT_SPEED: float = 2.6
const FOLLOW_SMOOTHNESS: float = 10.0
const FADE_OUT_SECONDS: float = 0.35

var player: Node2D
var projectile_parent: Node2D
var slot_index: int = 0

var _remaining: float = DURATION
var _seconds_until_shot: float = 0.1
var _orbit_angle: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _muzzle: Marker2D = $Muzzle


static func get_slot_offset(index: int) -> Vector2:
	return SLOT_OFFSETS[clampi(index, 0, SLOT_OFFSETS.size() - 1)]


func _ready() -> void:
	_orbit_angle = float(slot_index) * 2.1
	if _sprite.texture != null:
		var texture_size: Vector2 = _sprite.texture.get_size()
		if texture_size.x > 0.0:
			_sprite.scale = Vector2.ONE * (TARGET_WIDTH / texture_size.x)


func get_remaining_time() -> float:
	return _remaining


func refresh_duration() -> void:
	_remaining = DURATION
	modulate.a = 1.0


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	if not is_instance_valid(player) or player.is_queued_for_deletion():
		expired.emit(self)
		queue_free()
		return

	_remaining -= world_delta
	if _remaining <= 0.0:
		expired.emit(self)
		queue_free()
		return
	if _remaining < FADE_OUT_SECONDS:
		modulate.a = clampf(_remaining / FADE_OUT_SECONDS, 0.0, 1.0)
	else:
		modulate.a = 1.0

	_orbit_angle += ORBIT_SPEED * world_delta
	var orbit_offset: Vector2 = Vector2(
		cos(_orbit_angle) * ORBIT_RADIUS_X,
		sin(_orbit_angle) * ORBIT_RADIUS_Y,
	)
	var viewport: Rect2 = get_viewport_rect()
	var target_pos: Vector2 = player.global_position + get_slot_offset(slot_index) + orbit_offset
	target_pos.x = clampf(target_pos.x, viewport.position.x + 32.0, viewport.end.x - 32.0)
	target_pos.y = clampf(target_pos.y, viewport.position.y + 44.0, viewport.end.y - 32.0)
	var blend: float = 1.0 - exp(-FOLLOW_SMOOTHNESS * world_delta)
	global_position = global_position.lerp(target_pos, blend)

	_seconds_until_shot -= world_delta
	if _seconds_until_shot <= 0.0:
		var target: BaseEnemy = _find_nearest_enemy()
		if target != null:
			_fire_bolt(target)
			_seconds_until_shot = FIRE_INTERVAL
		else:
			_seconds_until_shot = 0.0


func _fire_bolt(target: BaseEnemy) -> void:
	var container: Node2D = projectile_parent if is_instance_valid(projectile_parent) else get_parent() as Node2D
	if container == null:
		return
	var bolt: WingmanBolt = BOLT_SCENE.instantiate() as WingmanBolt
	var muzzle_pos: Vector2 = _muzzle.global_position
	bolt.position = container.to_local(muzzle_pos)
	bolt.rotation = muzzle_pos.angle_to_point(target.global_position)
	container.add_child(bolt)


func _find_nearest_enemy() -> BaseEnemy:
	var closest: BaseEnemy = null
	var closest_distance: float = INF
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		if not is_instance_valid(node) or node.is_queued_for_deletion() or node is not BaseEnemy:
			continue
		var enemy: BaseEnemy = node as BaseEnemy
		if not enemy.is_physics_processing():
			continue
		var distance: float = global_position.distance_squared_to(enemy.global_position)
		if distance < closest_distance:
			closest = enemy
			closest_distance = distance
	return closest
