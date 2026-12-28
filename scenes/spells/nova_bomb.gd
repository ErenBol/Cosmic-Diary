class_name NovaBomb
extends Area2D

const TRAVEL_SPEED: float = 680.0
const TRAVEL_VIEWPORT_FRACTION: float = 0.55
const RIGHT_EDGE_MARGIN: float = 48.0
const BLAST_RADIUS: float = 260.0
const ENEMY_DAMAGE: float = 6.0
const BOSS_DAMAGE: float = 12.0
const SHOCKWAVE_DURATION: float = 0.42
const OUTER_RING_COLOR: Color = Color("#FF5C77")
const INNER_RING_COLOR: Color = Color("#FFF7E8")
const CORE_RING_COLOR: Color = Color("#FFD166")

var enemy_bullet_pool: EnemyBulletPool

var _max_travel: float = 704.0
var _traveled: float = 0.0
var _detonated: bool = false
var _ring_elapsed: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	var viewport: Rect2 = get_viewport_rect()
	var target_travel: float = viewport.size.x * TRAVEL_VIEWPORT_FRACTION
	var available_x: float = maxf(viewport.end.x - RIGHT_EDGE_MARGIN - global_position.x, 64.0)
	_max_travel = minf(target_travel, available_x)
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	if _detonated:
		_ring_elapsed += world_delta
		if _ring_elapsed >= SHOCKWAVE_DURATION:
			queue_free()
			return
		queue_redraw()
		return

	var step: float = TRAVEL_SPEED * world_delta
	global_position.x += step
	_traveled += step
	if _traveled >= _max_travel:
		_detonate()


func _on_area_entered(area: Area2D) -> void:
	if _detonated or area is not BaseEnemy or area.is_queued_for_deletion():
		return
	_detonate()


func _detonate() -> void:
	if _detonated:
		return
	_detonated = true
	_sprite.hide()
	_collision_shape.set_deferred("disabled", true)
	set_deferred("monitoring", false)

	var blast_center: Vector2 = global_position
	var enemies: Array[Node] = get_tree().get_nodes_in_group(&"enemies")
	for node: Node in enemies:
		if not is_instance_valid(node) or node.is_queued_for_deletion() or node is not BaseEnemy:
			continue
		var enemy: BaseEnemy = node as BaseEnemy
		var is_boss: bool = enemy is BossEnemy
		var extra_reach: float = enemy.enemy_data.target_width * 0.35 if is_boss and enemy.enemy_data != null else 0.0
		if blast_center.distance_to(enemy.global_position) <= BLAST_RADIUS + extra_reach:
			enemy.take_damage(BOSS_DAMAGE if is_boss else ENEMY_DAMAGE)

	if is_instance_valid(enemy_bullet_pool):
		enemy_bullet_pool.erase_bullets_in_radius(blast_center, BLAST_RADIUS)

	var mines: Array[Node] = get_tree().get_nodes_in_group(&"mines")
	for node: Node in mines:
		if not is_instance_valid(node) or node.is_queued_for_deletion() or node is not MilkMine:
			continue
		var mine: MilkMine = node as MilkMine
		if blast_center.distance_to(mine.global_position) <= BLAST_RADIUS:
			mine.take_damage(ENEMY_DAMAGE)

	EventBus.nova_bomb_detonated.emit(blast_center)
	queue_redraw()


func _draw() -> void:
	if not _detonated:
		return
	var progress: float = clampf(_ring_elapsed / SHOCKWAVE_DURATION, 0.0, 1.0)
	var eased: float = 1.0 - pow(1.0 - progress, 3.0)
	var radius: float = lerpf(24.0, BLAST_RADIUS, eased)
	var fade: float = 1.0 - progress

	var fill_color: Color = OUTER_RING_COLOR
	fill_color.a = 0.24 * fade
	draw_circle(Vector2.ZERO, radius, fill_color)

	var outer_color: Color = OUTER_RING_COLOR
	outer_color.a = 0.92 * fade
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, outer_color, lerpf(16.0, 3.0, progress), true)

	var inner_color: Color = INNER_RING_COLOR
	inner_color.a = 0.95 * fade
	draw_arc(Vector2.ZERO, maxf(radius - 10.0, 4.0), 0.0, TAU, 64, inner_color, lerpf(8.0, 1.5, progress), true)

	var core_color: Color = CORE_RING_COLOR
	core_color.a = 0.70 * fade
	draw_arc(Vector2.ZERO, radius * 0.65, 0.0, TAU, 48, core_color, lerpf(5.0, 1.0, progress), true)
