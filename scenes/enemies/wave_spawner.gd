class_name WaveSpawner
extends Node2D

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/base_enemy.tscn")
const BOSS_SCENE: PackedScene = preload("res://scenes/enemies/boss_enemy.tscn")
const BOSS_LOOT_DELAY: float = 1.5
const FINAL_WAVE_CLEAR_DELAY: float = 1.1
const WEDGE_X_SETBACK: float = 48.0
const PINCER_X_SETBACK: float = 28.0
const MIN_SAFE_LANE: float = 45.0
const TURRET_X_SETBACK: float = 84.0
const ESCORT_X_SETBACK: float = 36.0
const ESCORT_WING_OFFSET: float = 0.34
const REFERENCE_WIDTH: float = 1280.0
const STANDARD_SCALE_MULT: float = 1.48

@export var level_data: LevelData
@export var player: Node2D
@export var enemy_bullet_pool: EnemyBulletPool
@export var mines_container: Node2D

var _wave_index: int
var _spawned_count: int
var _seconds_remaining: float
var _wave_cleared: bool
var _spawn_positions: Array[Vector2] = []


func _ready() -> void:
	if level_data == null or level_data.waves.is_empty():
		push_error("WaveSpawner needs a level with at least one wave.")
		set_physics_process(false)


func reset_for_level(next_level_data: LevelData) -> void:
	for child: Node in get_children():
		child.queue_free()
	level_data = next_level_data
	_spawn_positions.clear()
	_wave_index = 0
	_spawned_count = 0
	_seconds_remaining = 0.0
	_wave_cleared = false
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	_seconds_remaining = maxf(_seconds_remaining - world_delta, 0.0)
	if _seconds_remaining > 0.0:
		return

	var wave_count: int = level_data.waves.size() + int(level_data.has_boss)
	if _wave_cleared:
		_wave_index += 1
		if _wave_index == wave_count:
			set_physics_process(false)
			EventBus.level_completed.emit(level_data.level_number)
			return
		_spawned_count = 0
		_wave_cleared = false

	if _spawned_count == 0:
		EventBus.wave_started.emit(_wave_index + 1, wave_count)

	if _wave_index == level_data.waves.size():
		_process_boss_wave()
		return

	var wave: WaveData = level_data.waves[_wave_index]
	var spawn_count: int = wave.get_spawn_count()
	if _spawned_count == 0:
		EventBus.wave_enemy_count.emit(spawn_count, wave.guaranteed_drop)
		_prepare_formation(wave)
	if _spawned_count < spawn_count:
		var batch_end: int = _get_batch_end(wave, spawn_count)
		for index: int in range(_spawned_count, batch_end):
			_spawn_enemy(wave, index)
		_spawned_count = batch_end
		if _spawned_count < spawn_count:
			_seconds_remaining = wave.spawn_interval
	elif get_child_count() == 0:
		_clear_wave(wave.delay_after_wave)


func _process_boss_wave() -> void:
	if _spawned_count == 0:
		var boss: BossEnemy = BOSS_SCENE.instantiate()
		boss.enemy_data = level_data.boss_data
		boss.player = player
		boss.enemy_bullet_pool = enemy_bullet_pool
		boss.mines_container = mines_container
		var viewport: Rect2 = get_viewport_rect()
		boss.position = to_local(Vector2(viewport.end.x + BaseEnemy.ENTRY_OFFSET, viewport.get_center().y))
		add_child(boss)
		_spawned_count = 1
	elif get_child_count() == 0:
		_clear_wave(BOSS_LOOT_DELAY)


func _clear_wave(loot_delay: float) -> void:
	_wave_cleared = true
	var wave_count: int = level_data.waves.size() + int(level_data.has_boss)
	if _wave_index + 1 >= wave_count and not level_data.has_boss:
		_seconds_remaining = minf(loot_delay, FINAL_WAVE_CLEAR_DELAY)
	else:
		_seconds_remaining = loot_delay
	EventBus.wave_cleared.emit(_wave_index + 1)


