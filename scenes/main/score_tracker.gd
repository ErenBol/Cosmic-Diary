class_name ScoreTracker
extends Node

const COMBO_WINDOW_SECONDS: float = 3.5
const BOSS_BASE_SCORE: int = 1500
const CARRIER_BOSS_BASE_SCORE: int = 2500
const METEOR_BASE_SCORE: int = 75
const MINE_BASE_SCORE: int = 75
const SCORE_PER_BONUS_COIN: int = 500
const MAX_SCORE_BONUS_COINS: int = 25

var _score: int = 0
var _combo: int = 0
var _max_combo: int = 0
var _multiplier: int = 1
var _combo_timer: float = 0.0
var _coins_start: int = 0
var _damage_taken: int = 0
var _last_hit_frame: int = -1
var _finalized: bool = false


func _ready() -> void:
	_coins_start = GameState.coins
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.meteor_destroyed.connect(_on_meteor_destroyed)
	EventBus.mine_popped.connect(_on_mine_popped)
	EventBus.player_hit.connect(_on_player_hit)
	EventBus.score_changed.emit(0, 0, 1)


func _process(delta: float) -> void:
	if _combo <= 0:
		return
	_combo_timer -= delta
	if _combo_timer <= 0.0:
		_combo = 0
		_multiplier = 1
		EventBus.score_changed.emit(_score, _combo, _multiplier)


func _on_enemy_killed(enemy_data: EnemyData, world_position: Vector2) -> void:
	if enemy_data is BossData:
		var boss_data: BossData = enemy_data as BossData
		var boss_base: int = CARRIER_BOSS_BASE_SCORE if boss_data.boss_archetype == BossData.BossArchetype.CARRIER else BOSS_BASE_SCORE
		_award_score(boss_base, world_position)
	else:
		_award_score(maxi(enemy_data.coin_value, 1) * 100, world_position)


func _on_meteor_destroyed(world_position: Vector2, _tint: Color) -> void:
	if Engine.get_physics_frames() == _last_hit_frame or Engine.get_process_frames() == _last_hit_frame:
		return
	_award_score(METEOR_BASE_SCORE, world_position)


func _on_mine_popped(world_position: Vector2, _tint: Color) -> void:
	_award_score(MINE_BASE_SCORE, world_position)


func _on_player_hit(_damage: float) -> void:
	_last_hit_frame = Engine.get_physics_frames()
	_damage_taken += 1
	_combo = 0
	_multiplier = 1
	_combo_timer = 0.0
	EventBus.score_changed.emit(_score, _combo, _multiplier)


func _award_score(base_score: int, world_position: Vector2) -> void:
	if _finalized:
		return
	var previous_multiplier: int = _multiplier
	_combo += 1
	_max_combo = maxi(_max_combo, _combo)
	_combo_timer = COMBO_WINDOW_SECONDS
	_multiplier = 1 if _combo < 3 else (2 if _combo < 6 else (3 if _combo < 10 else (4 if _combo < 15 else 5)))
	var ship: ShipData = GameState.get_equipped_ship()
	var score_mult: float = ship.score_mult if ship != null else 1.0
	_score += int(roundf(float(base_score * _multiplier) * score_mult))
	EventBus.score_changed.emit(_score, _combo, _multiplier)
	if _multiplier > previous_multiplier:
		EventBus.callout_requested.emit(world_position + Vector2(0.0, -28.0), "COMBO x%d!" % _multiplier, Color("#FFD166"))


func finalize_run(level_index: int, level_number: int, won: bool, current_hp: int, max_hp: int) -> Dictionary:
	if _finalized:
		return {}
	_finalized = true
	var stars: int = 0
	if won:
		stars = 1
		if max_hp > 0 and float(current_hp) / float(max_hp) >= 0.70:
			stars += 1
		if _damage_taken == 0 or _max_combo >= 8:
			stars += 1
	var score_bonus_coins: int = mini(floori(float(_score) / float(SCORE_PER_BONUS_COIN)), MAX_SCORE_BONUS_COINS) if won else 0
	if score_bonus_coins > 0:
		GameState.add_coins(score_bonus_coins)
	var record: Dictionary = GameState.record_level_result(level_index, _score, stars, won)
	var summary: Dictionary = {
		"won": won,
		"level_number": level_number,
		"score": _score,
		"best_score": int(record.get("best_score", _score)),
		"is_new_best": bool(record.get("is_new_best", false)),
		"max_combo": _max_combo,
		"coins_earned": maxi(GameState.coins - _coins_start, 0),
		"score_bonus_coins": score_bonus_coins,
		"stars": stars,
		"damage_taken": _damage_taken,
	}
	EventBus.run_summary_ready.emit(summary)
	return summary
