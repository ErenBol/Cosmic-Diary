class_name CaramelMortarBomb
extends Node2D

const FLIGHT_DURATION: float = 0.95
const ARC_HEIGHT: float = 95.0
const BURST_SPEED: float = 250.0
const BURST_COUNT: int = 5
const BOMB_COLOR: Color = Color("#F97316")
const RING_COLOR: Color = Color("#FFD166")
const WARN_COLOR: Color = Color("#FF5C77")

var start_pos: Vector2 = Vector2.ZERO
var target_pos: Vector2 = Vector2.ZERO
var enemy_bullet_pool: EnemyBulletPool
var projectile_texture: Texture2D

var _elapsed: float = 0.0


func _ready() -> void:
	add_to_group(&"mines")
	global_position = target_pos
	queue_redraw()


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	_elapsed += world_delta
	if _elapsed >= FLIGHT_DURATION:
		_detonate()
		return
	queue_redraw()


func _detonate() -> void:
	if is_queued_for_deletion():
		return
	set_physics_process(false)
	if is_instance_valid(enemy_bullet_pool):
		var speed: float = BURST_SPEED * GameState.get_enemy_bullet_speed_mult()
		for index: int in range(BURST_COUNT):
			var angle: float = TAU * float(index) / float(BURST_COUNT) + 0.3
			enemy_bullet_pool.spawn_bullet(target_pos, Vector2.from_angle(angle) * speed, projectile_texture)
	AudioManager.play_sfx("enemy_pop", 0.08, -3.0)
	queue_free()


func _draw() -> void:
	var t: float = clampf(_elapsed / FLIGHT_DURATION, 0.0, 1.0)
	var ring_r: float = lerpf(42.0, 16.0, t)
	var ring_col: Color = RING_COLOR.lerp(WARN_COLOR, t)
	ring_col.a = 0.40 + 0.55 * t
	draw_arc(Vector2.ZERO, ring_r, 0.0, TAU, 28, ring_col, 2.5, true)
	var fill_col: Color = ring_col
	fill_col.a = 0.14 + 0.18 * t
	draw_circle(Vector2.ZERO, ring_r, fill_col)

	var local_start: Vector2 = start_pos - target_pos
	var bomb_pos: Vector2 = local_start.lerp(Vector2.ZERO, t)
	bomb_pos.y -= sin(t * PI) * ARC_HEIGHT
	draw_circle(bomb_pos, 11.0, Color("#16192C"))
	draw_circle(bomb_pos, 8.5, BOMB_COLOR)
	draw_circle(bomb_pos + Vector2(-2.0, -2.0), 3.5, RING_COLOR)
