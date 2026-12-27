extends Node2D

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/base_enemy.tscn")
const SPAWN_OFFSET: float = 60.0
const TOP_MARGIN: float = 80.0
const BOTTOM_SAFE_LANE: float = 120.0

@export var level_data: LevelData

var _wave_index: int
var _spawned_count: int
var _seconds_remaining: float
var _wave_cleared: bool


func _ready() -> void:
	if level_data == null or level_data.waves.is_empty():
		push_error("WaveSpawner needs a level with at least one wave.")
		set_physics_process(false)


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	_seconds_remaining = maxf(_seconds_remaining - world_delta, 0.0)
	if _seconds_remaining > 0.0:
		return

	if _wave_cleared:
		_wave_index += 1
		if _wave_index == level_data.waves.size():
			set_physics_process(false)
			EventBus.level_completed.emit(level_data.level_number)
			return
		_spawned_count = 0
		_wave_cleared = false

	var wave: WaveData = level_data.waves[_wave_index]
	if _spawned_count == 0:
		EventBus.wave_started.emit(_wave_index + 1, level_data.waves.size())
	if _spawned_count < wave.count:
		_spawn_enemy(wave)
		_spawned_count += 1
		if _spawned_count < wave.count:
			_seconds_remaining = wave.spawn_interval
	elif get_child_count() == 0:
		_wave_cleared = true
		_seconds_remaining = wave.delay_after_wave
		EventBus.wave_cleared.emit(_wave_index + 1)


func _spawn_enemy(wave: WaveData) -> void:
	var data: EnemyData = wave.enemy_data
	if _spawned_count % 2 == 1 and wave.alternate_enemy_data != null:
		data = wave.alternate_enemy_data

	var extent: float = data.size
	if data.move_pattern == EnemyData.MovePattern.SINE_WAVE:
		extent += data.sine_amplitude
	var viewport_rect: Rect2 = get_viewport_rect()
	var min_y: float = viewport_rect.position.y + TOP_MARGIN + extent
	var max_y: float = viewport_rect.end.y - BOTTOM_SAFE_LANE - extent
	var spawn_position: Vector2 = Vector2(viewport_rect.end.x + SPAWN_OFFSET, randf_range(min_y, max_y))

	var enemy: BaseEnemy = ENEMY_SCENE.instantiate() as BaseEnemy
	enemy.enemy_data = data
	enemy.position = to_local(spawn_position)
	add_child(enemy)
