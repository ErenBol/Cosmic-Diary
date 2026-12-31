class_name CreamVortex
extends Node2D

const TRAVEL_SPEED: float = 640.0
const DURATION: float = 3.5
const PULL_RADIUS: float = 215.0
const BULLET_ERASE_RADIUS: float = 180.0
const PULL_STRENGTH: float = 210.0
const TICK_INTERVAL: float = 0.45
const TICK_DAMAGE: float = 2.4
const VIOLET: Color = Color("#A78BFA")
const CYAN: Color = Color("#38BDF8")
const CREAM: Color = Color("#FFF7E8")

var enemy_bullet_pool: EnemyBulletPool

var _target_x: float = 760.0
var _opened: bool = false
var _remaining: float = DURATION
var _elapsed: float = 0.0
var _tick_timer: float = 0.0


func _ready() -> void:
	var viewport: Rect2 = get_viewport_rect()
	_target_x = viewport.position.x + viewport.size.x * 0.62


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	_elapsed += world_delta
	if not _opened:
		global_position.x = move_toward(global_position.x, _target_x, TRAVEL_SPEED * world_delta)
		if absf(global_position.x - _target_x) <= 2.0:
			_opened = true
			_tick_timer = 0.0
		queue_redraw()
		return

	_remaining -= world_delta
	if _remaining <= 0.0:
		queue_free()
		return

	if is_instance_valid(enemy_bullet_pool):
		enemy_bullet_pool.erase_bullets_in_radius(global_position, BULLET_ERASE_RADIUS)

	_pull_enemies(world_delta)
	_tick_timer -= world_delta
	if _tick_timer <= 0.0:
		_tick_timer = TICK_INTERVAL
		_damage_enemies()
	queue_redraw()


func _pull_enemies(world_delta: float) -> void:
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		if node is not BaseEnemy or node is BossEnemy or not is_instance_valid(node) or node.is_queued_for_deletion():
			continue
		var enemy: BaseEnemy = node as BaseEnemy
		var offset: Vector2 = global_position - enemy.global_position
		var dist: float = offset.length()
		if dist > 12.0 and dist <= PULL_RADIUS:
			var pull_factor: float = 1.0 - (dist / PULL_RADIUS) * 0.5
			enemy.global_position += offset.normalized() * PULL_STRENGTH * pull_factor * world_delta


func _damage_enemies() -> void:
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		if node is BaseEnemy and is_instance_valid(node) and not node.is_queued_for_deletion():
			var enemy: BaseEnemy = node as BaseEnemy
			var reach: float = PULL_RADIUS + (enemy.get_effective_width() * 0.35 if enemy.enemy_data != null else 24.0)
			if enemy.global_position.distance_to(global_position) <= reach:
				enemy.take_damage(TICK_DAMAGE)


func _draw() -> void:
	if not _opened:
		draw_circle(Vector2.ZERO, 16.0, VIOLET)
		draw_circle(Vector2.ZERO, 8.0, CREAM)
		return
	var fade: float = clampf(_remaining / 0.55, 0.0, 1.0)
	var spin: float = _elapsed * 5.2
	var outer_r: float = PULL_RADIUS * (0.88 + 0.06 * sin(_elapsed * 7.0))
	var wash: Color = VIOLET
	wash.a = 0.16 * fade
	draw_circle(Vector2.ZERO, outer_r, wash)
	for ring_idx: int in range(3):
		var r: float = outer_r * (0.92 - float(ring_idx) * 0.25)
		var col: Color = VIOLET if ring_idx == 0 else (CYAN if ring_idx == 1 else CREAM)
		col.a = (0.78 - float(ring_idx) * 0.12) * fade
		var start_a: float = spin * (1.0 if ring_idx % 2 == 0 else -1.3) + float(ring_idx) * 1.4
		draw_arc(Vector2.ZERO, r, start_a, start_a + PI * 1.3, 36, col, 5.0 - float(ring_idx), true)
	var core: Color = CREAM
	core.a = 0.92 * fade
	draw_circle(Vector2.ZERO, 18.0, core)
