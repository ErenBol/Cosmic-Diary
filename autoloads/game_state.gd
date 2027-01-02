extends Node

enum Difficulty { EASY, NORMAL, HARD }

const SAVE_PATH: String = "user://save_data.json"
const TEMP_SAVE_PATH: String = SAVE_PATH + ".tmp"
const STARTING_COINS: int = 0
const STARTING_LEVEL: int = 1
const INT64_EXCLUSIVE_MAX: float = 9223372036854775808.0
const DEFAULT_BGM_VOLUME: float = 0.85
const DEFAULT_SFX_VOLUME: float = 0.90
const DEFAULT_HAPTICS_ENABLED: bool = true
const DEFAULT_SCREEN_SHAKE_ENABLED: bool = true
const DEFAULT_HARD_MODE: bool = false
const DEFAULT_DIFFICULTY: int = Difficulty.NORMAL
const DEFAULT_DRAG_SENSITIVITY: float = 1.0
const MIN_DRAG_SENSITIVITY: float = 0.65
const MAX_DRAG_SENSITIVITY: float = 1.65
const FULL_SPELL_COIN_BONUS: int = 10
const JACKPOT_DROP_CHANCE: float = 0.05
const JACKPOT_PITY_LIMIT: int = 19
const ENDLESS_SALVAGE_RATIO: float = 0.25
const LEVELS: Array[LevelData] = [
	preload("res://resources/levels/level_01.tres"),
	preload("res://resources/levels/level_02.tres"),
	preload("res://resources/levels/level_03.tres"),
	preload("res://resources/levels/level_04.tres"),
	preload("res://resources/levels/level_05.tres"),
	preload("res://resources/levels/level_06.tres"),
	preload("res://resources/levels/level_07.tres"),
	preload("res://resources/levels/level_08.tres"),
	preload("res://resources/levels/level_09.tres"),
	preload("res://resources/levels/level_10.tres"),
	preload("res://resources/levels/level_11.tres"),
	preload("res://resources/levels/level_12.tres"),
	preload("res://resources/levels/level_13.tres"),
	preload("res://resources/levels/level_14.tres"),
	preload("res://resources/levels/level_15.tres"),
	preload("res://resources/levels/level_16.tres"),
	preload("res://resources/levels/level_17.tres"),
	preload("res://resources/levels/level_18.tres"),
	preload("res://resources/levels/level_19.tres"),
	preload("res://resources/levels/level_20.tres"),
	preload("res://resources/levels/level_21.tres"),
	preload("res://resources/levels/level_22.tres"),
	preload("res://resources/levels/level_23.tres"),
	preload("res://resources/levels/level_24.tres"),
]
const MAX_HP_UPGRADE: UpgradeData = preload("res://resources/upgrades/max_hp.tres")
const FIREPOWER_UPGRADE: UpgradeData = preload("res://resources/upgrades/firepower.tres")
const FIRE_RATE_UPGRADE: UpgradeData = preload("res://resources/upgrades/fire_rate.tres")
const COIN_MAGNET_UPGRADE: UpgradeData = preload("res://resources/upgrades/coin_magnet.tres")
const POWERUP_DURATION_UPGRADE: UpgradeData = preload("res://resources/upgrades/powerup_duration.tres")
const ENERGY_CORE_UPGRADE: UpgradeData = preload("res://resources/upgrades/energy_core.tres")
const LUCKY_CRIT_UPGRADE: UpgradeData = preload("res://resources/upgrades/lucky_crit.tres")
const SPELL_MASTERY_UPGRADE: UpgradeData = preload("res://resources/upgrades/spell_mastery.tres")
const OVERDRIVE_AMP_UPGRADE: UpgradeData = preload("res://resources/upgrades/overdrive_amp.tres")
const UPGRADE_DEFINITIONS: Array[UpgradeData] = [
	MAX_HP_UPGRADE,
	FIREPOWER_UPGRADE,
	FIRE_RATE_UPGRADE,
	COIN_MAGNET_UPGRADE,
	POWERUP_DURATION_UPGRADE,
	ENERGY_CORE_UPGRADE,
	LUCKY_CRIT_UPGRADE,
	SPELL_MASTERY_UPGRADE,
	OVERDRIVE_AMP_UPGRADE,
]
const NOVA_BOMB_SPELL: SpellData = preload("res://resources/spells/nova_bomb.tres")
const EMP_ZAP_SPELL: SpellData = preload("res://resources/spells/emp_zap.tres")
const ORBITAL_WINGMAN_SPELL: SpellData = preload("res://resources/spells/orbital_wingman.tres")
const MIRROR_AEGIS_SPELL: SpellData = preload("res://resources/spells/mirror_aegis.tres")
const CREAM_VORTEX_SPELL: SpellData = preload("res://resources/spells/cream_vortex.tres")
const HYPER_BEAM_SPELL: SpellData = preload("res://resources/spells/hyper_beam.tres")
const SPELL_DEFINITIONS: Array[SpellData] = [
	NOVA_BOMB_SPELL,
	EMP_ZAP_SPELL,
	ORBITAL_WINGMAN_SPELL,
	MIRROR_AEGIS_SPELL,
	CREAM_VORTEX_SPELL,
	HYPER_BEAM_SPELL,
]
const MAX_EQUIPPED_SPELLS: int = 3
const SHIP_DEFINITIONS: Array[ShipData] = [
	preload("res://resources/ships/ship_starter.tres"),
	preload("res://resources/ships/ship_interceptor.tres"),
	preload("res://resources/ships/ship_tanker.tres"),
	preload("res://resources/ships/ship_valkyrie.tres"),
	preload("res://resources/ships/ship_caramel_striker.tres"),
	preload("res://resources/ships/ship_astral_sovereign.tres"),
	preload("res://resources/ships/ship_matcha_tempest.tres"),
	preload("res://resources/ships/ship_obsidian_monarch.tres"),
]
const ACHIEVEMENT_DEFINITIONS: Array[AchievementData] = [
	preload("res://resources/achievements/first_milk_run.tres"),
	preload("res://resources/achievements/sharpshooter.tres"),
	preload("res://resources/achievements/untouchable_ace.tres"),
	preload("res://resources/achievements/meteor_crusher.tres"),
	preload("res://resources/achievements/mine_sweeper.tres"),
	preload("res://resources/achievements/spellcaster.tres"),
	preload("res://resources/achievements/cruiser_buster.tres"),
	preload("res://resources/achievements/carrier_admiral.tres"),
	preload("res://resources/achievements/star_collector.tres"),
	preload("res://resources/achievements/galactic_legend.tres"),
	preload("res://resources/achievements/dreadnought_crusher.tres"),
	preload("res://resources/achievements/sovereign_slayer.tres"),
	preload("res://resources/achievements/cosmos_master.tres"),
	preload("res://resources/achievements/overdrive_ace.tres"),
	preload("res://resources/achievements/overlord_breaker.tres"),
	preload("res://resources/achievements/empress_vanquisher.tres"),
	preload("res://resources/achievements/astral_collector.tres"),
	preload("res://resources/achievements/arsenal_master.tres"),
	preload("res://resources/achievements/matriarch_tamer.tres"),
	preload("res://resources/achievements/titan_breaker.tres"),
	preload("res://resources/achievements/nebula_sovereign.tres"),
	preload("res://resources/achievements/galactic_perfection.tres"),
]
const DEFAULT_CAREER_STATS: Dictionary = {
	"meteors_destroyed": 0,
	"mines_destroyed": 0,
	"spells_cast": 0,
	"boss_1_defeated": 0,
	"boss_2_defeated": 0,
	"boss_3_defeated": 0,
	"boss_4_defeated": 0,
	"boss_5_defeated": 0,
	"boss_6_defeated": 0,
	"boss_seven_defeated": 0,
	"boss_eight_defeated": 0,
	"hard_mode_clears": 0,
	"zero_damage_clears": 0,
	"best_combo": 0,
}

var coins: int = STARTING_COINS:
	set(value):
		if coins != value:
			coins = value
			EventBus.coins_changed.emit(coins)

