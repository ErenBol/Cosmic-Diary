class_name ScoreTracker
extends Node

const COMBO_WINDOW_SECONDS: float = 3.5
const BOSS_BASE_SCORE: int = 1500
const CARRIER_BOSS_BASE_SCORE: int = 2500
const DREADNOUGHT_BOSS_BASE_SCORE: int = 3500
const SOVEREIGN_BOSS_BASE_SCORE: int = 4500
const OVERLORD_BOSS_BASE_SCORE: int = 5500
const EMPRESS_BOSS_BASE_SCORE: int = 6500
const METEOR_BASE_SCORE: int = 75
const MINE_BASE_SCORE: int = 75
const GRAZE_BASE_SCORE: int = 60
const ELITE_BASE_SCORE: int = 450
const SCORE_PER_BONUS_COIN: int = 500
const MAX_SCORE_BONUS_COINS: int = 25
const HARD_MAX_SCORE_BONUS_COINS: int = 38
const BOSS_PROGRESS_WEIGHT: float = 1.5

var _score: int = 0
var _combo: int = 0
var _max_combo: int = 0
var _multiplier: int = 1
var _combo_timer: float = 0.0
var _coins_start: int = 0
var _damage_taken: int = 0
var _last_hit_frame: int = -1
var _last_elite_kill_frame: int = -1
var _finalized: bool = false
var _total_wave_weight: float = 0.0
var _completed_waves: int = 0
var _current_wave_enemies: int = 0
var _current_wave_kills: int = 0
var _boss_spawned: bool = false
var _boss_hp_ratio: float = 1.0
var _boss_remaining_hp: float = 0.0
var _wave_count: int = 0
var _current_wave_number: int = 1
var _graze_count: int = 0


func _ready() -> void:
	_coins_start = GameState.coins
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.meteor_destroyed.connect(_on_meteor_destroyed)
	EventBus.mine_popped.connect(_on_mine_popped)
	EventBus.player_hit.connect(_on_player_hit)
	EventBus.wave_started.connect(_on_wave_started)
	EventBus.wave_enemy_count.connect(_on_wave_enemy_count)
	EventBus.wave_cleared.connect(_on_wave_cleared)
	EventBus.boss_spawned.connect(_on_boss_spawned)
	EventBus.boss_hp_changed.connect(_on_boss_hp_changed)
	EventBus.player_grazed.connect(_on_player_grazed)
	EventBus.elite_killed.connect(_on_elite_killed)
	EventBus.score_changed.emit(0, 0, 1)


func reset_for_run(level_data: LevelData) -> void:
	_score = 0
	_combo = 0
	_max_combo = 0
	_multiplier = 1
	_combo_timer = 0.0
	_coins_start = GameState.coins
	_damage_taken = 0
	_last_hit_frame = -1
	_last_elite_kill_frame = -1
	_finalized = false
	_completed_waves = 0
	_current_wave_enemies = 0
	_current_wave_kills = 0
	_boss_spawned = false
	_boss_hp_ratio = 1.0
	_boss_remaining_hp = 0.0
	_graze_count = 0
	_wave_count = level_data.waves.size() + int(level_data.has_boss)
	_total_wave_weight = float(level_data.waves.size()) + (BOSS_PROGRESS_WEIGHT if level_data.has_boss else 0.0)
	_current_wave_number = 1
	EventBus.score_changed.emit(0, 0, 1)


func reset_for_endless() -> void:
	_score = 0
	_combo = 0
	_max_combo = 0
	_multiplier = 1
	_combo_timer = 0.0
	_coins_start = GameState.coins
	_damage_taken = 0
	_last_hit_frame = -1
	_last_elite_kill_frame = -1
	_finalized = false
	_completed_waves = 0
	_current_wave_enemies = 0
	_current_wave_kills = 0
	_boss_spawned = false
	_boss_hp_ratio = 1.0
	_boss_remaining_hp = 0.0
	_graze_count = 0
	_wave_count = 0
	_total_wave_weight = 0.0
	_current_wave_number = 1
	EventBus.score_changed.emit(0, 0, 1)


