extends Node2D

const DEBUG_SLOW_SCALE: float = 0.35
const DEBUG_SLOW_DURATION: float = 3.0
const DEBUG_BOSS_COINS: int = 100

var _run_finished: bool = false
var _won: bool = false
var _level_number: int

@onready var _wave_spawner: WaveSpawner = $WaveSpawner
@onready var _upgrade_shop: UpgradeShop = $UpgradeShop


func _ready() -> void:
	_wave_spawner.level_data = GameState.get_level_data()
	_level_number = _wave_spawner.level_data.level_number
	EventBus.player_died.connect(_finish_run)
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.upgrade_shop_requested.connect(_open_upgrade_shop)
	EventBus.next_run_requested.connect(_continue_run)
	EventBus.coins_changed.emit(GameState.coins)


func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event.is_action_pressed(&"debug_reset_save"):
		var result: Error = GameState.reset_save()
		if result != OK:
			push_error("Could not reset the save (%s)." % error_string(result))
			return
		_restart_run()
	elif OS.is_debug_build() and event.is_action_pressed(&"debug_boss_level"):
		GameState.current_level = GameState.LEVELS.size()
		GameState.add_coins(DEBUG_BOSS_COINS)
		_restart_run()
	elif _run_finished:
		if event.is_action_pressed(&"restart_run"):
			_continue_run()
	elif event.is_action_pressed(&"debug_time_slow"):
		TimeManager.trigger_time_slow(DEBUG_SLOW_SCALE, DEBUG_SLOW_DURATION)


func _finish_run() -> void:
	_run_finished = true
	get_tree().paused = true


func _on_level_completed(_completed_level: int) -> void:
	_won = true
	_finish_run()


func _open_upgrade_shop() -> void:
	if _run_finished:
		_upgrade_shop.open(_won, _won and GameState.is_final_level(_level_number))


func _continue_run() -> void:
	if not _run_finished:
		return
	if _won and GameState.current_level == _level_number:
		var result: Error = GameState.advance_level()
		if result != OK:
			push_error("Could not advance the level (%s)." % error_string(result))
			return
	_restart_run()


func _restart_run() -> void:
	var tree: SceneTree = get_tree()
	var result: Error = tree.reload_current_scene()
	if result == OK:
		TimeManager.trigger_time_slow(1.0, 0.0)
		tree.paused = false
	else:
		push_error("Could not restart the run (%s)." % error_string(result))