func debug_skip_wave() -> void:
	if level_data == null or not is_physics_processing() or _wave_cleared:
		return
	var wave_count: int = level_data.waves.size() + int(level_data.has_boss)
	if _wave_index >= wave_count:
		return
	for child: Node in get_children():
		if child is BaseEnemy:
			child.set_physics_process(false)
			child.queue_free()
	if _wave_index < level_data.waves.size():
		_spawned_count = level_data.waves[_wave_index].get_spawn_count()
		_clear_wave(0.25)
	else:
		_spawned_count = 1
		_clear_wave(0.35)


func _prepare_formation(wave: WaveData) -> void:
	var viewport: Rect2 = get_viewport_rect()
	var play_top: float = viewport.position.y + BaseEnemy.HUD_MARGIN
	var play_bottom: float = viewport.end.y - BaseEnemy.BOTTOM_MARGIN
	var bounds: Vector2 = Vector2(play_top, play_bottom)
	var spawn_count: int = wave.get_spawn_count()
	var turret_count: int = 0
	for index: int in range(spawn_count):
		var data: EnemyData = wave.get_enemy_data(index)
		var elite_scale: float = BaseEnemy.ELITE_SCALE_MULT if wave.is_elite_index(index) else 1.0
		var data_bounds: Vector2 = BaseEnemy.get_spawn_y_bounds(viewport, data, elite_scale)
		bounds.x = maxf(bounds.x, data_bounds.x)
		bounds.y = minf(bounds.y, data_bounds.y)
		turret_count += int(data.move_pattern == EnemyData.MovePattern.FORMATION_SHOOTER)

	var widest_enemy: float = 0.0
	for index: int in range(spawn_count):
		var elite_scale: float = BaseEnemy.ELITE_SCALE_MULT if wave.is_elite_index(index) else 1.0
		widest_enemy = maxf(widest_enemy, wave.get_enemy_data(index).target_width * STANDARD_SCALE_MULT * elite_scale)
	var spacing: float = maxf(wave.vertical_spacing, widest_enemy * 1.1)
	var escort_wing_offset: float = maxf(ESCORT_WING_OFFSET, widest_enemy / spacing)
	var usable_radius: float = (bounds.y - bounds.x) * 0.5
	# The pincer gap includes each flight path's full movement envelope.
	var pincer_inner: float = minf(maxf(spacing, bounds.x - play_top + MIN_SAFE_LANE * 0.5), usable_radius)
	var pincer_outer: float = minf(pincer_inner + spacing, usable_radius)
	var turret_slot: int = -1
	var escort_slot: int = 0
	var min_offset: float = INF
	var max_offset: float = -INF
	_spawn_positions.clear()
	for index: int in range(spawn_count):
		var offset: Vector2 = Vector2.ZERO
		match wave.formation:
			WaveData.FormationType.V_WEDGE:
				var rank: int = ceili(float(index) * 0.5)
				offset.x = float(rank) * WEDGE_X_SETBACK
				# An unpaired tail stays on the center line.
				if index > 0 and not (index == spawn_count - 1 and spawn_count % 2 == 0):
					var wing: float = -1.0 if index % 2 == 1 else 1.0
					offset.y = float(rank) * spacing * wing
			WaveData.FormationType.DIAGONAL_CASCADE:
				offset.y = _get_centered_offset(index, spawn_count) * spacing
			WaveData.FormationType.SINE_TRAIN:
				pass
			WaveData.FormationType.PINCER_SPLIT:
				var pair: int = floori(float(index) * 0.5)
				var side: float = -1.0 if pair % 2 == 0 else 1.0
				offset.y = side * (pincer_inner if index % 2 == 0 else pincer_outer)
				offset.x = float(index % 2) * PINCER_X_SETBACK
			WaveData.FormationType.ESCORT_COLUMN:
				var data: EnemyData = wave.get_enemy_data(index)
				if turret_count == 0:
					offset.y = _get_centered_offset(index, spawn_count) * spacing
				elif data.move_pattern == EnemyData.MovePattern.FORMATION_SHOOTER:
					turret_slot += 1
					escort_slot = 0
					offset.x = TURRET_X_SETBACK
					offset.y = _get_centered_offset(turret_slot, turret_count) * spacing
				else:
					var wing: float = -1.0 if escort_slot % 2 == 0 else 1.0
					var column: float = _get_centered_offset(maxi(turret_slot, 0), turret_count)
					offset.x = float(escort_slot) * ESCORT_X_SETBACK
					offset.y = (column + wing * escort_wing_offset) * spacing
					escort_slot += 1
		if wave.mirror_vertical:
			offset.y = -offset.y
		min_offset = minf(min_offset, offset.y)
		max_offset = maxf(max_offset, offset.y)
		_spawn_positions.append(offset)

	# Fit the entire pattern before placing any member, preserving its proportions.
	var span: float = max_offset - min_offset
	var scale_y: float = minf(1.0, (bounds.y - bounds.x) / span) if span > 0.0 else 1.0
	var center_y: float = clampf(
		viewport.position.y + viewport.size.y * wave.center_y_ratio,
		bounds.x - min_offset * scale_y,
		bounds.y - max_offset * scale_y,
	)
	var entry_x: float = viewport.end.x + BaseEnemy.ENTRY_OFFSET
	for index: int in range(spawn_count):
		var offset: Vector2 = _spawn_positions[index]
		_spawn_positions[index] = Vector2(entry_x + offset.x, center_y + offset.y * scale_y)


