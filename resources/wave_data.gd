class_name WaveData
extends Resource

@export var enemy_data: EnemyData
@export var alternate_enemy_data: EnemyData
@export_range(1, 100, 1, "or_greater") var count: int = 1
@export_range(0.1, 10.0, 0.05, "or_greater", "suffix:s") var spawn_interval: float = 0.75
@export_range(0.0, 10.0, 0.05, "or_greater", "suffix:s") var delay_after_wave: float = 1.0
