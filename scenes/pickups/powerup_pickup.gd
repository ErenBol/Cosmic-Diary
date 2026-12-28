class_name PowerupPickup
extends Area2D

const DRIFT_SPEED: float = 150.0
const MAGNET_START_SPEED: float = 120.0
const MAGNET_ACCELERATION: float = 1100.0
const MAGNET_MAX_SPEED: float = 900.0
const EXIT_MARGIN: float = 18.0

@export var pickup_data: PickupData

var _target: Node2D
var _magnet_speed: float = MAGNET_START_SPEED

@onready var _visual: Sprite2D = $Sprite2D


func _ready() -> void:
	_visual.texture = pickup_data.icon_texture
	_visual.self_modulate = pickup_data.color
	var icon_size: Vector2 = _visual.texture.get_size()
	_visual.scale = Vector2.ONE * (36.0 / maxf(icon_size.x, icon_size.y))


func start_magnet(target: Node2D) -> void:
	_target = target


func collect() -> PickupData:
	if is_queued_for_deletion():
		return null
	hide()
	set_physics_process(false)
	queue_free()
	return pickup_data


func _physics_process(delta: float) -> void:
	if is_instance_valid(_target):
		_magnet_speed = move_toward(_magnet_speed, MAGNET_MAX_SPEED, MAGNET_ACCELERATION * delta)
		global_position = global_position.move_toward(_target.global_position, _magnet_speed * delta)
	else:
		global_position.x -= DRIFT_SPEED * TimeManager.get_world_delta(delta)
	if global_position.x + EXIT_MARGIN < get_viewport_rect().position.x:
		queue_free()
