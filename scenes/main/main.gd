extends Node2D

const DEBUG_BOSS_COINS: int = 100
const DEBUG_PRIMARY_BOSS_LEVEL: int = 3
const LEVEL_CLEAR_SEQUENCE_SECONDS: float = 1.1
const LEVEL_CLEAR_VACUUM_SPEED: float = 3.0
const DRAFT_OPEN_DELAY_SECONDS: float = 0.85
const NOVA_BOMB_SCENE: PackedScene = preload("res://scenes/spells/nova_bomb.tscn")
const EMP_PULSE_SCENE: PackedScene = preload("res://scenes/spells/emp_pulse.tscn")
const ORBITAL_WINGMAN_SCENE: PackedScene = preload("res://scenes/spells/orbital_wingman.tscn")
const MIRROR_AEGIS_SCENE: PackedScene = preload("res://scenes/spells/mirror_aegis.tscn")
const CREAM_VORTEX_SCENE: PackedScene = preload("res://scenes/spells/cream_vortex.tscn")
const HYPER_BEAM_SCENE: PackedScene = preload("res://scenes/spells/hyper_beam.tscn")
const MAX_ACTIVE_WINGMEN: int = 3

var _run_finished: bool = false
var _won: bool = false
var _level_number: int
var _level_clear_in_progress: bool = false
var _endless_checkpoint_open: bool = false
var _active_wingmen: Array[OrbitalWingman] = []
var _run_mod_manager: RunModManager
var _run_serial: int = 0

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
	_run_mod_manager = get_node_or_null("RunModManager") as RunModManager
	if _run_mod_manager == null:
		_run_mod_manager = RunModManager.new()
		_run_mod_manager.name = "RunModManager"
		add_child(_run_mod_manager)
	_player.run_mod_manager = _run_mod_manager
	_player.enemy_bullet_pool = _enemy_bullet_pool
	_player.score_tracker = _score_tracker
	_score_tracker.add_to_group(&"score_tracker")
	if GameState.endless_mode_active:
		GameState.reset_endless_pot()
		_wave_spawner.start_endless()
		_meteor_spawner.reset_for_level(2)
		_score_tracker.reset_for_endless()
	else:
		_meteor_spawner.level_number = _level_number
		_score_tracker.reset_for_run(_wave_spawner.level_data)
	EventBus.player_died.connect(_finish_run)
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.upgrade_shop_requested.connect(_open_upgrade_shop)
	EventBus.next_run_requested.connect(_continue_run)
	EventBus.level_select_requested.connect(_open_level_select)
	EventBus.spell_cast.connect(_on_spell_cast)
	EventBus.wave_cleared.connect(_on_wave_cleared)
	EventBus.boss_defeated.connect(_on_boss_defeated)
	EventBus.endless_checkpoint_reached.connect(_on_endless_checkpoint_reached)
	EventBus.endless_decision_made.connect(_on_endless_decision_made)
	EventBus.run_mod_selected.connect(_on_run_mod_selected)
	EventBus.instant_retry_requested.connect(reset_run_in_memory)
	EventBus.coins_changed.emit(GameState.coins)
	_play_stage_music()


func _play_stage_music() -> void:
	var sector: int = GameState.endless_sector if GameState.endless_mode_active else (
		_wave_spawner.level_data.sector_theme if _wave_spawner.level_data != null and _wave_spawner.level_data.sector_theme > 0 else ((_level_number - 1) / 3) + 1
	)
	AudioManager.play_stage_bgm(sector, 0.55)


func _on_viewport_size_changed() -> void:
	_camera.position = get_viewport_rect().size * 0.5


