class_name EnemyBullet
extends Area2D

signal deactivated(bullet: EnemyBullet)

const EXIT_MARGIN: float = 10.0

var _velocity: Vector2

@onready var _collision_shape: CollisionShape2D = $CollisionShape2D
@onready var _screen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D


func _ready() -> void:
	set_physics_process(false)
	_screen_notifier.screen_exited.connect(_recycle_if_offscreen)


func activate(world_position: Vector2, velocity: Vector2) -> void:
	global_position = world_position
	rotation = velocity.angle()
	_velocity = velocity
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
