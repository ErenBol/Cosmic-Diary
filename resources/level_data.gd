class_name LevelData
extends Resource

@export var level_number: int = 1
@export var display_name: String = ""
@export var sector_theme: int = 1
@export var sector_title: String = "DAIRY SPACE"
@export var sector_accent: Color = Color(0.18, 0.77, 0.71, 1.0)
@export var planet_texture: Texture2D
@export var waves: Array[WaveData] = []
@export var has_boss: bool = false
@export var boss_data: BossData
@export var triggers_campaign_celebration: bool = false