func _exit_tree() -> void:
	_active_wingmen.clear()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _hud.is_tutorial_open():
			_hud.advance_tutorial_from_back()
			return
		if _endless_checkpoint_open or (_run_mod_manager != null and _run_mod_manager.is_draft_open()):
			return
		if _upgrade_shop.visible:
			_upgrade_shop.close_overlay()
		elif _run_finished:
			_open_level_select()
		elif not _level_clear_in_progress:
			_hud.toggle_pause()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		if not _run_finished and not _level_clear_in_progress and not _endless_checkpoint_open and not get_tree().paused and not _hud.is_tutorial_open():
			if _run_mod_manager == null or not _run_mod_manager.is_draft_open():
				_hud.pause_for_focus_loss()


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_pc_debug_enabled():
		if event.is_action_pressed(&"debug_boss_level"):
			var boss_levels: Array[int] = []
			for index: int in range(GameState.LEVELS.size()):
				if GameState.LEVELS[index].has_boss:
					boss_levels.append(index + 1)
			var next_boss_level: int = DEBUG_PRIMARY_BOSS_LEVEL
			for boss_level: int in boss_levels:
				if boss_level > GameState.current_level:
					next_boss_level = boss_level
					break
			if next_boss_level == DEBUG_PRIMARY_BOSS_LEVEL and not boss_levels.is_empty():
				next_boss_level = boss_levels[0]
			var target_boss_level: int = next_boss_level
			GameState.endless_mode_active = false
			GameState.endless_pot_collecting = false
			GameState.current_level = target_boss_level
			GameState.add_coins(DEBUG_BOSS_COINS)
			reset_run_in_memory(true)
			return
		var key_event: InputEventKey = event as InputEventKey
		if key_event != null and key_event.pressed and not key_event.echo:
			match key_event.physical_keycode:
				KEY_F1:
					GameState.debug_god_mode = not GameState.debug_god_mode
					var status_text: String = "DEV: GOD MODE ON" if GameState.debug_god_mode else "DEV: GOD MODE OFF"
					if is_instance_valid(_player):
						EventBus.callout_requested.emit(_player.global_position + Vector2(0.0, -44.0), status_text, Color("#4ADE80") if GameState.debug_god_mode else Color("#FF5C77"))
					print("[%s]" % status_text)
					get_viewport().set_input_as_handled()
					return
				KEY_F4:
					if not _run_finished and not _level_clear_in_progress and not get_tree().paused and not _hud.is_tutorial_open():
						_enemy_bullet_pool.reset_all()
						_clear_active_mines()
						_wave_spawner.debug_skip_wave()
						EventBus.callout_requested.emit(_player.global_position + Vector2(0.0, -44.0), "DEV: SKIP WAVE", Color("#60A5FA"))
						get_viewport().set_input_as_handled()
					return
				KEY_F5:
					if not _run_finished and not _level_clear_in_progress and not get_tree().paused and not _hud.is_tutorial_open() and is_instance_valid(_run_mod_manager):
						if _run_mod_manager.request_draft():
							get_tree().paused = true
						get_viewport().set_input_as_handled()
					return
				KEY_F6:
					if not _run_finished and not _level_clear_in_progress and not get_tree().paused and not _hud.is_tutorial_open():
						_wave_spawner.set_physics_process(false)
						for child: Node in _wave_spawner.get_children():
							child.queue_free()
						_enemy_bullet_pool.reset_all()
						_clear_active_mines()
						if GameState.endless_mode_active:
							EventBus.endless_checkpoint_reached.emit(
								_wave_spawner.get_endless_sector(),
								GameState.endless_unbanked_coins,
								GameState.endless_pot_multiplier,
								GameState.get_endless_next_multiplier(),
							)
						else:
							EventBus.level_completed.emit(_level_number)
						get_viewport().set_input_as_handled()
					return
	if event.is_action_pressed(&"ui_cancel"):
		if _hud.is_tutorial_open():
			_hud.advance_tutorial_from_back()
			get_viewport().set_input_as_handled()
		elif _endless_checkpoint_open or (_run_mod_manager != null and _run_mod_manager.is_draft_open()):
			get_viewport().set_input_as_handled()
		elif _upgrade_shop.visible:
			_upgrade_shop.close_overlay()
			get_viewport().set_input_as_handled()
		elif not _run_finished and not _level_clear_in_progress:
			_hud.toggle_pause()
			get_viewport().set_input_as_handled()
	elif _run_finished and not _upgrade_shop.visible:
		if event.is_action_pressed(&"restart_run"):
			_continue_run()


func _finish_run() -> void:
	if not _won:
		if GameState.endless_mode_active:
			_score_tracker.finalize_endless_run(_wave_spawner.get_endless_wave_reached(), _wave_spawner.get_endless_sector(), false)
		else:
			_score_tracker.finalize_run(_level_number - 1, _level_number, false, _player.current_hp, _player.max_hp)
	_run_finished = true
	get_tree().paused = true


func _on_level_completed(completed_level: int) -> void:
	if _level_clear_in_progress or _run_finished:
		return
	var serial: int = _run_serial
	_won = true
	_level_clear_in_progress = true
	_clear_active_spells()
	_clear_active_mines()
	_clear_active_hazards()
	_coin_pool.vacuum_active_coins(_player, LEVEL_CLEAR_VACUUM_SPEED)
	_vacuum_active_powerups()
	await _player.fly_out_for_level_clear(LEVEL_CLEAR_SEQUENCE_SECONDS)
	if _run_serial != serial:
		return
	while _coin_pool.has_active_coins() or _has_active_powerups():
		await get_tree().physics_frame
		if _run_serial != serial:
			return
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
		var replay_mode: bool = GameState.endless_mode_active or (_won and GameState.is_final_level(_level_number))
		_upgrade_shop.open(_won, replay_mode)


