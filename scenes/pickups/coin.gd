class_name Coin
extends Area2D

signal recycled(coin: Coin)

const DRIFT_SPEED: float = 150.0
const MAGNET_START_SPEED: float = 120.0
const MAGNET_ACCELERATION: float = 1100.0
const MAGNET_MAX_SPEED: float = 900.0
const RADIUS: float = 8.0

var _value: int = 0
var _target: Node2D
var _magnet_speed: float = MAGNET_START_SPEED
var _magnet_speed_multiplier: float = 1.0

@onready var _collision_shape: CollisionShape2D = $CollisionShape2D
@onready var _screen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D


func _ready() -> void:
	add_to_group(&"coins")
	set_physics_process(false)
	_screen_notifier.screen_exited.connect(_recycle_if_left)


func activate(world_position: Vector2, value: int) -> void:
	global_position = world_position
	_value = value
	_target = null
	_magnet_speed_multiplier = 1.0
	_magnet_speed = MAGNET_START_SPEED
	_collision_shape.set_deferred("disabled", false)
	show()
	set_physics_process(true)


func start_magnet(target: Node2D, speed_multiplier: float = 1.0) -> void:
	if is_physics_processing():
		_target = target
		_magnet_speed_multiplier = maxf(speed_multiplier, 1.0)
		_magnet_speed = MAGNET_START_SPEED * _magnet_speed_multiplier


func is_active() -> bool:
	return is_physics_processing() and not is_queued_for_deletion()


func collect() -> void:
	if is_physics_processing():
		GameState.add_coins(_value)
		_recycle()


func _physics_process(delta: float) -> void:
	if is_instance_valid(_target):
		var maximum_speed: float = MAGNET_MAX_SPEED * _magnet_speed_multiplier
		var acceleration: float = MAGNET_ACCELERATION * _magnet_speed_multiplier
		_magnet_speed = move_toward(_magnet_speed, maximum_speed, acceleration * delta)
		global_position = global_position.move_toward(_target.global_position, _magnet_speed * delta)
	else:
		global_position.x -= DRIFT_SPEED * TimeManager.get_world_delta(delta)
	_recycle_if_left()


func _recycle_if_left() -> void:
	if is_physics_processing() and global_position.x + RADIUS < get_viewport_rect().position.x:
		_recycle()


func _recycle() -> void:
	set_physics_process(false)
	_collision_shape.set_deferred("disabled", true)
	hide()
	recycled.emit(self)