var current_level: int = STARTING_LEVEL
var highest_unlocked_level: int = 0
var completed_levels: Array[int] = []
var upgrades: Dictionary = {}
var spell_charges: Dictionary = {}
var equipped_spells: Array[String] = ["nova_bomb", "", ""]
var level_stars: Dictionary = {}
var level_best_scores: Dictionary = {}
var level_best_progress: Dictionary = {}
var career_stats: Dictionary = DEFAULT_CAREER_STATS.duplicate()
var unlocked_achievements: Array[String] = []
var claimed_achievements: Array[String] = []
var unlocked_ships: Array[String] = ["starter"]
var equipped_ship_id: String = "starter"
var jackpot_pity: int = 0
var endless_best_wave: int = 0
var endless_best_sector: int = 0
var endless_best_score: int = 0
var endless_mode_active: bool = false
var endless_pot_collecting: bool = false
var endless_unbanked_coins: int = 0
var endless_pot_multiplier: float = 1.0
var endless_sector: int = 1
var debug_god_mode: bool = false
var _last_player_hit_frame: int = -1
var settings: Dictionary = {
	"bgm_volume": DEFAULT_BGM_VOLUME,
	"sfx_volume": DEFAULT_SFX_VOLUME,
	"haptics_enabled": DEFAULT_HAPTICS_ENABLED,
	"screen_shake_enabled": DEFAULT_SCREEN_SHAKE_ENABLED,
	"difficulty": DEFAULT_DIFFICULTY,
	"hard_mode": DEFAULT_HARD_MODE,
	"drag_sensitivity": DEFAULT_DRAG_SENSITIVITY,
	"tutorial_seen": false,
}

var current_level_index: int:
	get:
		return current_level - STARTING_LEVEL
	set(value):
		current_level = clampi(value + STARTING_LEVEL, STARTING_LEVEL, LEVELS.size())


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.player_died.connect(_on_player_died)
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.meteor_destroyed.connect(_on_meteor_destroyed)
	EventBus.mine_popped.connect(_on_mine_popped)
	EventBus.spell_cast.connect(_on_spell_cast)
	EventBus.score_changed.connect(_on_score_changed)
	EventBus.run_summary_ready.connect(_on_run_summary_ready)
	EventBus.player_hit.connect(_on_player_hit)
	if FileAccess.file_exists(SAVE_PATH):
		var result: Error = load_game()
		if result != OK:
			push_warning("Could not load %s (%s)." % [SAVE_PATH, error_string(result)])


func add_coins(value: int) -> void:
	if value <= 0:
		return
	if endless_mode_active and endless_pot_collecting:
		endless_unbanked_coins += value
		EventBus.endless_pot_changed.emit(endless_unbanked_coins, endless_pot_multiplier, endless_sector)
		return
	coins += value


static func is_pc_debug_enabled() -> bool:
	return OS.is_debug_build() and OS.get_name() != "Android" and OS.get_name() != "iOS"


func _unhandled_input(event: InputEvent) -> void:
	if not is_pc_debug_enabled():
		return
	var key_event: InputEventKey = event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	match key_event.physical_keycode:
		KEY_F2:
			debug_grant_resources()
			get_viewport().set_input_as_handled()
		KEY_F3:
			debug_unlock_all()
			get_viewport().set_input_as_handled()
		KEY_F9:
			debug_reset_save()
			get_viewport().set_input_as_handled()


func debug_reset_save() -> void:
	if not is_pc_debug_enabled():
		return
	var result: Error = reset_save()
	if result != OK:
		push_error("Could not reset the save (%s)." % error_string(result))
		return
	AudioManager.play_sfx("ui_click")
	print("[DEV] Save reset to fresh defaults.")
	var scene: Node = get_tree().current_scene
	if scene != null and scene.has_method("reset_run_in_memory"):
		scene.call("reset_run_in_memory", false)


func debug_grant_resources() -> void:
	if not is_pc_debug_enabled():
		return
	coins += 500
	for spell_data: SpellData in SPELL_DEFINITIONS:
		var cap: int = get_effective_spell_max_charges(spell_data)
		spell_charges[spell_data.spell_id] = cap
		EventBus.spell_charges_changed.emit(spell_data.spell_id, cap)
	save_game()
	AudioManager.play_sfx("powerup", 0.04)
	EventBus.debug_state_changed.emit()
	print("[DEV] Granted +500 coins and max spells.")


func debug_unlock_all() -> void:
	if not is_pc_debug_enabled():
		return
	highest_unlocked_level = LEVELS.size() - 1
	career_stats["boss_seven_defeated"] = maxi(_get_career_stat("boss_seven_defeated"), 1)
	career_stats["boss_eight_defeated"] = maxi(_get_career_stat("boss_eight_defeated"), 1)
	for idx: int in range(LEVELS.size()):
		if not completed_levels.has(idx):
			completed_levels.append(idx)
	completed_levels.sort()
	for ship_data: ShipData in SHIP_DEFINITIONS:
		if not unlocked_ships.has(ship_data.ship_id):
			unlocked_ships.append(ship_data.ship_id)
	_evaluate_achievements()
	save_game()
	AudioManager.play_sfx("powerup", 0.04)
	EventBus.debug_state_changed.emit()
	print("[DEV] Unlocked all %d levels, upgrades, spells, and %d ships." % [LEVELS.size(), SHIP_DEFINITIONS.size()])


func get_level_data() -> LevelData:
	return LEVELS[current_level_index]


func is_level_unlocked(index: int) -> bool:
	return index >= 0 and index < LEVELS.size() and index <= highest_unlocked_level


func is_level_completed(index: int) -> bool:
	return index >= 0 and completed_levels.has(index)


func is_boss_level(index: int) -> bool:
	return index >= 0 and index < LEVELS.size() and LEVELS[index].boss_data != null


func start_level(index: int) -> void:
	if not is_level_unlocked(index):
		return
	endless_mode_active = false
	endless_pot_collecting = false
	var next_level: int = index + STARTING_LEVEL
	var result: Error = _write_save(coins, next_level, upgrades, highest_unlocked_level, completed_levels, spell_charges, level_stars, level_best_scores, level_best_progress, settings, career_stats, unlocked_achievements, claimed_achievements, unlocked_ships, equipped_ship_id)
	if result != OK:
		push_error("Could not save %s (%s)." % [SAVE_PATH, error_string(result)])
		return
	current_level_index = index
	var tree: SceneTree = get_tree()
	tree.paused = false
	TimeManager.trigger_time_slow(1.0, 0.0)
	var transition_result: Error = tree.change_scene_to_file("res://scenes/main/main.tscn")
	if transition_result != OK:
		push_error("Could not start level %d (%s)." % [next_level, error_string(transition_result)])


func is_endless_unlocked() -> bool:
	return is_level_completed(2) or highest_unlocked_level >= 3


func start_endless_mode() -> void:
	if not is_endless_unlocked():
		return
	endless_mode_active = true
	reset_endless_pot()
	var tree: SceneTree = get_tree()
	tree.paused = false
	TimeManager.trigger_time_slow(1.0, 0.0)
	var transition_result: Error = tree.change_scene_to_file("res://scenes/main/main.tscn")
	if transition_result != OK:
		endless_mode_active = false
		endless_pot_collecting = false
		push_error("Could not start endless mode (%s)." % error_string(transition_result))


func reset_endless_pot() -> void:
	endless_unbanked_coins = 0
	endless_pot_multiplier = 1.0
	endless_sector = 1
	endless_pot_collecting = endless_mode_active
	EventBus.endless_pot_changed.emit(endless_unbanked_coins, endless_pot_multiplier, endless_sector)


func advance_endless_sector() -> void:
	endless_sector += 1
	endless_pot_multiplier = 1.0 + float(endless_sector - 1) * 0.5
	EventBus.endless_pot_changed.emit(endless_unbanked_coins, endless_pot_multiplier, endless_sector)


func get_endless_banked_preview() -> int:
	return int(roundf(float(endless_unbanked_coins) * endless_pot_multiplier))


func get_endless_next_multiplier() -> float:
	return 1.0 + float(endless_sector) * 0.5


func roll_jackpot_pickup() -> bool:
	var hit: bool = jackpot_pity >= JACKPOT_PITY_LIMIT or randf() < JACKPOT_DROP_CHANCE
	if hit:
		jackpot_pity = 0
	else:
		jackpot_pity += 1
	var result: Error = save_game()
	if result != OK:
		push_warning("Could not save %s (%s)." % [SAVE_PATH, error_string(result)])
	return hit