func finalize_endless_run(wave_reached: int, sector_reached: int, extracted: bool) -> Dictionary:
	if _finalized:
		return {}
	_finalized = true
	var record: Dictionary = GameState.finish_endless_run(wave_reached, sector_reached, _score, extracted)
	var summary: Dictionary = {
		"endless": true,
		"won": extracted,
		"level_number": 0,
		"wave_reached": wave_reached,
		"sector_reached": sector_reached,
		"score": _score,
		"best_score": int(record.get("best_score", _score)),
		"best_wave": int(record.get("best_wave", wave_reached)),
		"is_new_best": bool(record.get("is_new_best_score", false)),
		"is_new_best_wave": bool(record.get("is_new_best_wave", false)),
		"max_combo": _max_combo,
		"coins_earned": int(record.get("banked_coins", 0)),
		"unbanked_base": int(record.get("unbanked_base", 0)),
		"endless_multiplier": float(record.get("multiplier", 1.0)),
		"stars": 0,
		"damage_taken": _damage_taken,
		"run_progress": 1.0 if extracted else 0.0,
		"progress_detail": "WAVE %d  •  SECTOR %d" % [wave_reached, sector_reached],
		"graze_count": _graze_count,
	}
	EventBus.run_summary_ready.emit(summary)
	return summary


func _process(delta: float) -> void:
	if _combo <= 0:
		return
	_combo_timer -= delta
	if _combo_timer <= 0.0:
		_combo = 0
		_multiplier = 1
		EventBus.score_changed.emit(_score, _combo, _multiplier)


func _on_wave_started(wave_number: int, _wave_count: int) -> void:
	_current_wave_number = wave_number
	_current_wave_enemies = 0
	_current_wave_kills = 0
	_boss_spawned = false
	_boss_hp_ratio = 1.0
	_boss_remaining_hp = 0.0


func _on_wave_enemy_count(enemy_count: int, _guaranteed_drop: bool) -> void:
	_current_wave_enemies = enemy_count
	_current_wave_kills = 0


func _on_wave_cleared(_wave_number: int) -> void:
	_completed_waves = mini(_completed_waves + 1, _wave_count)


func _on_boss_spawned(_boss_name: String, max_hp: float) -> void:
	_boss_spawned = true
	_boss_remaining_hp = maxf(max_hp, 0.0)
	_boss_hp_ratio = 1.0


func _on_boss_hp_changed(current_hp: float, max_hp: float) -> void:
	_boss_remaining_hp = maxf(current_hp, 0.0)
	_boss_hp_ratio = clampf(current_hp / max_hp, 0.0, 1.0) if max_hp > 0.0 else 0.0


func get_run_progress() -> float:
	if _total_wave_weight <= 0.0:
		return 0.0
	var progress_weight: float = float(_completed_waves)
	if _current_wave_number > _completed_waves and _current_wave_number <= _wave_count:
		if _boss_spawned:
			progress_weight += BOSS_PROGRESS_WEIGHT * (1.0 - _boss_hp_ratio)
		elif _current_wave_enemies > 0:
			progress_weight += clampf(float(_current_wave_kills) / float(_current_wave_enemies), 0.0, 1.0)
	return clampf(progress_weight / _total_wave_weight, 0.0, 0.99)


func get_progress_detail(won: bool) -> String:
	if won:
		return "100%  •  SECTOR CLEARED"
	var progress: float = get_run_progress()
	if _boss_spawned:
		return "%d%%  •  Boss had %d HP left!" % [int(roundf(progress * 100.0)), ceili(_boss_remaining_hp)]
	return "%d%%  •  Wave %d / %d" % [int(roundf(progress * 100.0)), clampi(_current_wave_number, 1, maxi(_wave_count, 1)), maxi(_wave_count, 1)]


