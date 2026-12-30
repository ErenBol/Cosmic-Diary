class_name MilkMine
extends Area2D

const MAX_HP: float = 2.0
const TARGET_WIDTH: float = 36.0
const LIFETIME: float = 3.8
const WARNING_WINDOW: float = 1.0
const DEFAULT_DRIFT_SPEED: float = 64.0
const BOB_AMPLITUDE: float = 14.0
const BOB_FREQUENCY: float = 0.9
const SPIN_SPEED: float = 0.8
const PROXIMITY_RADIUS_FRACTION: float = 0.159722
const BURST_BULLET_SPEED: float = 235.0
const EXIT_MARGIN_FRACTION: float = 0.03125
const HIT_FLASH_DURATION: float = 0.08
const WARNING_COLOR: Color = Color("#FF5C77")
const DESTROY_POP_COLOR: Color = Color("#FFD166")
const DIAGONAL_DIRECTIONS: Array[Vector2] = [
	Vector2(0.70710678, -0.70710678),
	Vector2(0.70710678, 0.70710678),
	Vector2(-0.70710678, -0.70710678),
	Vector2(-0.70710678, 0.70710678),
]

var player: Node2D
var enemy_bullet_pool: EnemyBulletPool
var drift_speed: float = DEFAULT_DRIFT_SPEED

var _hp: float = MAX_HP
var _base_y: float = 0.0
var _elapsed: float = 0.0
var _hit_flash_left: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group(&"mines")
	_base_y = global_position.y
	if _sprite.texture != null:
		var texture_size: Vector2 = _sprite.texture.get_size()
		if texture_size.x > 0.0:
			_sprite.scale = Vector2.ONE * (TARGET_WIDTH / texture_size.x)


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	_elapsed += world_delta
	if _hit_flash_left > 0.0:
		_hit_flash_left = maxf(_hit_flash_left - world_delta, 0.0)

	var bob_y: float = sin(_elapsed * TAU * BOB_FREQUENCY) * BOB_AMPLITUDE
	global_position = Vector2(global_position.x - drift_speed * world_delta, _base_y + bob_y)
	_sprite.rotation += SPIN_SPEED * world_delta

	var remaining: float = LIFETIME - _elapsed
	if _hit_flash_left > 0.0:
		_sprite.self_modulate = Color(1.5, 1.5, 1.5, 1.0)
	elif remaining <= WARNING_WINDOW:
		var pulse: float = 0.5 + 0.5 * sin(_elapsed * TAU * 6.0)
		_sprite.self_modulate = Color.WHITE.lerp(WARNING_COLOR, pulse * 0.75)
	else:
		_sprite.self_modulate = Color.WHITE

	var viewport: Rect2 = get_viewport_rect()
	var exit_margin: float = viewport.size.x * EXIT_MARGIN_FRACTION
	if global_position.x < viewport.position.x - exit_margin:
		queue_free()
		return

	var player_close: bool = (
		is_instance_valid(player)
		and not player.is_queued_for_deletion()
		and global_position.distance_to(player.global_position) <= viewport.size.y * PROXIMITY_RADIUS_FRACTION
	)
	if remaining <= 0.0 or player_close:
		_burst()


func take_damage(amount: float) -> void:
	if is_queued_for_deletion() or amount <= 0.0:
		return
	_hp = maxf(_hp - amount, 0.0)
	_hit_flash_left = HIT_FLASH_DURATION
	if _hp == 0.0:
		set_physics_process(false)
		_fire_hijacker_shrapnel()
		AudioManager.play_sfx("enemy_pop", 0.10, -4.0)
		EventBus.mine_popped.emit(global_position, DESTROY_POP_COLOR)
		queue_free()
		return
	AudioManager.play_sfx("enemy_hit", 0.10, -4.0)


func _fire_hijacker_shrapnel() -> void:
	var manager: Node = get_tree().get_first_node_in_group(&"run_mod_manager")
	var bullet_pool: Node = get_tree().get_first_node_in_group(&"bullet_pool")
	if manager == null or bullet_pool == null or not manager.has_method("has_mod"):
		return
	if not bool(manager.call("has_mod", "mine_hijacker")):
		return
	var damage: float = 2.0
	if manager.has_method("has_synergy") and bool(manager.call("has_synergy", "jackpot_cascade")):
		damage = 4.0
	for direction: Vector2 in DIAGONAL_DIRECTIONS:
		bullet_pool.call("spawn_bullet", global_position, direction * 480.0, damage, null, 0, 0, Color("#FFD166"))


func _burst() -> void:
	if is_queued_for_deletion():
		return
	set_physics_process(false)
	if is_instance_valid(enemy_bullet_pool):
		for direction: Vector2 in DIAGONAL_DIRECTIONS:
			enemy_bullet_pool.spawn_bullet(global_position, direction * BURST_BULLET_SPEED)
	AudioManager.play_sfx("enemy_pop", 0.08, -2.0)
	EventBus.mine_popped.emit(global_position, WARNING_COLOR)
	queue_free()
