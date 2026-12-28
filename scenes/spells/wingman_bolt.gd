class_name WingmanBolt
extends Area2D

const SPEED: float = 640.0
const TURN_RATE: float = 9.0
const DAMAGE: float = 1.0
const MAX_LIFETIME: float = 4.0
const EXIT_MARGIN: float = 40.0

var _lifetime: float = MAX_LIFETIME
var _hit: bool = false


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	_lifetime -= world_delta
	if _lifetime <= 0.0:
		queue_free()
		return

	var target: BaseEnemy = _find_nearest_enemy()
	if target != null:
		var heading: float = global_position.angle_to_point(target.global_position)
		global_rotation = rotate_toward(global_rotation, heading, TURN_RATE * world_delta)

	global_position += Vector2.from_angle(global_rotation) * SPEED * world_delta
	if not get_viewport_rect().grow(EXIT_MARGIN).has_point(global_position):
		queue_free()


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


func _on_area_entered(area: Area2D) -> void:
	if _hit or area is not BaseEnemy or area.is_queued_for_deletion():
		return
	_hit = true
	var enemy: BaseEnemy = area as BaseEnemy
	enemy.take_damage(DAMAGE)
	queue_free()
