extends Node

var world_scale: float = 1.0
var _remaining: float = 0.0


func _ready() -> void:
	set_process(false)


func get_world_delta(delta: float) -> float:
	return delta * world_scale


func trigger_time_slow(scale: float, duration: float) -> void:
	_remaining = maxf(duration, 0.0)
	world_scale = clampf(scale, 0.0, 1.0) if _remaining > 0.0 else 1.0
	set_process(_remaining > 0.0)
	EventBus.powerup_activated.emit(&"time_slow", _remaining)


func _process(delta: float) -> void:
	_remaining -= delta
	if _remaining <= 0.0:
		world_scale = 1.0
		set_process(false)
		EventBus.powerup_activated.emit(&"time_slow", 0.0)
