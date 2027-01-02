class_name EnemyData
extends Resource

enum MovePattern { STRAIGHT, SINE_WAVE, FORMATION_SHOOTER }
enum BehaviorType { STANDARD, BULL_CHARGER, MILK_BOMBER, SNIPER_COW, SPLITTER_COW, SHIELD_PALADIN, CRYO_COW, CARAMEL_MORTAR, FORGE_STRIKER, ASTRAL_PHASER, TESLA_COIL, LANCER_DASH, VOID_PRISM }

@export var id: String
@export var max_hp: float
@export var speed: float
@export var move_pattern: MovePattern = MovePattern.STRAIGHT
@export var behavior_type: BehaviorType = BehaviorType.STANDARD
@export var sine_amplitude: float
@export var sine_frequency: float
@export var can_shoot: bool
@export var fire_interval: float
@export var projectile_speed: float
@export var hold_x_min: float
@export var hold_x_max: float
@export var coin_value: int
@export var contact_damage: int
@export var color: Color = Color.WHITE
@export var size: float
@export var sprite_texture: Texture2D
@export var target_width: float = 76.0
@export var chase_y_speed: float = 0.0
@export var chase_stop_margin_x: float = 110.0
@export var telegraph_duration: float = 0.85
@export var charge_speed: float = 620.0
@export var mine_drop_interval: float = 2.0
@export var track_duration: float = 0.6
@export var projectile_texture: Texture2D
