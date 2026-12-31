class_name MirrorAegis
extends Node2D

const DURATION: float = 4.0
const DOME_RADIUS: float = 112.0
const COUNTER_SPEED: float = 960.0
const COUNTER_DAMAGE: float = 3.2
const TEAL_RIM: Color = Color("#2EC4B6")
const GOLD_SPARK: Color = Color("#FFD166")

var player: Node2D
var enemy_bullet_pool: EnemyBulletPool
var bullet_pool: Node

var _remaining: float = DURATION
var _elapsed: float = 0.0


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	if not is_instance_valid(player) or player.is_queued_for_deletion():
		queue_free()
		return
	global_position = player.global_position
	_elapsed += world_delta
	_remaining -= world_delta
	if _remaining <= 0.0:
		queue_free()
		return
	_reflect_nearby_bullets()
	queue_redraw()


func _reflect_nearby_bullets() -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var radius_sq: float = DOME_RADIUS * DOME_RADIUS
	for child: Node in enemy_bullet_pool.get_children():
		if child is not EnemyBullet:
			continue
		var bullet: EnemyBullet = child as EnemyBullet
		if not bullet.is_physics_processing():
			continue
		if bullet.global_position.distance_squared_to(global_position) <= radius_sq:
			var origin: Vector2 = bullet.global_position
			if bullet.deactivate():
				_fire_counter_bolt(origin)


func _fire_counter_bolt(origin: Vector2) -> void:
	if not is_instance_valid(bullet_pool) or not bullet_pool.has_method("spawn_bullet"):
		return
	var dir: Vector2 = Vector2.RIGHT
	var nearest: Node2D = _find_nearest_enemy(origin)
	if nearest != null:
		dir = origin.direction_to(nearest.global_position)
	bullet_pool.call("spawn_bullet", origin, dir * COUNTER_SPEED, COUNTER_DAMAGE, null, 0, 0, GOLD_SPARK)


func _find_nearest_enemy(origin: Vector2) -> Node2D:
	var best: Node2D = null
	var best_dist: float = INF
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		if node is BaseEnemy and is_instance_valid(node) and not node.is_queued_for_deletion():
			var d: float = origin.distance_squared_to((node as Node2D).global_position)
			if d < best_dist:
				best_dist = d
				best = node as Node2D
	return best


func _draw() -> void:
	var fade: float = clampf(_remaining / 0.6, 0.0, 1.0)
	var pulse: float = 0.5 + 0.5 * sin(_elapsed * TAU * 3.0)
	var radius: float = DOME_RADIUS + pulse * 4.0
	var fill: Color = TEAL_RIM
	fill.a = 0.14 * fade
	draw_circle(Vector2.ZERO, radius, fill)
	var rim: Color = TEAL_RIM.lerp(GOLD_SPARK, pulse * 0.45)
	rim.a = 0.88 * fade
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, rim, 4.0, true)
	var inner: Color = GOLD_SPARK
	inner.a = 0.55 * fade
	draw_arc(Vector2.ZERO, radius - 9.0, _elapsed * 2.4, _elapsed * 2.4 + PI * 1.35, 32, inner, 2.2, true)