func finish_endless_run(wave_reached: int, sector_reached: int, score: int, extracted: bool) -> Dictionary:
	endless_pot_collecting = false
	var base_pot: int = maxi(endless_unbanked_coins, 0)
	var payout: int = get_endless_banked_preview() if extracted else floori(float(base_pot) * ENDLESS_SALVAGE_RATIO)
	var clamped_wave: int = maxi(wave_reached, 1)
	var clamped_sector: int = maxi(sector_reached, 1)
	var clamped_score: int = maxi(score, 0)
	var next_coins: int = coins + payout
	var next_best_wave: int = maxi(endless_best_wave, clamped_wave)
	var next_best_sector: int = maxi(endless_best_sector, clamped_sector)
	var next_best_score: int = maxi(endless_best_score, clamped_score)
	var is_new_best_score: bool = clamped_score > endless_best_score
	var is_new_best_wave: bool = clamped_wave > endless_best_wave
	var extra_meta: Dictionary = {
		"jackpot_pity": jackpot_pity,
		"endless_best_wave": next_best_wave,
		"endless_best_sector": next_best_sector,
		"endless_best_score": next_best_score,
	}
	var result: Error = _write_save(
		next_coins,
		current_level,
		upgrades,
		highest_unlocked_level,
		completed_levels,
		spell_charges,
		level_stars,
		level_best_scores,
		level_best_progress,
		settings,
		career_stats,
		unlocked_achievements,
		claimed_achievements,
		unlocked_ships,
		equipped_ship_id,
		extra_meta,
	)
	if result == OK:
		endless_best_wave = next_best_wave
		endless_best_sector = next_best_sector
		endless_best_score = next_best_score
		coins = next_coins
	else:
		push_warning("Could not save %s (%s)." % [SAVE_PATH, error_string(result)])
	return {
		"banked_coins": payout if result == OK else 0,
		"unbanked_base": base_pot,
		"multiplier": endless_pot_multiplier,
		"best_wave": endless_best_wave,
		"best_sector": endless_best_sector,
		"best_score": endless_best_score,
		"is_new_best_score": is_new_best_score and result == OK,
		"is_new_best_wave": is_new_best_wave and result == OK,
	}


func has_next_level(level_number: int) -> bool:
	return level_number < LEVELS.size()


func is_final_level(level_number: int) -> bool:
	return not has_next_level(level_number)


func advance_level() -> Error:
	var next_level: int = current_level + 1 if has_next_level(current_level) else current_level
	var finished_index: int = current_level_index
	var next_highest: int = maxi(highest_unlocked_level, mini(finished_index + 1, LEVELS.size() - 1))
	var next_completed: Array[int] = completed_levels.duplicate()
	if not next_completed.has(finished_index):
		next_completed.append(finished_index)
		next_completed.sort()
	var result: Error = _write_save(coins, next_level, upgrades, next_highest, next_completed, spell_charges, level_stars, level_best_scores, level_best_progress, settings, career_stats, unlocked_achievements, claimed_achievements, unlocked_ships, equipped_ship_id)
	if result == OK:
		current_level = next_level
		highest_unlocked_level = next_highest
		completed_levels = next_completed
	return result


func is_requirement_met(required_level_clear: int) -> bool:
	return required_level_clear <= 0 or is_level_completed(required_level_clear - 1)


func is_upgrade_unlocked(data: UpgradeData) -> bool:
	if data == null:
		return false
	return get_upgrade_level(data.id) > 0 or is_requirement_met(data.required_level_clear)


func is_spell_unlocked(data: SpellData) -> bool:
	if data == null:
		return false
	return get_spell_charges(data.spell_id) > 0 or is_requirement_met(data.required_level_clear)


func is_ship_gate_met(data: ShipData) -> bool:
	if data == null:
		return false
	return is_ship_unlocked(data.ship_id) or is_requirement_met(data.required_level_clear)


func get_unlocked_spells() -> Array[SpellData]:
	var result: Array[SpellData] = []
	for data: SpellData in SPELL_DEFINITIONS:
		if is_spell_unlocked(data):
			result.append(data)
	return result


func get_equipped_spells() -> Array[String]:
	while equipped_spells.size() < MAX_EQUIPPED_SPELLS:
		equipped_spells.append("")
	if equipped_spells.size() > MAX_EQUIPPED_SPELLS:
		equipped_spells = equipped_spells.slice(0, MAX_EQUIPPED_SPELLS)
	return equipped_spells.duplicate()


func is_spell_equipped(spell_id: String) -> bool:
	return not spell_id.is_empty() and equipped_spells.has(spell_id)


func get_spell_slot_index(spell_id: String) -> int:
	if spell_id.is_empty():
		return -1
	return equipped_spells.find(spell_id)


func toggle_equip_spell(spell_id: String) -> bool:
	var data: SpellData = get_spell_data(spell_id)
	if data == null or not is_spell_unlocked(data):
		return false
	var next_equipped: Array[String] = get_equipped_spells()
	var existing_slot: int = next_equipped.find(spell_id)
	if existing_slot != -1:
		next_equipped[existing_slot] = ""
	else:
		var empty_slot: int = next_equipped.find("")
		if empty_slot != -1:
			next_equipped[empty_slot] = spell_id
		else:
			next_equipped[MAX_EQUIPPED_SPELLS - 1] = spell_id
	var meta: Dictionary = {"equipped_spells": next_equipped}
	if _write_save(coins, current_level, upgrades, highest_unlocked_level, completed_levels, spell_charges, level_stars, level_best_scores, level_best_progress, settings, career_stats, unlocked_achievements, claimed_achievements, unlocked_ships, equipped_ship_id, meta) != OK:
		return false
	equipped_spells = next_equipped
	EventBus.equipped_spells_changed.emit(equipped_spells.duplicate())
	return true


func _auto_equip_if_slot_free(spell_id: String, current_equipped: Array[String]) -> Array[String]:
	var next_equipped: Array[String] = current_equipped.duplicate()
	while next_equipped.size() < MAX_EQUIPPED_SPELLS:
		next_equipped.append("")
	if next_equipped.has(spell_id):
		return next_equipped
	var empty_slot: int = next_equipped.find("")
	if empty_slot != -1:
		next_equipped[empty_slot] = spell_id
	return next_equipped


func get_upgrade_level(id: String) -> int:
	var saved_level: Variant = upgrades.get(id, 0)
	return int(saved_level) if _is_saved_integer(saved_level, 0) else 0


func get_upgrade_cost(data: UpgradeData) -> int:
	return data.base_cost + data.cost_step * mini(get_upgrade_level(data.id), data.max_level)


func purchase_upgrade(data: UpgradeData) -> bool:
	if data == null or not is_upgrade_unlocked(data):
		return false
	var upgrade_level: int = get_upgrade_level(data.id)
	var cost: int = get_upgrade_cost(data)
	if upgrade_level >= data.max_level or coins < cost:
		return false

	var next_coins: int = coins - cost
	var next_upgrades: Dictionary = upgrades.duplicate()
	next_upgrades[data.id] = upgrade_level + 1
	if _write_save(next_coins, current_level, next_upgrades, highest_unlocked_level, completed_levels, spell_charges, level_stars, level_best_scores, level_best_progress, settings, career_stats, unlocked_achievements, claimed_achievements, unlocked_ships, equipped_ship_id) != OK:
		return false

	upgrades = next_upgrades
	coins = next_coins
	return true


func get_spell_data(spell_id: String) -> SpellData:
	for data: SpellData in SPELL_DEFINITIONS:
		if data.spell_id == spell_id:
			return data
	return null


func get_ship_data(ship_id: String) -> ShipData:
	for data: ShipData in SHIP_DEFINITIONS:
		if data.ship_id == ship_id:
			return data
	return null


func get_equipped_ship() -> ShipData:
	var data: ShipData = get_ship_data(equipped_ship_id)
	return data if data != null else SHIP_DEFINITIONS[0]


func is_ship_unlocked(ship_id: String) -> bool:
	return unlocked_ships.has(ship_id)


