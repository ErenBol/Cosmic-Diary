class_name BossBeam
extends Area2D

enum State { HIDDEN, WARNING, FIRING }

const WARNING_TINT: Color = Color(1, 0.22, 0.2, 0.20)
const WARNING_LINE: Color = Color(1, 0.43, 0.32)
const WARNING_PULSE_HZ: float = 4.0

var _state: State = State.HIDDEN
var _beam_size: Vector2
var _warning_alpha: float

@onready var _hitbox: CollisionShape2D = $CollisionShape2D
@onready var _beam_visual: ColorRect = $BeamVisual


func warn(length: float, lane_width: float) -> void:
	_beam_size = Vector2(length, lane_width)
	var rectangle: RectangleShape2D = _hitbox.shape as RectangleShape2D
	rectangle.size = _beam_size
	_beam_visual.position = -_beam_size * 0.5
	_beam_visual.size = _beam_size
	_beam_visual.hide()
	_state = State.WARNING
	update_warning(0.0)


func update_warning(elapsed: float) -> void:
	_warning_alpha = 0.65 + 0.30 * sin(elapsed * TAU * WARNING_PULSE_HZ)
	queue_redraw()


func fire() -> void:
	_state = State.FIRING
	_hitbox.set_deferred("disabled", false)
	_beam_visual.show()
	EventBus.boss_beam_fired.emit()
	queue_redraw()


func clear() -> void:
	_state = State.HIDDEN
	_hitbox.set_deferred("disabled", true)
	_beam_visual.hide()
	queue_redraw()


func is_active() -> bool:
	return _state == State.FIRING


func _draw() -> void:
	if _state == State.HIDDEN:
		return
	var lane: Rect2 = Rect2(-_beam_size * 0.5, _beam_size)
	var left: Vector2 = Vector2(lane.position.x, 0.0)
	var right: Vector2 = Vector2(lane.end.x, 0.0)
	if _state == State.WARNING:
		var warning: Color = WARNING_LINE
		warning.a = _warning_alpha
		draw_rect(lane, WARNING_TINT)
		draw_line(left, right, warning, 3.0)
