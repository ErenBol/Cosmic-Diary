class_name WeaponData
extends Resource

@export_range(0.0, 100.0, 0.1, "or_greater") var damage: float
@export_range(0.1, 60.0, 0.1, "suffix:shots/s") var fire_rate: float
@export_range(1.0, 3000.0, 1.0, "or_greater", "suffix:px/s") var projectile_speed: float
@export_range(1, 60) var projectile_count: int = 1
@export_range(0.0, 180.0, 0.5, "degrees") var spread_angle: float = 0.0
