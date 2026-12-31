class_name SpellData
extends Resource

@export var spell_id: String
@export var display_name: String
@export var description: String
@export var icon_texture: Texture2D
@export var shop_cost: int = 35
@export var max_charges: int = 3
@export var cooldown: float = 1.5
@export var required_level_clear: int = 0
@export var accent_color: Color = Color.WHITE
