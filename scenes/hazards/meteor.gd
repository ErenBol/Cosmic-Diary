class_name Meteor
extends Area2D

const ROCK_TEXTURE: Texture2D = preload("res://assets/sprites/hazards/meteor_rock.png")
const MILK_BLOCK_TEXTURE: Texture2D = preload("res://assets/sprites/hazards/meteor_milk_block.png")
const ROCK_WIDTH: float = 66.0
const MILK_BLOCK_WIDTH: float = 74.0
const HIT_FLASH_DURATION: float = 0.08
const EXIT_MARGIN: float = 140.0

var _hp: float = 2.0
var _velocity: Vector2 = Vector2.ZERO
var _spin_speed: float = 0.0
var _pop_tint: Color = Color("#FF9F1C")
var _hit_flash_left: float = 0.0
var _entered_screen: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	add_to_group(&"hazards")
	var shared_shape: CircleShape2D = _collision_shape.shape as CircleShape2D
	_collision_shape.shape = shared_shape.duplicate() as CircleShape2D


func configure(velocity: Vector2, is_milk_block: bool) -> void:
	_velocity = velocity
	_spin_speed = randf_range(-3.0, 3.0)
	var target_width: float = MILK_BLOCK_WIDTH if is_milk_block else ROCK_WIDTH
	_sprite.texture = MILK_BLOCK_TEXTURE if is_milk_block else ROCK_TEXTURE
	var texture_size: Vector2 = _sprite.texture.get_size()
	_sprite.scale = Vector2.ONE * (target_width / texture_size.x)
	var circle: CircleShape2D = _collision_shape.shape as CircleShape2D
	circle.radius = target_width * 0.40
	_hp = 4.5 if is_milk_block else 3.0
	_pop_tint = Color("#FFF9F0") if is_milk_block else Color("#FF9F1C")


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	if _hit_flash_left > 0.0:
		_hit_flash_left = maxf(_hit_flash_left - world_delta, 0.0)
		_sprite.self_modulate = Color(1.6, 1.6, 1.6, 1.0) if _hit_flash_left > 0.0 else Color.WHITE
	global_position += _velocity * world_delta
	_sprite.rotation += _spin_speed * world_delta
	var viewport: Rect2 = get_viewport_rect()
	if viewport.has_point(global_position):
		_entered_screen = true
	if _entered_screen and not viewport.grow(EXIT_MARGIN).has_point(global_position):
		queue_free()
		return
	if _entered_screen and (
		global_position.x < viewport.position.x - 120.0
		or global_position.y > viewport.end.y + 120.0
		or (_velocity.y < 0.0 and global_position.y < viewport.position.y - 160.0)
	):
		queue_free()


func take_damage(amount: float) -> void:
	if is_queued_for_deletion() or amount <= 0.0:
		return
	_hp = maxf(_hp - amount, 0.0)
	_hit_flash_left = HIT_FLASH_DURATION
	_sprite.self_modulate = Color(1.6, 1.6, 1.6, 1.0)
	if _hp <= 0.0:
		set_physics_process(false)
		_fire_hijacker_shrapnel()
		AudioManager.play_sfx("enemy_pop", 0.10, -4.0)
		EventBus.meteor_destroyed.emit(global_position, _pop_tint)
		if randf() < 0.35:
			EventBus.coin_drop_requested.emit(global_position, 1)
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
	for index: int in range(4):
		var angle: float = deg_to_rad(45.0 + float(index) * 90.0)
		bullet_pool.call("spawn_bullet", global_position, Vector2.from_angle(angle) * 480.0, damage, null, 0, 0, Color("#FFD166"))


func shatter_on_player_contact() -> void:
	if is_queued_for_deletion():
		return
	set_physics_process(false)
	EventBus.meteor_destroyed.emit(global_position, _pop_tint)
	queue_free()
