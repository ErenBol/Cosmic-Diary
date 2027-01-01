extends Node

var world_scale: float = 1.0
var _remaining: float = 0.0
var _hitstop_scale: float = 1.0
var _hitstop_remaining: float = 0.0


func _ready() -> void:
	set_process(false)


func get_world_delta(delta: float) -> float:
	return delta * world_scale * _hitstop_scale


func trigger_time_slow(scale: float, duration: float) -> void:
	_remaining = maxf(duration, 0.0)
	world_scale = clampf(scale, 0.0, 1.0) if _remaining > 0.0 else 1.0
	if _remaining <= 0.0:
		_hitstop_remaining = 0.0
		_hitstop_scale = 1.0
	set_process(_remaining > 0.0 or _hitstop_remaining > 0.0)
	EventBus.powerup_activated.emit(&"time_slow", _remaining)


func trigger_hitstop(duration: float, scale: float = 0.08) -> void:
	if duration <= 0.0:
		return
	_hitstop_remaining = maxf(_hitstop_remaining, duration)
	_hitstop_scale = minf(_hitstop_scale, clampf(scale, 0.02, 1.0))
	set_process(true)


func _process(delta: float) -> void:
	if _remaining > 0.0:
		_remaining -= delta
		if _remaining <= 0.0:
			_remaining = 0.0
			world_scale = 1.0
			EventBus.powerup_activated.emit(&"time_slow", 0.0)
	if _hitstop_remaining > 0.0:
		_hitstop_remaining -= delta
		if _hitstop_remaining <= 0.0:
			_hitstop_remaining = 0.0
			_hitstop_scale = 1.0
	if _remaining <= 0.0 and _hitstop_remaining <= 0.0:
		set_process(false)
