class_name ShipData
extends Resource

@export var ship_id: String = ""
@export var display_name: String = ""
@export var perk_summary: String = ""
@export var sprite_texture: Texture2D
@export var unlock_cost: int = 0
@export var unlock_stars: int = 0
@export var required_level_clear: int = 0
@export var max_hp_mod: int = 0
@export var damage_mult: float = 1.0
@export var fire_rate_mult: float = 1.0
@export var magnet_bonus: float = 0.0
@export var drag_agility_mult: float = 1.0
@export var score_mult: float = 1.0
@export var energy_gain_mult: float = 1.0
@export var crit_chance_bonus: float = 0.0
@export var spell_cooldown_mult: float = 1.0
@export var starts_with_shield: bool = false
@export var starting_free_spell_id: String = ""
@export var accent_color: Color = Color("#2EC4B6")