func can_unlock_ship_by_stars(data: ShipData) -> bool:
	return data != null and is_ship_gate_met(data) and data.unlock_stars > 0 and get_total_stars() >= data.unlock_stars


func unlock_ship(data: ShipData) -> bool:
	if data == null or is_ship_unlocked(data.ship_id) or not is_ship_gate_met(data):
		return false
	var free_unlock: bool = can_unlock_ship_by_stars(data)
	if not free_unlock and coins < data.unlock_cost:
		return false
	var next_coins: int = coins if free_unlock else coins - data.unlock_cost
	var next_unlocked_ships: Array[String] = unlocked_ships.duplicate()
	next_unlocked_ships.append(data.ship_id)
	if _write_save(next_coins, current_level, upgrades, highest_unlocked_level, completed_levels, spell_charges, level_stars, level_best_scores, level_best_progress, settings, career_stats, unlocked_achievements, claimed_achievements, next_unlocked_ships, data.ship_id) != OK:
		return false
	unlocked_ships = next_unlocked_ships
	coins = next_coins
	equipped_ship_id = data.ship_id
	EventBus.ship_equipped.emit(data.ship_id)
	return true


func equip_ship(ship_id: String) -> bool:
	if not is_ship_unlocked(ship_id) or equipped_ship_id == ship_id:
		return false
	if _write_save(coins, current_level, upgrades, highest_unlocked_level, completed_levels, spell_charges, level_stars, level_best_scores, level_best_progress, settings, career_stats, unlocked_achievements, claimed_achievements, unlocked_ships, ship_id) != OK:
		return false
	equipped_ship_id = ship_id
	EventBus.ship_equipped.emit(ship_id)
	return true


func get_achievement_progress(data: AchievementData) -> int:
	if data == null:
		return 0
	var progress: int = 0
	match data.metric:
		AchievementData.MetricType.LEVEL_CLEAR:
			progress = completed_levels.size()
		AchievementData.MetricType.MAX_COMBO:
			progress = _get_career_stat("best_combo")
		AchievementData.MetricType.ZERO_DAMAGE_CLEAR:
			progress = _get_career_stat("zero_damage_clears")
		AchievementData.MetricType.METEORS_DESTROYED:
			progress = _get_career_stat("meteors_destroyed")
		AchievementData.MetricType.MINES_DESTROYED:
			progress = _get_career_stat("mines_destroyed")
		AchievementData.MetricType.SPELLS_CAST:
			progress = _get_career_stat("spells_cast")
		AchievementData.MetricType.BOSS_ONE_DEFEATED:
			progress = _get_career_stat("boss_1_defeated")
		AchievementData.MetricType.BOSS_TWO_DEFEATED:
			progress = _get_career_stat("boss_2_defeated")
		AchievementData.MetricType.BOSS_THREE_DEFEATED:
			progress = _get_career_stat("boss_3_defeated")
		AchievementData.MetricType.BOSS_FOUR_DEFEATED:
			progress = _get_career_stat("boss_4_defeated")
		AchievementData.MetricType.BOSS_FIVE_DEFEATED:
			progress = _get_career_stat("boss_5_defeated")
		AchievementData.MetricType.BOSS_SIX_DEFEATED:
			progress = _get_career_stat("boss_6_defeated")
		AchievementData.MetricType.BOSS_SEVEN_DEFEATED:
			progress = _get_career_stat("boss_seven_defeated")
		AchievementData.MetricType.BOSS_EIGHT_DEFEATED:
			progress = _get_career_stat("boss_eight_defeated")
		AchievementData.MetricType.HARD_MODE_CLEAR:
			progress = _get_career_stat("hard_mode_clears")
		AchievementData.MetricType.TOTAL_STARS:
			progress = get_total_stars()
	return clampi(progress, 0, maxi(data.target_value, 0))


func is_achievement_unlocked(achievement_id: String) -> bool:
	return unlocked_achievements.has(achievement_id)


func is_achievement_claimed(achievement_id: String) -> bool:
	return claimed_achievements.has(achievement_id)


func get_unclaimed_achievement_count() -> int:
	var count: int = 0
	for achievement_id: String in unlocked_achievements:
		if not claimed_achievements.has(achievement_id):
			count += 1
	return count


func claim_achievement(data: AchievementData) -> bool:
	if data == null or not is_achievement_unlocked(data.id) or is_achievement_claimed(data.id):
		return false
	var next_coins: int = coins + data.reward_coins
	var next_claimed: Array[String] = claimed_achievements.duplicate()
	next_claimed.append(data.id)
	var next_spell_charges: Dictionary = spell_charges.duplicate()
	var changed_spell: bool = false
	var spell_count: int = 0
	if not data.reward_spell_id.is_empty() and data.reward_spell_count > 0:
		var spell_data: SpellData = get_spell_data(data.reward_spell_id)
		if spell_data != null:
			var max_cap: int = get_effective_spell_max_charges(spell_data)
			var current_count: int = get_spell_charges(data.reward_spell_id)
			if current_count >= max_cap:
				next_coins += FULL_SPELL_COIN_BONUS
			else:
				spell_count = mini(current_count + data.reward_spell_count, max_cap)
				next_spell_charges[data.reward_spell_id] = spell_count
				changed_spell = true
	var next_equipped_claim: Array[String] = equipped_spells
	if changed_spell:
		next_equipped_claim = _auto_equip_if_slot_free(data.reward_spell_id, equipped_spells)
	var claim_meta: Dictionary = {"equipped_spells": next_equipped_claim}
	if _write_save(next_coins, current_level, upgrades, highest_unlocked_level, completed_levels, next_spell_charges, level_stars, level_best_scores, level_best_progress, settings, career_stats, unlocked_achievements, next_claimed, unlocked_ships, equipped_ship_id, claim_meta) != OK:
		return false
	claimed_achievements = next_claimed
	spell_charges = next_spell_charges
	var claim_equip_changed: bool = next_equipped_claim != equipped_spells
	equipped_spells = next_equipped_claim
	coins = next_coins
	if claim_equip_changed:
		EventBus.equipped_spells_changed.emit(equipped_spells.duplicate())
	if changed_spell:
		EventBus.spell_charges_changed.emit(data.reward_spell_id, spell_count)
	EventBus.achievement_claimed.emit(data.id)
	return true


func _get_career_stat(stat_id: String) -> int:
	var value: Variant = career_stats.get(stat_id, 0)
	return int(value) if _is_saved_integer(value, 0) else 0


func get_effective_spell_max_charges(data: SpellData) -> int:
	if data == null:
		return 0
	var mastery_lvl: int = get_upgrade_level(SPELL_MASTERY_UPGRADE.id)
	var bonus: int = 2 if mastery_lvl >= 5 else (1 if mastery_lvl >= 3 else 0)
	return data.max_charges + bonus


func get_spell_charges(spell_id: String) -> int:
	var data: SpellData = get_spell_data(spell_id)
	if data == null:
		return 0
	var saved_count: Variant = spell_charges.get(spell_id, 0)
	var count: int = int(saved_count) if _is_saved_integer(saved_count, 0) else 0
	return clampi(count, 0, get_effective_spell_max_charges(data))


func add_spell_charge(spell_id: String, amount: int = 1) -> bool:
	var data: SpellData = get_spell_data(spell_id)
	if data == null or amount <= 0:
		return false
	var max_cap: int = get_effective_spell_max_charges(data)
	var current_count: int = get_spell_charges(spell_id)
	if current_count >= max_cap:
		return false
	var next_count: int = mini(current_count + amount, max_cap)
	spell_charges[spell_id] = next_count
	var next_equipped: Array[String] = _auto_equip_if_slot_free(spell_id, equipped_spells)
	if next_equipped != equipped_spells:
		equipped_spells = next_equipped
		save_game()
		EventBus.equipped_spells_changed.emit(equipped_spells.duplicate())
	EventBus.spell_charges_changed.emit(spell_id, next_count)
	return true


