class_name AchievementData
extends Resource

enum MetricType { LEVEL_CLEAR, MAX_COMBO, ZERO_DAMAGE_CLEAR, METEORS_DESTROYED, MINES_DESTROYED, SPELLS_CAST, BOSS_ONE_DEFEATED, BOSS_TWO_DEFEATED, TOTAL_STARS, BOSS_THREE_DEFEATED, BOSS_FOUR_DEFEATED, HARD_MODE_CLEAR, BOSS_FIVE_DEFEATED, BOSS_SIX_DEFEATED, BOSS_SEVEN_DEFEATED, BOSS_EIGHT_DEFEATED }

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var metric: MetricType = MetricType.LEVEL_CLEAR
@export var target_value: int = 1
@export var reward_coins: int = 30
@export var reward_spell_id: String = ""
@export var reward_spell_count: int = 0