func _continue_run() -> void:
	if not _run_finished:
		return
	if GameState.endless_mode_active:
		reset_run_in_memory(true)
		return
	var advancing_after_win: bool = _won
	if _won and GameState.current_level == _level_number:
		var result: Error = GameState.advance_level()
		if result != OK:
			push_error("Could not advance the level (%s)." % error_string(result))
			return
	reset_run_in_memory(advancing_after_win)


func _open_level_select() -> void:
	GameState.endless_mode_active = false
	GameState.endless_pot_collecting = false
	_clear_active_spells()
	_clear_active_mines()
	_clear_active_hazards()
	TimeManager.trigger_time_slow(1.0, 0.0)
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
			_prune_and_sync_wingmen()
			if _active_wingmen.size() >= MAX_ACTIVE_WINGMEN:
				var oldest: OrbitalWingman = _active_wingmen[0]
				for candidate: OrbitalWingman in _active_wingmen:
					if candidate.get_remaining_time() < oldest.get_remaining_time():
						oldest = candidate
				oldest.refresh_duration()
				return
			var slot: int = _active_wingmen.size()
			var wingman: OrbitalWingman = ORBITAL_WINGMAN_SCENE.instantiate() as OrbitalWingman
			wingman.player = _player
			wingman.projectile_parent = _spells
			wingman.slot_index = slot
			wingman.position = _spells.to_local(_player.global_position + OrbitalWingman.get_slot_offset(slot))
			wingman.expired.connect(_on_wingman_expired)
			_spells.add_child(wingman)
			_active_wingmen.append(wingman)
			_prune_and_sync_wingmen()
		"mirror_aegis":
			var aegis: MirrorAegis = MIRROR_AEGIS_SCENE.instantiate() as MirrorAegis
			aegis.player = _player
			aegis.enemy_bullet_pool = _enemy_bullet_pool
			aegis.bullet_pool = get_node_or_null("BulletPool")
			aegis.position = _spells.to_local(_player.global_position)
			_spells.add_child(aegis)
		"cream_vortex":
			var vortex: CreamVortex = CREAM_VORTEX_SCENE.instantiate() as CreamVortex
			vortex.enemy_bullet_pool = _enemy_bullet_pool
			vortex.position = _spells.to_local(_player.get_muzzle_global_position())
			_spells.add_child(vortex)
		"hyper_beam":
			var beam: HyperBeam = HYPER_BEAM_SCENE.instantiate() as HyperBeam
			beam.player = _player
			beam.position = _spells.to_local(_player.get_muzzle_global_position())
			_spells.add_child(beam)


func _on_boss_defeated(_world_position: Vector2) -> void:
	_clear_active_hazards()
	_clear_active_mines()
	_enemy_bullet_pool.reset_all()


func _on_endless_checkpoint_reached(_sector: int, _unbanked_coins: int, _current_mult: float, _next_mult: float) -> void:
	_endless_checkpoint_open = true
	_clear_active_hazards()
	_clear_active_mines()
	_enemy_bullet_pool.reset_all()
	get_tree().paused = true


func _on_endless_decision_made(bank_and_exit: bool) -> void:
	_endless_checkpoint_open = false
	if bank_and_exit:
		get_tree().paused = false
		_extract_endless_run()
		return
	GameState.advance_endless_sector()
	var background: ScrollingBackground = get_node_or_null("ScrollingBackground") as ScrollingBackground
	if background != null:
		background.refresh_theme()
		_meteor_spawner.reset_for_level(mini(GameState.endless_sector * 3, 24))
	_wave_spawner.continue_endless_next_sector()
	_play_stage_music()
	get_tree().paused = false


func _extract_endless_run() -> void:
	if _level_clear_in_progress or _run_finished:
		return
	var serial: int = _run_serial
	_won = true
	_level_clear_in_progress = true
	_clear_active_spells()
	_clear_active_mines()
	_clear_active_hazards()
	_coin_pool.vacuum_active_coins(_player, LEVEL_CLEAR_VACUUM_SPEED)
	_vacuum_active_powerups()
	await _player.fly_out_for_level_clear(LEVEL_CLEAR_SEQUENCE_SECONDS)
	if _run_serial != serial:
		return
	while _coin_pool.has_active_coins() or _has_active_powerups():
		await get_tree().physics_frame
		if _run_serial != serial:
			return
	_level_clear_in_progress = false
	_score_tracker.finalize_endless_run(_wave_spawner.get_endless_wave_reached(), _wave_spawner.get_endless_sector(), true)
	_finish_run()
	EventBus.level_clear_sequence_finished.emit(0)


