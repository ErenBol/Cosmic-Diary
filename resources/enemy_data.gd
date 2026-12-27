class_name EnemyData
extends Resource

enum MovePattern { STRAIGHT, SINE_WAVE }

@export var id: String
@export var max_hp: float
@export var speed: float
@export var move_pattern: MovePattern = MovePattern.STRAIGHT
@export var sine_amplitude: float
@export var sine_frequency: float
@export var coin_value: int
@export var contact_damage: int
@export var color: Color = Color.WHITE
@export var size: float