func _get_centered_offset(index: int, count: int) -> float:
	return float(index) - float(count - 1) * 0.5


func _get_batch_end(wave: WaveData, spawn_count: int) -> int:
	var batch_end: int = _spawned_count + 1
	match wave.formation:
		WaveData.FormationType.V_WEDGE:
			if _spawned_count > 0:
				batch_end += 1
		WaveData.FormationType.PINCER_SPLIT:
			batch_end += 1
		WaveData.FormationType.ESCORT_COLUMN:
			# In the roster, each turret leads the flyers listed immediately after it.
			if wave.get_enemy_data(_spawned_count).move_pattern == EnemyData.MovePattern.FORMATION_SHOOTER:
				while batch_end < spawn_count:
					if wave.get_enemy_data(batch_end).move_pattern == EnemyData.MovePattern.FORMATION_SHOOTER:
						break
					batch_end += 1
	return mini(batch_end, spawn_count)


func _spawn_enemy(wave: WaveData, index: int) -> void:
	var data: EnemyData = wave.get_enemy_data(index)
	var enemy: BaseEnemy = ENEMY_SCENE.instantiate() as BaseEnemy
	enemy.enemy_data = data
	enemy.player = player
	enemy.enemy_bullet_pool = enemy_bullet_pool
	enemy.mines_container = mines_container
	enemy.is_elite = wave.is_elite_index(index)
	enemy.wave_number = _wave_index + 1
	enemy.position = to_local(_spawn_positions[index])
	if (
		data.move_pattern == EnemyData.MovePattern.FORMATION_SHOOTER
		or data.behavior_type == EnemyData.BehaviorType.BULL_CHARGER
		or data.behavior_type == EnemyData.BehaviorType.SNIPER_COW
		or data.behavior_type == EnemyData.BehaviorType.SHIELD_PALADIN
		or data.behavior_type == EnemyData.BehaviorType.CRYO_COW
	):
		var hold_ratio: float = float(index + 1) / float(_spawn_positions.size() + 1)
		if wave.formation == WaveData.FormationType.ESCORT_COLUMN:
			hold_ratio = 0.5
		var viewport_width: float = get_viewport_rect().size.x
		var width_scale: float = viewport_width / REFERENCE_WIDTH
		var effective_width: float = data.target_width * STANDARD_SCALE_MULT * (BaseEnemy.ELITE_SCALE_MULT if enemy.is_elite else 1.0)
		var min_x: float = get_viewport_rect().position.x + viewport_width * 0.55
		var max_x: float = maxf(min_x, get_viewport_rect().end.x - effective_width * 0.65)
		var scaled_hold_x: float = lerpf(data.hold_x_min, data.hold_x_max, hold_ratio) * width_scale
		enemy.formation_hold_x = clampf(scaled_hold_x, min_x, max_x)
	add_child(enemy)
