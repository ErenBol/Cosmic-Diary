extends Node2D

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/base_enemy.tscn")

@export var level_data: LevelData
@export var player: Node2D
@export var enemy_bullet_pool: EnemyBulletPool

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
	var spawn_count: int = wave.get_spawn_count()
	if _spawned_count == 0:
		EventBus.wave_started.emit(_wave_index + 1, level_data.waves.size())
	if _spawned_count < spawn_count:
		_spawn_enemy(wave.get_enemy_data(_spawned_count))
		_spawned_count += 1
		if _spawned_count < spawn_count:
			_seconds_remaining = wave.spawn_interval
	elif get_child_count() == 0:
		_wave_cleared = true
		_seconds_remaining = wave.delay_after_wave
		EventBus.wave_cleared.emit(_wave_index + 1)


func _spawn_enemy(data: EnemyData) -> void:
	var enemy: BaseEnemy = ENEMY_SCENE.instantiate() as BaseEnemy
	enemy.enemy_data = data
	enemy.player = player
	enemy.enemy_bullet_pool = enemy_bullet_pool
	enemy.position = to_local(BaseEnemy.get_spawn_position(get_viewport_rect(), data))
	add_child(enemy)