func get_combo_ratio() -> float:
	return clampf(_combo_timer / COMBO_WINDOW_SECONDS, 0.0, 1.0) if _combo > 0 else 0.0


func get_multiplier() -> int:
	return _multiplier


func _on_enemy_killed(enemy_data: EnemyData, world_position: Vector2) -> void:
	if enemy_data is BossData:
		var boss_data: BossData = enemy_data as BossData
		var boss_base: int = BOSS_BASE_SCORE
		match boss_data.boss_archetype:
			BossData.BossArchetype.CARRIER:
				boss_base = CARRIER_BOSS_BASE_SCORE
			BossData.BossArchetype.DREADNOUGHT:
				boss_base = DREADNOUGHT_BOSS_BASE_SCORE
			BossData.BossArchetype.SOVEREIGN:
				boss_base = SOVEREIGN_BOSS_BASE_SCORE
			BossData.BossArchetype.FORGE_OVERLORD:
				boss_base = OVERLORD_BOSS_BASE_SCORE
			BossData.BossArchetype.ASTRAL_EMPRESS:
				boss_base = EMPRESS_BOSS_BASE_SCORE
		_award_score(boss_base, world_position)
	else:
		if _current_wave_enemies > 0 and not _boss_spawned and _current_wave_kills < _current_wave_enemies:
			_current_wave_kills += 1
		if Engine.get_physics_frames() == _last_elite_kill_frame:
			return
		_award_score(maxi(enemy_data.coin_value, 1) * 100, world_position)


func _on_meteor_destroyed(world_position: Vector2, _tint: Color) -> void:
	if Engine.get_physics_frames() == _last_hit_frame or Engine.get_process_frames() == _last_hit_frame:
		return
	_award_score(METEOR_BASE_SCORE, world_position)


func _on_mine_popped(world_position: Vector2, _tint: Color) -> void:
	_award_score(MINE_BASE_SCORE, world_position)


func _on_elite_killed(world_position: Vector2) -> void:
	_last_elite_kill_frame = Engine.get_physics_frames()
	_award_score(ELITE_BASE_SCORE, world_position)


func _on_player_hit(_damage: float) -> void:
	_last_hit_frame = Engine.get_physics_frames()
	_damage_taken += 1
	_combo = 0
	_multiplier = 1
	_combo_timer = 0.0
	EventBus.score_changed.emit(_score, _combo, _multiplier)


func _on_player_grazed(world_position: Vector2, graze_count: int) -> void:
	_graze_count = graze_count
	_award_score(GRAZE_BASE_SCORE, world_position)
	if graze_count % 3 == 0:
		GameState.add_coins(1)
		EventBus.callout_requested.emit(world_position + Vector2(0.0, -52.0), "+1 COIN", Color("#FFD166"))


func add_bonus_score(points: int) -> void:
	if points > 0 and not _finalized:
		_score += points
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
	var difficulty_score_mult: float = GameState.get_score_mult()
	_score += int(roundf(float(base_score * _multiplier) * score_mult * difficulty_score_mult))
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
	var score_coin_cap: int = HARD_MAX_SCORE_BONUS_COINS if GameState.is_hard_mode() else MAX_SCORE_BONUS_COINS
	var score_bonus_coins: int = mini(floori(float(_score) / float(SCORE_PER_BONUS_COIN)), score_coin_cap) if won else 0
	if score_bonus_coins > 0:
		GameState.add_coins(score_bonus_coins)
	var run_progress: float = 1.0 if won else get_run_progress()
	var progress_detail: String = get_progress_detail(won)
	var record: Dictionary = GameState.record_level_result(level_index, _score, stars, won, run_progress)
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
		"run_progress": run_progress,
		"previous_best_progress": float(record.get("previous_best_progress", 0.0)),
		"best_progress": float(record.get("best_progress", run_progress)),
		"is_new_best_progress": bool(record.get("is_new_best_progress", false)),
		"progress_detail": progress_detail,
		"graze_count": _graze_count,
	}
	EventBus.run_summary_ready.emit(summary)
	return summary