func buy_spell(data: SpellData) -> bool:
	if data == null or not is_spell_unlocked(data):
		return false
	var max_cap: int = get_effective_spell_max_charges(data)
	var current_count: int = get_spell_charges(data.spell_id)
	if current_count >= max_cap or coins < data.shop_cost:
		return false

	var next_coins: int = coins - data.shop_cost
	var next_charges: Dictionary = spell_charges.duplicate()
	var next_count: int = current_count + 1
	next_charges[data.spell_id] = next_count
	var next_equipped: Array[String] = _auto_equip_if_slot_free(data.spell_id, equipped_spells)
	var meta: Dictionary = {"equipped_spells": next_equipped}
	if _write_save(next_coins, current_level, upgrades, highest_unlocked_level, completed_levels, next_charges, level_stars, level_best_scores, level_best_progress, settings, career_stats, unlocked_achievements, claimed_achievements, unlocked_ships, equipped_ship_id, meta) != OK:
		return false

	spell_charges = next_charges
	var equip_changed: bool = next_equipped != equipped_spells
	equipped_spells = next_equipped
	coins = next_coins
	if equip_changed:
		EventBus.equipped_spells_changed.emit(equipped_spells.duplicate())
	EventBus.spell_charges_changed.emit(data.spell_id, next_count)
	return true


func consume_spell(spell_id: String) -> bool:
	var current_count: int = get_spell_charges(spell_id)
	if current_count <= 0:
		return false
	var next_count: int = current_count - 1
	if next_count > 0:
		spell_charges[spell_id] = next_count
	else:
		spell_charges.erase(spell_id)
	EventBus.spell_charges_changed.emit(spell_id, next_count)
	EventBus.spell_cast.emit(spell_id)
	return true


func get_max_hp_bonus() -> int:
	return int(_upgrade_value(MAX_HP_UPGRADE))


func get_damage_mult() -> float:
	return 1.0 + _upgrade_value(FIREPOWER_UPGRADE)


func get_fire_rate_mult() -> float:
	return 1.0 + _upgrade_value(FIRE_RATE_UPGRADE)


func get_coin_magnet_bonus() -> float:
	return _upgrade_value(COIN_MAGNET_UPGRADE)


func get_powerup_duration_mult() -> float:
	return 1.0 + _upgrade_value(POWERUP_DURATION_UPGRADE)


func get_overdrive_duration_bonus() -> float:
	return float(get_upgrade_level(OVERDRIVE_AMP_UPGRADE.id)) * 0.8


func get_overdrive_damage_mult() -> float:
	return 1.35 + float(get_upgrade_level(OVERDRIVE_AMP_UPGRADE.id)) * 0.05


func get_energy_gain_mult() -> float:
	var ship: ShipData = get_equipped_ship()
	var ship_mult: float = ship.energy_gain_mult if ship != null else 1.0
	return (1.0 + _upgrade_value(ENERGY_CORE_UPGRADE)) * ship_mult


func get_crit_chance() -> float:
	var ship: ShipData = get_equipped_ship()
	var ship_bonus: float = ship.crit_chance_bonus if ship != null else 0.0
	return clampf(_upgrade_value(LUCKY_CRIT_UPGRADE) + ship_bonus, 0.0, 0.75)


func get_spell_cooldown_mult() -> float:
	var ship: ShipData = get_equipped_ship()
	var ship_mult: float = ship.spell_cooldown_mult if ship != null else 1.0
	return clampf((1.0 - _upgrade_value(SPELL_MASTERY_UPGRADE)) * ship_mult, 0.35, 1.0)


func _upgrade_value(data: UpgradeData) -> float:
	return float(mini(get_upgrade_level(data.id), data.max_level)) * data.value_per_level


func get_level_stars(index: int) -> int:
	return int(level_stars.get(str(index), 0))


func get_total_stars() -> int:
	var total: int = 0
	for index: int in range(LEVELS.size()):
		total += get_level_stars(index)
	return total


func get_max_total_stars() -> int:
	return LEVELS.size() * 3


func get_level_best_score(index: int) -> int:
	return int(level_best_scores.get(str(index), 0))


func get_level_best_progress(index: int) -> float:
	var value: Variant = level_best_progress.get(str(index), 1.0 if completed_levels.has(index) else 0.0)
	if not value is int and not value is float:
		return 0.0
	return clampf(float(value), 0.0, 1.0)


func record_level_result(level_index: int, score: int, stars: int, won: bool, run_progress: float = 0.0) -> Dictionary:
	var key: String = str(level_index)
	var previous_best: int = get_level_best_score(level_index)
	var clamped_score: int = maxi(score, 0)
	var next_best_score: int = maxi(previous_best, clamped_score)
	var is_new_best: bool = clamped_score > previous_best
	var previous_best_progress: float = get_level_best_progress(level_index)
	var clamped_progress: float = clampf(run_progress, 0.0, 1.0)
	var next_best_progress: float = 1.0 if won else maxf(previous_best_progress, clamped_progress)
	var is_new_best_progress: bool = next_best_progress > previous_best_progress
	var previous_stars: int = get_level_stars(level_index)
	var next_best_stars: int = previous_stars
	var next_scores: Dictionary = level_best_scores.duplicate()
	var next_stars: Dictionary = level_stars.duplicate()
	var next_progress: Dictionary = level_best_progress.duplicate()
	if level_index >= 0 and level_index < LEVELS.size():
		next_scores[key] = next_best_score
		next_progress[key] = next_best_progress
		if won:
			next_best_stars = maxi(previous_stars, clampi(stars, 1, 3))
			next_stars[key] = next_best_stars
	var result: Error = _write_save(
		coins,
		current_level,
		upgrades,
		highest_unlocked_level,
		completed_levels,
		spell_charges,
		next_stars,
		next_scores,
		next_progress,
		settings,
		career_stats,
		unlocked_achievements,
		claimed_achievements,
		unlocked_ships,
		equipped_ship_id,
	)
	if result == OK:
		level_best_scores = next_scores
		level_stars = next_stars
		level_best_progress = next_progress
	else:
		push_warning("Could not save %s (%s)." % [SAVE_PATH, error_string(result)])
		return {
			"best_score": previous_best,
			"is_new_best": false,
			"best_stars": previous_stars,
			"previous_best_progress": previous_best_progress,
			"best_progress": previous_best_progress,
			"is_new_best_progress": false,
		}
	return {
		"best_score": next_best_score,
		"is_new_best": is_new_best,
		"best_stars": next_best_stars,
		"previous_best_progress": previous_best_progress,
		"best_progress": next_best_progress,
		"is_new_best_progress": is_new_best_progress,
	}


func get_bgm_volume() -> float:
	return _get_setting_float("bgm_volume", DEFAULT_BGM_VOLUME, 0.0, 1.0)


func get_sfx_volume() -> float:
	return _get_setting_float("sfx_volume", DEFAULT_SFX_VOLUME, 0.0, 1.0)


func is_haptics_enabled() -> bool:
	var value: Variant = settings.get("haptics_enabled", DEFAULT_HAPTICS_ENABLED)
	return bool(value) if value is bool else DEFAULT_HAPTICS_ENABLED


func is_screen_shake_enabled() -> bool:
	var value: Variant = settings.get("screen_shake_enabled", DEFAULT_SCREEN_SHAKE_ENABLED)
	return bool(value) if value is bool else DEFAULT_SCREEN_SHAKE_ENABLED


func get_difficulty() -> Difficulty:
	var value: Variant = settings.get("difficulty", null)
	if _is_saved_integer(value, Difficulty.EASY) and int(value) <= Difficulty.HARD:
		return int(value) as Difficulty
	return Difficulty.HARD if _is_legacy_hard_mode() else Difficulty.NORMAL


func set_difficulty(difficulty: Difficulty) -> void:
	var clamped: int = clampi(int(difficulty), Difficulty.EASY, Difficulty.HARD)
	settings["difficulty"] = clamped
	settings["hard_mode"] = clamped == Difficulty.HARD
	_save_settings_with_warning()


func cycle_difficulty() -> Difficulty:
	var next_diff: Difficulty = ((int(get_difficulty()) + 1) % 3) as Difficulty
	set_difficulty(next_diff)
	return next_diff


func is_easy_mode() -> bool:
	return get_difficulty() == Difficulty.EASY


func is_hard_mode() -> bool:
	return get_difficulty() == Difficulty.HARD


