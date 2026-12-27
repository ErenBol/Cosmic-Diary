class_name WaveData
extends Resource

@export var enemy_data: EnemyData
@export var alternate_enemy_data: EnemyData
@export var roster: Array[EnemyData] = []
@export_range(1, 100, 1, "or_greater") var count: int = 1
@export_range(0.1, 10.0, 0.05, "or_greater", "suffix:s") var spawn_interval: float = 0.75
@export_range(0.0, 10.0, 0.05, "or_greater", "suffix:s") var delay_after_wave: float = 1.0


func get_spawn_count() -> int:
	return count if roster.is_empty() else roster.size()


func get_enemy_data(spawn_index: int) -> EnemyData:
	if not roster.is_empty():
		return roster[spawn_index]
	if spawn_index % 2 == 1 and alternate_enemy_data != null:
		return alternate_enemy_data
	return enemy_data
