class_name EnemyBullet
extends Area2D

signal deactivated(bullet: EnemyBullet)

const DEFAULT_TEXTURE: Texture2D = preload("res://assets/sprites/projectiles/bullet_enemy_milk.svg")
const EXIT_MARGIN: float = 28.0

var _velocity: Vector2
var activation_id: int = 0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _collision_shape: CollisionShape2D = $CollisionShape2D
@onready var _screen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D


func _ready() -> void:
	set_physics_process(false)
	_screen_notifier.screen_exited.connect(_recycle_if_offscreen)


func activate(world_position: Vector2, velocity: Vector2, custom_texture: Texture2D = null) -> void:
	activation_id += 1
	global_position = world_position
	rotation = velocity.angle()
	_velocity = velocity
	var use_custom: bool = custom_texture != null
	_sprite.texture = custom_texture if use_custom else DEFAULT_TEXTURE
	_collision_shape.scale = Vector2(2.3, 1.0) if use_custom else Vector2.ONE
	_screen_notifier.rect = Rect2(-28.0, -7.0, 56.0, 14.0) if use_custom else Rect2(-9.0, -5.0, 18.0, 10.0)
	_collision_shape.set_deferred("disabled", false)
	show()
	set_physics_process(true)


func deactivate() -> bool:
	if not is_physics_processing():
		return false
	set_physics_process(false)
	_collision_shape.set_deferred("disabled", true)
	hide()
	deactivated.emit(self)
	return true


func _physics_process(delta: float) -> void:
	global_position += _velocity * TimeManager.get_world_delta(delta)
	_recycle_if_offscreen()


func _recycle_if_offscreen() -> void:
	if not get_viewport_rect().grow(EXIT_MARGIN).has_point(global_position):
		deactivate()
