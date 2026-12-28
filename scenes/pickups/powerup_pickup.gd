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

@onready var _visual: Polygon2D = $Polygon2D
@onready var _crate: Node2D = $Crate
@onready var _crate_body: Polygon2D = $Crate/Body


func _ready() -> void:
	if pickup_data.pickup_type == PickupData.PickupType.WEAPON_CRATE:
		_visual.hide()
		_crate_body.color = pickup_data.weapon_data.accent_color
		_crate.show()
	else:
		_visual.polygon = pickup_data.shape
		_visual.color = pickup_data.color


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
