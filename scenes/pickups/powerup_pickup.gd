class_name PowerupPickup
extends Area2D

const DRIFT_SPEED: float = 150.0
const MAGNET_START_SPEED: float = 120.0
const MAGNET_ACCELERATION: float = 1100.0
const MAGNET_MAX_SPEED: float = 900.0
const EXIT_MARGIN: float = 18.0
const IDLE_BOB_HEIGHT: float = 2.0
const IDLE_TILT_DEGREES: float = 4.0
const IDLE_BOB_FREQUENCY: float = 0.8
const STANDARD_ICON_SIZE: float = 36.0
const SPELL_ICON_SIZE: float = 42.0
const JACKPOT_ICON_SIZE: float = 46.0
const SPELL_PULSE_AMPLITUDE: float = 0.08
const SPELL_PULSE_FREQUENCY: float = 2.2
const JACKPOT_GLOW_COLOR: Color = Color(1.0, 0.82, 0.42, 0.34)

@export var pickup_data: PickupData

var _target: Node2D
var _magnet_speed: float = MAGNET_START_SPEED
var _magnet_speed_multiplier: float = 1.0
var _idle_elapsed: float
var _base_scale: Vector2 = Vector2.ONE

@onready var _visual: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group(&"pickups")
	if pickup_data == null or pickup_data.icon_texture == null:
		return
	_visual.texture = pickup_data.icon_texture
	_visual.self_modulate = Color.WHITE
	var icon_size: Vector2 = _visual.texture.get_size()
	var target_size: float = STANDARD_ICON_SIZE
	if pickup_data.pickup_type == PickupData.PickupType.JACKPOT_CHEST:
		target_size = JACKPOT_ICON_SIZE
	elif pickup_data.pickup_type == PickupData.PickupType.SPELL_CHARGE:
		target_size = SPELL_ICON_SIZE
	_base_scale = Vector2.ONE * (target_size / maxf(icon_size.x, icon_size.y))
	_visual.scale = _base_scale


func start_magnet(target: Node2D, speed_multiplier: float = 1.0) -> void:
	if is_queued_for_deletion():
		return
	_target = target
	_magnet_speed_multiplier = maxf(speed_multiplier, 1.0)
	_magnet_speed = MAGNET_START_SPEED * _magnet_speed_multiplier


func is_active() -> bool:
	return is_physics_processing() and not is_queued_for_deletion()


func collect() -> PickupData:
	if is_queued_for_deletion():
		return null
	hide()
	set_physics_process(false)
	queue_free()
	return pickup_data


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	_idle_elapsed += world_delta
	var idle_phase: float = _idle_elapsed * TAU * IDLE_BOB_FREQUENCY
	_visual.position.y = sin(idle_phase) * IDLE_BOB_HEIGHT
	_visual.rotation_degrees = sin(idle_phase) * IDLE_TILT_DEGREES
	if pickup_data != null and pickup_data.pickup_type == PickupData.PickupType.JACKPOT_CHEST:
		var pulse: float = 1.0 + sin(_idle_elapsed * TAU * 3.0) * 0.12
		_visual.scale = _base_scale * pulse
		queue_redraw()
	elif pickup_data != null and pickup_data.pickup_type == PickupData.PickupType.SPELL_CHARGE:
		var pulse: float = 1.0 + sin(_idle_elapsed * TAU * SPELL_PULSE_FREQUENCY) * SPELL_PULSE_AMPLITUDE
		_visual.scale = _base_scale * pulse
	if is_instance_valid(_target):
		_magnet_speed = move_toward(
			_magnet_speed,
			MAGNET_MAX_SPEED * _magnet_speed_multiplier,
			MAGNET_ACCELERATION * _magnet_speed_multiplier * delta,
		)
		global_position = global_position.move_toward(_target.global_position, _magnet_speed * delta)
	else:
		global_position.x -= DRIFT_SPEED * world_delta
	if global_position.x + EXIT_MARGIN < get_viewport_rect().position.x:
		queue_free()


func _draw() -> void:
	if pickup_data == null or pickup_data.pickup_type != PickupData.PickupType.JACKPOT_CHEST:
		return
	var pulse: float = 0.5 + 0.5 * sin(_idle_elapsed * TAU * 3.0)
	var outer: Color = JACKPOT_GLOW_COLOR
	outer.a = 0.18 + pulse * 0.18
	draw_circle(Vector2.ZERO, 30.0 + pulse * 5.0, outer)
	draw_arc(Vector2.ZERO, 26.0 + pulse * 3.0, 0.0, TAU, 24, Color(1.0, 0.92, 0.62, 0.55), 2.0, true)