func _on_wave_cleared(wave_number: int) -> void:
	if GameState.endless_mode_active:
		var wave_in_sector: int = ((wave_number - 1) % WaveSpawner.ENDLESS_WAVES_PER_SECTOR) + 1
		if wave_in_sector == WaveSpawner.ENDLESS_WAVES_PER_SECTOR:
			_clear_active_hazards()
			_clear_active_mines()
			_enemy_bullet_pool.reset_all()
			return
		var can_endless_draft: bool = (wave_number == 2 or wave_number == 4 or (wave_in_sector == 3 and _run_mod_manager.get_active_mods().size() < 4))
		if not can_endless_draft or not is_instance_valid(_run_mod_manager):
			return
		var serial_endless: int = _run_serial
		await get_tree().create_timer(DRAFT_OPEN_DELAY_SECONDS, false).timeout
		if _run_serial != serial_endless or _run_finished or _level_clear_in_progress or _endless_checkpoint_open or not is_instance_valid(_run_mod_manager):
			return
		if _run_mod_manager.request_draft():
			get_tree().paused = true
		return
	var total_waves: int = _wave_spawner.level_data.waves.size() + int(_wave_spawner.level_data.has_boss)
	if wave_number >= total_waves:
		_clear_active_hazards()
		_clear_active_mines()
		_enemy_bullet_pool.reset_all()
		return
	var should_draft: bool = wave_number == 2
	if _level_number != 1:
		should_draft = (wave_number == 2 or wave_number == 4) and wave_number < total_waves
	if not should_draft or not is_instance_valid(_run_mod_manager):
		return
	var serial: int = _run_serial
	await get_tree().create_timer(DRAFT_OPEN_DELAY_SECONDS, false).timeout
	if _run_serial != serial or _run_finished or _level_clear_in_progress or not is_instance_valid(_run_mod_manager):
		return
	if _run_mod_manager.request_draft():
		get_tree().paused = true


func _on_run_mod_selected(_mod_data: RunModData) -> void:
	if not _run_finished and not _level_clear_in_progress:
		get_tree().paused = false
		_hud.drain_queued_tutorial_moments()


func _on_wingman_expired(wingman: OrbitalWingman) -> void:
	_active_wingmen.erase(wingman)
	_prune_and_sync_wingmen()


func _prune_and_sync_wingmen() -> void:
	var live: Array[OrbitalWingman] = []
	for wingman: OrbitalWingman in _active_wingmen:
		if is_instance_valid(wingman) and not wingman.is_queued_for_deletion():
			live.append(wingman)
	_active_wingmen = live
	for index: int in range(_active_wingmen.size()):
		_active_wingmen[index].slot_index = index


func _clear_active_spells() -> void:
	_active_wingmen.clear()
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


func reset_run_in_memory(grant_starting_spell: bool = false) -> void:
	_run_serial += 1
	get_tree().paused = false
	_upgrade_shop.hide()
	TimeManager.trigger_time_slow(1.0, 0.0)
	_run_finished = false
	_won = false
	_level_clear_in_progress = false
	_endless_checkpoint_open = false
	_active_wingmen.clear()
	_clear_active_spells()
	_clear_active_mines()
	_clear_active_hazards()
	var next_level_data: LevelData = GameState.get_level_data()
	_level_number = next_level_data.level_number
	if GameState.endless_mode_active:
		GameState.reset_endless_pot()
		_wave_spawner.start_endless()
		_meteor_spawner.reset_for_level(2)
	else:
		_wave_spawner.reset_for_level(next_level_data)
		_meteor_spawner.reset_for_level(_level_number)
	for node_name: String in ["BulletPool", "EnemyBulletPool", "CoinPool", "PowerupSpawner", "VfxManager"]:
		var node: Node = get_node_or_null(NodePath(node_name))
		if node != null and node.has_method("reset_all"):
			node.call("reset_all")
	var background: ScrollingBackground = get_node_or_null("ScrollingBackground") as ScrollingBackground
	if background != null:
		background.refresh_theme()
	_run_mod_manager.reset_for_run()
	_player.reset_for_run(grant_starting_spell)
	if GameState.endless_mode_active:
		_score_tracker.reset_for_endless()
	else:
		_score_tracker.reset_for_run(next_level_data)
	if _hud.has_method("reset_for_run"):
		_hud.call("reset_for_run")
	_camera.position = get_viewport_rect().size * 0.5
	EventBus.coins_changed.emit(GameState.coins)
	_play_stage_music()
