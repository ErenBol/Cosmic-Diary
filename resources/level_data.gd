class_name LevelData
extends Resource

@export var level_number: int = 1
@export var display_name: String = ""
@export var waves: Array[WaveData] = []
@export var has_boss: bool = false
@export var boss_data: BossData
