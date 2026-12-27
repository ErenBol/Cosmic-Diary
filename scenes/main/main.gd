extends Node2D

const DEBUG_SLOW_SCALE: float = 0.35
const DEBUG_SLOW_DURATION: float = 3.0

var _run_finished: bool = false


func _ready() -> void:
	EventBus.player_died.connect(_finish_run)
	EventBus.level_completed.connect(_finish_run.unbind(1))
	EventBus.coins_changed.emit(GameState.coins)


func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event.is_action_pressed(&"debug_reset_save"):
		var result: Error = GameState.reset_save()
		if result != OK:
			push_error("Could not reset the save (%s)." % error_string(result))
			return
		_restart_run()
	elif _run_finished:
		if event.is_action_pressed(&"restart_run"):
			_restart_run()
	elif event.is_action_pressed(&"debug_time_slow"):
		TimeManager.trigger_time_slow(DEBUG_SLOW_SCALE, DEBUG_SLOW_DURATION)


func _finish_run() -> void:
	_run_finished = true
	get_tree().paused = true


func _restart_run() -> void:
	var tree: SceneTree = get_tree()
	var result: Error = tree.reload_current_scene()
	if result == OK:
		TimeManager.trigger_time_slow(1.0, 0.0)
		tree.paused = false
	else:
		push_error("Could not restart the run (%s)." % error_string(result))
