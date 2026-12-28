class_name EmpPulse
extends Node2D

const DAMAGE: float = 2.0
const STUN_DURATION: float = 2.5
const BOSS_ATTACK_DELAY: float = 1.2
const RING_DURATION: float = 0.48
const RING_COLOR: Color = Color("#60A5FA")
const CORE_COLOR: Color = Color("#E0F2FE")

var _max_radius: float = 1350.0
var _elapsed: float = 0.0


func _ready() -> void:
	var viewport: Rect2 = get_viewport_rect()
	_max_radius = _compute_max_corner_distance(viewport)
	_apply_emp_to_onscreen_enemies(viewport)
	queue_redraw()


func _process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	_elapsed += world_delta
	if _elapsed >= RING_DURATION:
		queue_free()
		return
	queue_redraw()


func _apply_emp_to_onscreen_enemies(viewport: Rect2) -> void:
	var enemies: Array[Node] = get_tree().get_nodes_in_group(&"enemies")
	for node: Node in enemies:
		if not is_instance_valid(node) or node.is_queued_for_deletion() or node is not BaseEnemy:
			continue
		var enemy: BaseEnemy = node as BaseEnemy
		var margin: float = enemy.get_effective_width() * 0.5 if enemy.enemy_data != null else 32.0
		if not viewport.grow(margin).has_point(enemy.global_position):
			continue
		enemy.take_damage(DAMAGE)
		if is_instance_valid(enemy) and not enemy.is_queued_for_deletion():
			if enemy is BossEnemy:
				var boss: BossEnemy = enemy as BossEnemy
				boss.apply_emp_slow(BOSS_ATTACK_DELAY)
			else:
				enemy.apply_stun(STUN_DURATION)


func _compute_max_corner_distance(viewport: Rect2) -> float:
	var corners: Array[Vector2] = [
		viewport.position,
		Vector2(viewport.end.x, viewport.position.y),
		Vector2(viewport.position.x, viewport.end.y),
		viewport.end,
	]
	var farthest: float = 0.0
	for corner: Vector2 in corners:
		farthest = maxf(farthest, global_position.distance_to(corner))
	return farthest + minf(viewport.size.x, viewport.size.y) * 0.066667


func _draw() -> void:
	var progress: float = clampf(_elapsed / RING_DURATION, 0.0, 1.0)
	var eased: float = 1.0 - pow(1.0 - progress, 2.5)
	var radius: float = lerpf(28.0, _max_radius, eased)
	var fade: float = 1.0 - progress

	var wash_color: Color = RING_COLOR
	wash_color.a = 0.14 * fade
	draw_circle(Vector2.ZERO, radius, wash_color)

	var outer_color: Color = RING_COLOR
	outer_color.a = 0.90 * fade
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 72, outer_color, lerpf(14.0, 2.5, progress), true)

	var core_color: Color = CORE_COLOR
	core_color.a = 0.95 * fade
	draw_arc(Vector2.ZERO, maxf(radius - 8.0, 6.0), 0.0, TAU, 72, core_color, lerpf(6.0, 1.5, progress), true)

	var trail_color: Color = RING_COLOR
	trail_color.a = 0.50 * fade
	draw_arc(Vector2.ZERO, radius * 0.78, 0.0, TAU, 56, trail_color, lerpf(4.0, 1.0, progress), true)
