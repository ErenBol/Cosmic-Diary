extends Node2D

const DEBUG_BOSS_COINS: int = 100
const DEBUG_PRIMARY_BOSS_LEVEL: int = 3
const LEVEL_CLEAR_SEQUENCE_SECONDS: float = 1.1
const LEVEL_CLEAR_VACUUM_SPEED: float = 3.0
const NOVA_BOMB_SCENE: PackedScene = preload("res://scenes/spells/nova_bomb.tscn")
const EMP_PULSE_SCENE: PackedScene = preload("res://scenes/spells/emp_pulse.tscn")
const ORBITAL_WINGMAN_SCENE: PackedScene = preload("res://scenes/spells/orbital_wingman.tscn")

var _run_finished: bool = false
var _won: bool = false
var _level_number: int
var _level_clear_in_progress: bool = false
var _active_wingman: OrbitalWingman

@onready var _wave_spawner: WaveSpawner = $WaveSpawner
@onready var _camera: Camera2D = $Camera2D
@onready var _upgrade_shop: UpgradeShop = $UpgradeShop
@onready var _player: Player = $Player
@onready var _coin_pool: CoinPool = $CoinPool
@onready var _enemy_bullet_pool: EnemyBulletPool = $EnemyBulletPool
@onready var _spells: Node2D = $Spells
@onready var _mines: Node2D = $Mines
@onready var _hazards: Node2D = $Hazards
@onready var _meteor_spawner: MeteorSpawner = $MeteorSpawner
@onready var _hud: GameHUD = $HUD
@onready var _score_tracker: ScoreTracker = $ScoreTracker


func _ready() -> void:
	_camera.position = get_viewport_rect().size * 0.5
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_wave_spawner.level_data = GameState.get_level_data()
	_level_number = _wave_spawner.level_data.level_number
	_meteor_spawner.level_number = _level_number
	EventBus.player_died.connect(_finish_run)
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.upgrade_shop_requested.connect(_open_upgrade_shop)
	EventBus.next_run_requested.connect(_continue_run)
	EventBus.level_select_requested.connect(_open_level_select)
	EventBus.spell_cast.connect(_on_spell_cast)
	EventBus.coins_changed.emit(GameState.coins)


func _on_viewport_size_changed() -> void:
	_camera.position = get_viewport_rect().size * 0.5


func _exit_tree() -> void:
	_active_wingman = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _upgrade_shop.visible:
			_upgrade_shop.close_overlay()
		elif _run_finished:
			_open_level_select()
		elif not _level_clear_in_progress:
			_hud.toggle_pause()


func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event.is_action_pressed(&"debug_reset_save"):
		var result: Error = GameState.reset_save()
		if result != OK:
			push_error("Could not reset the save (%s)." % error_string(result))
			return
		_restart_run()
	elif OS.is_debug_build() and event.is_action_pressed(&"debug_boss_level"):
		var target_boss_level: int = GameState.LEVELS.size() if GameState.current_level == DEBUG_PRIMARY_BOSS_LEVEL else DEBUG_PRIMARY_BOSS_LEVEL
		GameState.current_level = target_boss_level
		GameState.add_coins(DEBUG_BOSS_COINS)
		_restart_run()
	elif event.is_action_pressed(&"ui_cancel"):
		if _upgrade_shop.visible:
			_upgrade_shop.close_overlay()
			get_viewport().set_input_as_handled()
		elif not _run_finished and not _level_clear_in_progress:
			_hud.toggle_pause()
			get_viewport().set_input_as_handled()
	elif _run_finished:
		if event.is_action_pressed(&"restart_run"):
			_continue_run()


func _finish_run() -> void:
	if not _won:
		_score_tracker.finalize_run(_level_number - 1, _level_number, false, _player.current_hp, _player.max_hp)
	_run_finished = true
	get_tree().paused = true


func _on_level_completed(completed_level: int) -> void:
	if _level_clear_in_progress or _run_finished:
		return
	_won = true
	_level_clear_in_progress = true
	_clear_active_spells()
	_clear_active_mines()
	_clear_active_hazards()
	_coin_pool.vacuum_active_coins(_player, LEVEL_CLEAR_VACUUM_SPEED)
	_vacuum_active_powerups()
	await _player.fly_out_for_level_clear(LEVEL_CLEAR_SEQUENCE_SECONDS)
	while _coin_pool.has_active_coins() or _has_active_powerups():
		await get_tree().physics_frame
	_level_clear_in_progress = false
	_score_tracker.finalize_run(_level_number - 1, _level_number, true, _player.current_hp, _player.max_hp)
	_finish_run()
	EventBus.level_clear_sequence_finished.emit(completed_level)


func _vacuum_active_powerups() -> void:
	for node: Node in get_tree().get_nodes_in_group(&"pickups"):
		if node is PowerupPickup:
			var pickup: PowerupPickup = node as PowerupPickup
			if pickup.is_active():
				pickup.start_magnet(_player, LEVEL_CLEAR_VACUUM_SPEED)


func _has_active_powerups() -> bool:
	for node: Node in get_tree().get_nodes_in_group(&"pickups"):
		if node is PowerupPickup:
			var pickup: PowerupPickup = node as PowerupPickup
			if pickup.is_active():
				return true
	return false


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


func _open_level_select() -> void:
	_clear_active_spells()
	_clear_active_mines()
	_clear_active_hazards()
	get_tree().paused = false
	var result: Error = get_tree().change_scene_to_file("res://scenes/ui/level_select.tscn")
	if result != OK:
		push_error("Could not open level select (%s)." % error_string(result))


func _on_spell_cast(spell_id: String) -> void:
	if _run_finished or _level_clear_in_progress or not is_instance_valid(_player):
		return
	match spell_id:
		"nova_bomb":
			var bomb: NovaBomb = NOVA_BOMB_SCENE.instantiate() as NovaBomb
			bomb.enemy_bullet_pool = _enemy_bullet_pool
			bomb.position = _spells.to_local(_player.get_muzzle_global_position())
			_spells.add_child(bomb)
		"emp_zap":
			var emp: EmpPulse = EMP_PULSE_SCENE.instantiate() as EmpPulse
			emp.position = _spells.to_local(_player.global_position)
			_spells.add_child(emp)
		"orbital_wingman":
			if is_instance_valid(_active_wingman) and not _active_wingman.is_queued_for_deletion():
				_active_wingman.refresh_duration()
				return
			var wingman: OrbitalWingman = ORBITAL_WINGMAN_SCENE.instantiate() as OrbitalWingman
			wingman.player = _player
			wingman.projectile_parent = _spells
			wingman.position = _spells.to_local(_player.global_position + OrbitalWingman.BASE_OFFSET)
			_spells.add_child(wingman)
			_active_wingman = wingman


func _clear_active_spells() -> void:
	_active_wingman = null
	if not is_instance_valid(_spells):
		return
	for child: Node in _spells.get_children():
		child.queue_free()


func _clear_active_mines() -> void:
	if not is_instance_valid(_mines):
		return
	for child: Node in _mines.get_children():
		child.queue_free()


func _clear_active_hazards() -> void:
	_meteor_spawner.stop_and_clear()
	for child: Node in _hazards.get_children():
		child.queue_free()


func _restart_run() -> void:
	var tree: SceneTree = get_tree()
	tree.paused = false
	var result: Error = tree.reload_current_scene()
	if result == OK:
		TimeManager.trigger_time_slow(1.0, 0.0)
	else:
		push_error("Could not restart the run (%s)." % error_string(result))