func set_hard_mode(enabled: bool) -> void:
	set_difficulty(Difficulty.HARD if enabled else Difficulty.NORMAL)


func get_enemy_hp_mult() -> float:
	match get_difficulty():
		Difficulty.EASY:
			return 0.72
		Difficulty.HARD:
			return 1.45
		_:
			return 1.0


func get_enemy_bullet_speed_mult() -> float:
	match get_difficulty():
		Difficulty.EASY:
			return 0.82
		Difficulty.HARD:
			return 1.18
		_:
			return 1.0


func get_enemy_fire_interval_mult() -> float:
	match get_difficulty():
		Difficulty.EASY:
			return 1.22
		Difficulty.HARD:
			return 0.85
		_:
			return 1.0


func get_score_mult() -> float:
	match get_difficulty():
		Difficulty.EASY:
			return 0.80
		Difficulty.HARD:
			return 1.50
		_:
			return 1.0


func _is_legacy_hard_mode() -> bool:
	var value: Variant = settings.get("hard_mode", DEFAULT_HARD_MODE)
	return bool(value) if value is bool else DEFAULT_HARD_MODE


func get_drag_sensitivity() -> float:
	return _get_setting_float("drag_sensitivity", DEFAULT_DRAG_SENSITIVITY, MIN_DRAG_SENSITIVITY, MAX_DRAG_SENSITIVITY)


func has_seen_tutorial() -> bool:
	var value: Variant = settings.get("tutorial_seen", false)
	return bool(value) if value is bool else false


func set_bgm_volume(value: float) -> void:
	settings["bgm_volume"] = clampf(value, 0.0, 1.0)
	AudioManager.apply_volume_settings()
	_save_settings_with_warning()


func set_sfx_volume(value: float) -> void:
	settings["sfx_volume"] = clampf(value, 0.0, 1.0)
	AudioManager.apply_volume_settings()
	_save_settings_with_warning()


func set_haptics_enabled(enabled: bool) -> void:
	settings["haptics_enabled"] = enabled
	_save_settings_with_warning()


func set_screen_shake_enabled(enabled: bool) -> void:
	settings["screen_shake_enabled"] = enabled
	_save_settings_with_warning()


func set_drag_sensitivity(value: float) -> void:
	settings["drag_sensitivity"] = clampf(value, MIN_DRAG_SENSITIVITY, MAX_DRAG_SENSITIVITY)
	_save_settings_with_warning()


func mark_tutorial_seen() -> void:
	settings["tutorial_seen"] = true
	_save_settings_with_warning()


func save_settings() -> Error:
	return save_game()


func _get_setting_float(key: String, default_value: float, minimum: float, maximum: float) -> float:
	var value: Variant = settings.get(key, default_value)
	if not value is int and not value is float:
		return default_value
	return clampf(float(value), minimum, maximum)


func _save_settings_with_warning() -> void:
	var result: Error = save_settings()
	if result != OK:
		push_warning("Could not save %s (%s)." % [SAVE_PATH, error_string(result)])


func save_game() -> Error:
	return _write_save(coins, current_level, upgrades, highest_unlocked_level, completed_levels, spell_charges, level_stars, level_best_scores, level_best_progress, settings, career_stats, unlocked_achievements, claimed_achievements, unlocked_ships, equipped_ship_id)


func reset_save() -> Error:
	var empty_upgrades: Dictionary = {}
	var empty_completed_levels: Array[int] = []
	var empty_spell_charges: Dictionary = {}
	var reset_settings: Dictionary = settings.duplicate()
	reset_settings["tutorial_seen"] = false
	var reset_meta: Dictionary = {
		"jackpot_pity": 0,
		"endless_best_wave": 0,
		"endless_best_sector": 0,
		"endless_best_score": 0,
		"equipped_spells": ["nova_bomb", "", ""],
	}
	var result: Error = _write_save(STARTING_COINS, STARTING_LEVEL, empty_upgrades, 0, empty_completed_levels, empty_spell_charges, {}, {}, {}, reset_settings, DEFAULT_CAREER_STATS, [], [], ["starter"], "starter", reset_meta)
	if result != OK:
		return result

	current_level = STARTING_LEVEL
	highest_unlocked_level = 0
	completed_levels.clear()
	upgrades = empty_upgrades
	spell_charges = empty_spell_charges
	equipped_spells = ["nova_bomb", "", ""]
	level_stars = {}
	level_best_scores = {}
	level_best_progress = {}
	settings = reset_settings
	career_stats = DEFAULT_CAREER_STATS.duplicate()
	unlocked_achievements.clear()
	claimed_achievements.clear()
	unlocked_ships = ["starter"]
	equipped_ship_id = "starter"
	jackpot_pity = 0
	endless_best_wave = 0
	endless_best_sector = 0
	endless_best_score = 0
	endless_mode_active = false
	endless_pot_collecting = false
	endless_unbanked_coins = 0
	endless_pot_multiplier = 1.0
	endless_sector = 1
	debug_god_mode = false
	for data: SpellData in SPELL_DEFINITIONS:
		EventBus.spell_charges_changed.emit(data.spell_id, 0)
	EventBus.equipped_spells_changed.emit(equipped_spells.duplicate())
	if coins == STARTING_COINS:
		EventBus.coins_changed.emit(coins)
	else:
		coins = STARTING_COINS
	EventBus.ship_equipped.emit("starter")
	EventBus.debug_state_changed.emit()
	return OK


