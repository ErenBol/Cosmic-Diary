class_name WeaponData
extends Resource

@export var id: String
@export var display_name: String
@export var accent_color: Color = Color.WHITE
@export var projectile_color: Color = Color.WHITE
@export var projectile_texture: Texture2D
@export var projectile_size: Vector2 = Vector2(18.0, 6.0)
@export_range(0, 20, 1, "or_greater") var pierce_count: int = 0
@export_range(0.0, 20.0, 0.1, "or_greater", "suffix:rad/s") var homing_turn_rate: float = 0.0
@export_range(0.0, 100.0, 1.0, "or_greater", "suffix:px") var muzzle_vertical_offset: float = 0.0
@export_range(0.0, 100.0, 0.1, "or_greater") var damage: float
@export_range(0.1, 60.0, 0.1, "suffix:shots/s") var fire_rate: float
@export_range(1.0, 3000.0, 1.0, "or_greater", "suffix:px/s") var projectile_speed: float
@export_range(1, 60) var projectile_count: int = 1
@export_range(0.0, 180.0, 0.5, "degrees") var spread_angle: float = 0.0
