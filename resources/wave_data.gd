class_name WaveData
extends Resource

enum FormationType { V_WEDGE, DIAGONAL_CASCADE, SINE_TRAIN, PINCER_SPLIT, ESCORT_COLUMN }

@export var enemy_data: EnemyData
@export var alternate_enemy_data: EnemyData
@export var roster: Array[EnemyData] = []
@export_range(1, 100, 1, "or_greater") var count: int = 1
@export_range(0.1, 10.0, 0.05, "or_greater", "suffix:s") var spawn_interval: float = 0.75
@export_range(0.0, 10.0, 0.05, "or_greater", "suffix:s") var delay_after_wave: float = 1.0
@export var formation: FormationType = FormationType.DIAGONAL_CASCADE
@export_range(0.15, 0.85, 0.01) var center_y_ratio: float = 0.5
@export_range(1.0, 240.0, 1.0, "or_greater", "suffix:px") var vertical_spacing: float = 72.0
@export var mirror_vertical: bool = false
@export var elite_indices: PackedInt32Array = PackedInt32Array()
@export var guaranteed_drop: bool = false


func get_spawn_count() -> int:
	return count if roster.is_empty() else roster.size()


func get_enemy_data(spawn_index: int) -> EnemyData:
	if not roster.is_empty():
		return roster[spawn_index]
	if spawn_index % 2 == 1 and alternate_enemy_data != null:
		return alternate_enemy_data
	return enemy_data


func is_elite_index(spawn_index: int) -> bool:
	return elite_indices.has(spawn_index)