func _write_save(
	wallet: int,
	level_number: int,
	upgrade_levels: Dictionary,
	unlocked_level: int,
	cleared_levels: Array[int],
	saved_spells: Dictionary,
	saved_level_stars: Dictionary,
	saved_level_best_scores: Dictionary,
	saved_level_best_progress: Dictionary,
	saved_settings: Dictionary,
	saved_career_stats: Dictionary,
	saved_unlocked_achievements: Array,
	saved_claimed_achievements: Array,
	saved_unlocked_ships: Array,
	saved_equipped_ship_id: String,
	extra_meta: Dictionary = {},
) -> Error:
	var file: FileAccess = FileAccess.open(TEMP_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()

	var data: Dictionary = {
		"coins": wallet,
		"current_level": level_number,
		"upgrades": upgrade_levels,
		"highest_unlocked_level": unlocked_level,
		"completed_levels": cleared_levels,
		"spell_charges": saved_spells,
		"level_stars": saved_level_stars,
		"level_best_scores": saved_level_best_scores,
		"level_best_progress": saved_level_best_progress,
		"settings": saved_settings,
		"career_stats": saved_career_stats,
		"unlocked_achievements": saved_unlocked_achievements,
		"claimed_achievements": saved_claimed_achievements,
		"unlocked_ships": saved_unlocked_ships,
		"equipped_ship_id": saved_equipped_ship_id,
		"jackpot_pity": int(extra_meta.get("jackpot_pity", jackpot_pity)),
		"endless_best_wave": int(extra_meta.get("endless_best_wave", endless_best_wave)),
		"endless_best_sector": int(extra_meta.get("endless_best_sector", endless_best_sector)),
		"endless_best_score": int(extra_meta.get("endless_best_score", endless_best_score)),
		"equipped_spells": extra_meta.get("equipped_spells", equipped_spells),
	}
	var written: bool = file.store_string(JSON.stringify(data))
	file.close()
	if not written:
		return ERR_FILE_CANT_WRITE
	return DirAccess.rename_absolute(TEMP_SAVE_PATH, SAVE_PATH)


func load_game() -> Error:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return FileAccess.get_open_error()

	var json: JSON = JSON.new()
	var result: Error = json.parse(file.get_as_text())
	if result != OK:
		return result
	if not json.data is Dictionary:
		return ERR_INVALID_DATA

	var data: Dictionary = json.data as Dictionary
	var saved_coins: Variant = data.get("coins")
	var saved_level: Variant = data.get("current_level")
	var saved_upgrades: Variant = data.get("upgrades")
	var saved_highest_unlocked: Variant = data.get("highest_unlocked_level", 0)
	var saved_completed_levels: Variant = data.get("completed_levels", [])
	var saved_spell_charges: Variant = data.get("spell_charges", {})
	var saved_level_stars: Variant = data.get("level_stars", {})
	var saved_level_best_scores: Variant = data.get("level_best_scores", {})
	var saved_level_best_progress: Variant = data.get("level_best_progress", {})
	var saved_settings: Variant = data.get("settings", {})
	var saved_career_stats: Variant = data.get("career_stats", DEFAULT_CAREER_STATS)
	var saved_unlocked_achievements: Variant = data.get("unlocked_achievements", [])
	var saved_claimed_achievements: Variant = data.get("claimed_achievements", [])
	var saved_unlocked_ships: Variant = data.get("unlocked_ships", ["starter"])
	var saved_equipped_ship_id: Variant = data.get("equipped_ship_id", "starter")
	var saved_jackpot_pity: Variant = data.get("jackpot_pity", 0)
	var saved_endless_best_wave: Variant = data.get("endless_best_wave", 0)
	var saved_endless_best_sector: Variant = data.get("endless_best_sector", 0)
	var saved_endless_best_score: Variant = data.get("endless_best_score", 0)
	if not _is_saved_integer(saved_coins, 0) or not _is_saved_integer(saved_level, 1):
		return ERR_INVALID_DATA
	if not saved_upgrades is Dictionary or not _is_saved_integer(saved_highest_unlocked, 0) or not saved_completed_levels is Array:
		return ERR_INVALID_DATA
	if not saved_spell_charges is Dictionary:
		return ERR_INVALID_DATA
	if not saved_level_stars is Dictionary or not saved_level_best_scores is Dictionary or not saved_level_best_progress is Dictionary or not saved_settings is Dictionary:
		return ERR_INVALID_DATA
	if not saved_career_stats is Dictionary or not saved_unlocked_achievements is Array or not saved_claimed_achievements is Array or not saved_unlocked_ships is Array or not saved_equipped_ship_id is String:
		return ERR_INVALID_DATA

	var next_current_level: int = clampi(int(saved_level), STARTING_LEVEL, LEVELS.size())
	var next_highest_unlocked: int = clampi(maxi(int(saved_highest_unlocked), next_current_level - STARTING_LEVEL), 0, LEVELS.size() - 1)
	var next_completed_levels: Array[int] = []
	for entry: Variant in saved_completed_levels as Array:
		if not _is_saved_integer(entry, 0) or int(entry) >= LEVELS.size():
			return ERR_INVALID_DATA
		var completed_index: int = int(entry)
		if not next_completed_levels.has(completed_index):
			next_completed_levels.append(completed_index)
	next_completed_levels.sort()

	var next_spell_charges: Dictionary = {}
	var raw_spell_charges: Dictionary = saved_spell_charges as Dictionary
	var raw_upgrades_dict: Dictionary = saved_upgrades as Dictionary
	var raw_mastery_val: Variant = raw_upgrades_dict.get(SPELL_MASTERY_UPGRADE.id, 0)
	var loaded_mastery_lvl: int = int(raw_mastery_val) if _is_saved_integer(raw_mastery_val, 0) else 0
	var mastery_charge_bonus: int = 2 if loaded_mastery_lvl >= 5 else (1 if loaded_mastery_lvl >= 3 else 0)
	for spell_data: SpellData in SPELL_DEFINITIONS:
		var raw_count: Variant = raw_spell_charges.get(spell_data.spell_id, 0)
		if not _is_saved_integer(raw_count, 0):
			return ERR_INVALID_DATA
		var clamped_count: int = clampi(int(raw_count), 0, spell_data.max_charges + mastery_charge_bonus)
		if clamped_count > 0:
			next_spell_charges[spell_data.spell_id] = clamped_count

	var next_equipped_spells: Array[String] = []
	var saved_equipped_raw: Variant = data.get("equipped_spells", null)
	if saved_equipped_raw is Array:
		for entry: Variant in saved_equipped_raw as Array:
			if next_equipped_spells.size() >= MAX_EQUIPPED_SPELLS:
				break
			var sid: String = str(entry) if entry is String else ""
			if sid.is_empty():
				next_equipped_spells.append("")
			elif get_spell_data(sid) != null and not next_equipped_spells.has(sid):
				next_equipped_spells.append(sid)
		while next_equipped_spells.size() < MAX_EQUIPPED_SPELLS:
			next_equipped_spells.append("")
	else:
		for fallback_id: String in ["nova_bomb", "emp_zap", "orbital_wingman"]:
			var sdata: SpellData = get_spell_data(fallback_id)
			var has_stock: bool = int(next_spell_charges.get(fallback_id, 0)) > 0
			var cleared_req: bool = sdata != null and (sdata.required_level_clear <= 0 or next_completed_levels.has(sdata.required_level_clear - 1))
			if has_stock or cleared_req:
				next_equipped_spells.append(fallback_id)
		while next_equipped_spells.size() < MAX_EQUIPPED_SPELLS:
			next_equipped_spells.append("")

	var next_level_stars: Dictionary = {}
	var raw_level_stars: Dictionary = saved_level_stars as Dictionary
	for index: int in range(LEVELS.size()):
		var key: String = str(index)
		var raw_stars: Variant = raw_level_stars.get(key, 1 if next_completed_levels.has(index) else 0)
		if not _is_saved_integer(raw_stars, 0):
			return ERR_INVALID_DATA
		var clamped_stars: int = clampi(int(raw_stars), 0, 3)
		if clamped_stars > 0:
			next_level_stars[key] = clamped_stars

	var next_level_best_scores: Dictionary = {}
	var raw_level_best_scores: Dictionary = saved_level_best_scores as Dictionary
	for index: int in range(LEVELS.size()):
		var key: String = str(index)
		var raw_score: Variant = raw_level_best_scores.get(key, 0)
		if not _is_saved_integer(raw_score, 0):
			return ERR_INVALID_DATA
		var clamped_score: int = int(raw_score)
		if clamped_score > 0:
			next_level_best_scores[key] = clamped_score

	var next_level_best_progress: Dictionary = {}
	var raw_level_best_progress: Dictionary = saved_level_best_progress as Dictionary
	for index: int in range(LEVELS.size()):
		var key: String = str(index)
		var raw_progress: Variant = raw_level_best_progress.get(key, 1.0 if next_completed_levels.has(index) else 0.0)
		if (not raw_progress is int and not raw_progress is float) or float(raw_progress) < 0.0 or float(raw_progress) > 1.0:
			return ERR_INVALID_DATA
		var valid_progress: float = float(raw_progress)
		if valid_progress > 0.0:
			next_level_best_progress[key] = valid_progress

	var raw_settings: Dictionary = saved_settings as Dictionary
	var loaded_hard: bool = raw_settings.get("hard_mode", DEFAULT_HARD_MODE) if raw_settings.get("hard_mode", DEFAULT_HARD_MODE) is bool else DEFAULT_HARD_MODE
	var loaded_difficulty: int = Difficulty.HARD if loaded_hard else DEFAULT_DIFFICULTY
	if raw_settings.has("difficulty"):
		var raw_diff: Variant = raw_settings.get("difficulty")
		if _is_saved_integer(raw_diff, Difficulty.EASY) and int(raw_diff) <= Difficulty.HARD:
			loaded_difficulty = int(raw_diff)
	var next_settings: Dictionary = {
		"bgm_volume": _loaded_setting_float(raw_settings, "bgm_volume", DEFAULT_BGM_VOLUME, 0.0, 1.0),
		"sfx_volume": _loaded_setting_float(raw_settings, "sfx_volume", DEFAULT_SFX_VOLUME, 0.0, 1.0),
		"haptics_enabled": raw_settings.get("haptics_enabled", DEFAULT_HAPTICS_ENABLED) if raw_settings.get("haptics_enabled", DEFAULT_HAPTICS_ENABLED) is bool else DEFAULT_HAPTICS_ENABLED,
		"screen_shake_enabled": raw_settings.get("screen_shake_enabled", DEFAULT_SCREEN_SHAKE_ENABLED) if raw_settings.get("screen_shake_enabled", DEFAULT_SCREEN_SHAKE_ENABLED) is bool else DEFAULT_SCREEN_SHAKE_ENABLED,
		"difficulty": loaded_difficulty,
		"hard_mode": loaded_difficulty == Difficulty.HARD,
		"drag_sensitivity": _loaded_setting_float(raw_settings, "drag_sensitivity", DEFAULT_DRAG_SENSITIVITY, MIN_DRAG_SENSITIVITY, MAX_DRAG_SENSITIVITY),
		"tutorial_seen": raw_settings.get("tutorial_seen", false) if raw_settings.get("tutorial_seen", false) is bool else false,
	}
	var next_career_stats: Dictionary = DEFAULT_CAREER_STATS.duplicate()
	var raw_career_stats: Dictionary = saved_career_stats as Dictionary
	for stat_id: String in DEFAULT_CAREER_STATS:
		var raw_stat: Variant = raw_career_stats.get(stat_id, 0)
		if not _is_saved_integer(raw_stat, 0):
			return ERR_INVALID_DATA
		next_career_stats[stat_id] = int(raw_stat)
	var next_unlocked_achievements: Array[String] = []
	for entry: Variant in saved_unlocked_achievements as Array:
		if not entry is String:
			return ERR_INVALID_DATA
		var achievement_id: String = str(entry)
		if _get_achievement_definition(achievement_id) != null and not next_unlocked_achievements.has(achievement_id):
			next_unlocked_achievements.append(achievement_id)
	var next_claimed_achievements: Array[String] = []
	for entry: Variant in saved_claimed_achievements as Array:
		if not entry is String:
			return ERR_INVALID_DATA
		var achievement_id: String = str(entry)
		if next_unlocked_achievements.has(achievement_id) and not next_claimed_achievements.has(achievement_id):
			next_claimed_achievements.append(achievement_id)
	var next_unlocked_ships: Array[String] = ["starter"]
	for entry: Variant in saved_unlocked_ships as Array:
		if not entry is String:
			return ERR_INVALID_DATA
		var ship_id: String = str(entry)
		if get_ship_data(ship_id) != null and not next_unlocked_ships.has(ship_id):
			next_unlocked_ships.append(ship_id)
	var next_equipped_ship_id: String = str(saved_equipped_ship_id)
	if not next_unlocked_ships.has(next_equipped_ship_id):
		next_equipped_ship_id = "starter"

	current_level = next_current_level
	highest_unlocked_level = next_highest_unlocked
	completed_levels = next_completed_levels
	upgrades = saved_upgrades as Dictionary
	spell_charges = next_spell_charges
	equipped_spells = next_equipped_spells
	level_stars = next_level_stars
	level_best_scores = next_level_best_scores
	level_best_progress = next_level_best_progress
	settings = next_settings
	career_stats = next_career_stats
	unlocked_achievements = next_unlocked_achievements
	claimed_achievements = next_claimed_achievements
	unlocked_ships = next_unlocked_ships
	equipped_ship_id = next_equipped_ship_id
	jackpot_pity = clampi(int(saved_jackpot_pity), 0, JACKPOT_PITY_LIMIT) if _is_saved_integer(saved_jackpot_pity, 0) else 0
	endless_best_wave = int(saved_endless_best_wave) if _is_saved_integer(saved_endless_best_wave, 0) else 0
	endless_best_sector = int(saved_endless_best_sector) if _is_saved_integer(saved_endless_best_sector, 0) else 0
	endless_best_score = int(saved_endless_best_score) if _is_saved_integer(saved_endless_best_score, 0) else 0
	for spell_data: SpellData in SPELL_DEFINITIONS:
		EventBus.spell_charges_changed.emit(spell_data.spell_id, get_spell_charges(spell_data.spell_id))
	EventBus.equipped_spells_changed.emit(equipped_spells.duplicate())
	coins = int(saved_coins)
	_evaluate_achievements(false)
	return OK


func _is_saved_integer(value: Variant, minimum: int) -> bool:
	if value is int:
		return int(value) >= minimum
	if value is float:
		var number: float = float(value)
		return number >= float(minimum) and number < INT64_EXCLUSIVE_MAX and floorf(number) == number
	return false


func _loaded_setting_float(source: Dictionary, key: String, default_value: float, minimum: float, maximum: float) -> float:
	var value: Variant = source.get(key, default_value)
	if not value is int and not value is float:
		return default_value
	return clampf(float(value), minimum, maximum)


func _on_level_completed(level_number: int) -> void:
	if level_number != current_level:
		return
	var result: Error = advance_level()
	if result != OK:
		push_warning("Could not save %s (%s)." % [SAVE_PATH, error_string(result)])
	else:
		_evaluate_achievements()
		var save_result: Error = save_game()
		if save_result != OK:
			push_warning("Could not save %s (%s)." % [SAVE_PATH, error_string(save_result)])


func _get_achievement_definition(achievement_id: String) -> AchievementData:
	for data: AchievementData in ACHIEVEMENT_DEFINITIONS:
		if data.id == achievement_id:
			return data
	return null


func _evaluate_achievements(emit_unlock_events: bool = true) -> void:
	for data: AchievementData in ACHIEVEMENT_DEFINITIONS:
		if unlocked_achievements.has(data.id) or get_achievement_progress(data) < data.target_value:
			continue
		unlocked_achievements.append(data.id)
		if emit_unlock_events:
			EventBus.achievement_unlocked.emit(data)


func _increment_career_stat(stat_id: String, amount: int = 1) -> void:
	career_stats[stat_id] = _get_career_stat(stat_id) + amount


func _on_enemy_killed(enemy_data: EnemyData, _world_position: Vector2) -> void:
	if enemy_data is BossData:
		var boss_data: BossData = enemy_data as BossData
		match boss_data.boss_archetype:
			BossData.BossArchetype.CRUISER:
				_increment_career_stat("boss_1_defeated")
			BossData.BossArchetype.CARRIER:
				_increment_career_stat("boss_2_defeated")
			BossData.BossArchetype.DREADNOUGHT:
				_increment_career_stat("boss_3_defeated")
			BossData.BossArchetype.SOVEREIGN:
				_increment_career_stat("boss_4_defeated")
			BossData.BossArchetype.FORGE_OVERLORD:
				_increment_career_stat("boss_5_defeated")
			BossData.BossArchetype.ASTRAL_EMPRESS:
				_increment_career_stat("boss_6_defeated")
			BossData.BossArchetype.TEMPEST_MATRIARCH:
				_increment_career_stat("boss_seven_defeated")
			BossData.BossArchetype.OBSIDIAN_TITAN:
				_increment_career_stat("boss_eight_defeated")
	_evaluate_achievements()


func _on_meteor_destroyed(_world_position: Vector2, _tint: Color) -> void:
	if Engine.get_physics_frames() == _last_player_hit_frame:
		return
	_increment_career_stat("meteors_destroyed")
	_evaluate_achievements()


func _on_mine_popped(_world_position: Vector2, _tint: Color) -> void:
	_increment_career_stat("mines_destroyed")
	_evaluate_achievements()


func _on_spell_cast(_spell_id: String) -> void:
	_increment_career_stat("spells_cast")
	_evaluate_achievements()


func _on_score_changed(_score: int, combo: int, _multiplier: int) -> void:
	if combo > _get_career_stat("best_combo"):
		career_stats["best_combo"] = combo
		_evaluate_achievements()


func _on_run_summary_ready(summary: Dictionary) -> void:
	var won_value: Variant = summary.get("won", false)
	var damage_value: Variant = summary.get("damage_taken", 0)
	var max_combo_value: Variant = summary.get("max_combo", 0)
	if won_value is bool and bool(won_value) and _is_saved_integer(damage_value, 0) and int(damage_value) == 0:
		_increment_career_stat("zero_damage_clears")
	if won_value is bool and bool(won_value) and is_hard_mode():
		_increment_career_stat("hard_mode_clears")
	if _is_saved_integer(max_combo_value, 0):
		career_stats["best_combo"] = maxi(_get_career_stat("best_combo"), int(max_combo_value))
	_evaluate_achievements()
	var result: Error = save_game()
	if result != OK:
		push_warning("Could not save %s (%s)." % [SAVE_PATH, error_string(result)])


func _on_player_hit(_damage: float) -> void:
	_last_player_hit_frame = Engine.get_physics_frames()


func _on_player_died() -> void:
	var result: Error = save_game()
	if result != OK:
		push_warning("Could not save %s (%s)." % [SAVE_PATH, error_string(result)])
