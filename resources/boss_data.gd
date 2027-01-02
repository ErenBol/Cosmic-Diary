class_name BossData
extends EnemyData

enum BossArchetype { CRUISER, CARRIER, DREADNOUGHT, SOVEREIGN, FORGE_OVERLORD, ASTRAL_EMPRESS, TEMPEST_MATRIARCH, OBSIDIAN_TITAN }

@export var display_name: String
@export var boss_archetype: BossArchetype = BossArchetype.CRUISER
@export var patrol_speed: float
@export var phase_two_speed_multiplier: float = 1.25
@export var phase_one_accent: Color
@export var phase_two_accent: Color
@export var volley_step_degrees: float
@export var beam_width: float
@export var spawns_minions: bool = false
@export var fires_mine_salvo: bool = false
@export var minion_data: EnemyData
@export var minion_spawn_interval: float = 5.5
@export var max_active_minions: int = 4
@export var cannon_muzzle_offset: Vector2 = Vector2(-134.0, 0.0)
