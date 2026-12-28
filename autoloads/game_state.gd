extends Node

const SAVE_PATH: String = "user://save_data.json"
const TEMP_SAVE_PATH: String = SAVE_PATH + ".tmp"
const STARTING_COINS: int = 0
const STARTING_LEVEL: int = 1
const INT64_EXCLUSIVE_MAX: float = 9223372036854775808.0
const LEVELS: Array[LevelData] = [
	preload("res://resources/levels/level_01.tres"),
	preload("res://resources/levels/level_02.tres"),
	preload("res://resources/levels/level_03.tres"),
	preload("res://resources/levels/level_04.tres"),
	preload("res://resources/levels/level_05.tres"),
	preload("res://resources/levels/level_06.tres"),
]
const MAX_HP_UPGRADE: UpgradeData = preload("res://resources/upgrades/max_hp.tres")
const FIREPOWER_UPGRADE: UpgradeData = preload("res://resources/upgrades/firepower.tres")
const FIRE_RATE_UPGRADE: UpgradeData = preload("res://resources/upgrades/fire_rate.tres")
const COIN_MAGNET_UPGRADE: UpgradeData = preload("res://resources/upgrades/coin_magnet.tres")
const POWERUP_DURATION_UPGRADE: UpgradeData = preload("res://resources/upgrades/powerup_duration.tres")
const UPGRADE_DEFINITIONS: Array[UpgradeData] = [
	MAX_HP_UPGRADE,
	FIREPOWER_UPGRADE,
	FIRE_RATE_UPGRADE,
	COIN_MAGNET_UPGRADE,
	POWERUP_DURATION_UPGRADE,
]
const NOVA_BOMB_SPELL: SpellData = preload("res://resources/spells/nova_bomb.tres")
const EMP_ZAP_SPELL: SpellData = preload("res://resources/spells/emp_zap.tres")
const ORBITAL_WINGMAN_SPELL: SpellData = preload("res://resources/spells/orbital_wingman.tres")
const SPELL_DEFINITIONS: Array[SpellData] = [
	NOVA_BOMB_SPELL,
	EMP_ZAP_SPELL,
	ORBITAL_WINGMAN_SPELL,
]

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

var current_level_index: int:
	get:
		return current_level - STARTING_LEVEL
	set(value):
		current_level = clampi(value + STARTING_LEVEL, STARTING_LEVEL, LEVELS.size())


func _ready() -> void:
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.player_died.connect(_on_player_died)
	if FileAccess.file_exists(SAVE_PATH):
		var result: Error = load_game()
		if result != OK:
			push_warning("Could not load %s (%s)." % [SAVE_PATH, error_string(result)])


func add_coins(value: int) -> void:
	coins += value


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
	var next_level: int = index + STARTING_LEVEL
	var result: Error = _write_save(coins, next_level, upgrades, highest_unlocked_level, completed_levels, spell_charges)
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


func is_final_level(level_number: int) -> bool:
	return level_number == LEVELS.size()


func advance_level() -> Error:
	var next_level: int = STARTING_LEVEL if is_final_level(current_level) else current_level + 1
	var finished_index: int = current_level_index
	var next_highest: int = maxi(highest_unlocked_level, mini(finished_index + 1, LEVELS.size() - 1))
	var next_completed: Array[int] = completed_levels.duplicate()
	if not next_completed.has(finished_index):
		next_completed.append(finished_index)
		next_completed.sort()
	var result: Error = _write_save(coins, next_level, upgrades, next_highest, next_completed, spell_charges)
	if result == OK:
		current_level = next_level
		highest_unlocked_level = next_highest
		completed_levels = next_completed
	return result


func get_upgrade_level(id: String) -> int:
	var saved_level: Variant = upgrades.get(id, 0)
	return int(saved_level) if _is_saved_integer(saved_level, 0) else 0


func get_upgrade_cost(data: UpgradeData) -> int:
	return data.base_cost + data.cost_step * mini(get_upgrade_level(data.id), data.max_level)


func purchase_upgrade(data: UpgradeData) -> bool:
	var upgrade_level: int = get_upgrade_level(data.id)
	var cost: int = get_upgrade_cost(data)
	if upgrade_level >= data.max_level or coins < cost:
		return false

	var next_coins: int = coins - cost
	var next_upgrades: Dictionary = upgrades.duplicate()
	next_upgrades[data.id] = upgrade_level + 1
	if _write_save(next_coins, current_level, next_upgrades, highest_unlocked_level, completed_levels, spell_charges) != OK:
		return false

	upgrades = next_upgrades
	coins = next_coins
	return true


func get_spell_data(spell_id: String) -> SpellData:
	for data: SpellData in SPELL_DEFINITIONS:
		if data.spell_id == spell_id:
			return data
	return null


func get_spell_charges(spell_id: String) -> int:
	var data: SpellData = get_spell_data(spell_id)
	if data == null:
		return 0
	var saved_count: Variant = spell_charges.get(spell_id, 0)
	var count: int = int(saved_count) if _is_saved_integer(saved_count, 0) else 0
	return clampi(count, 0, data.max_charges)


func add_spell_charge(spell_id: String, amount: int = 1) -> bool:
	var data: SpellData = get_spell_data(spell_id)
	if data == null or amount <= 0:
		return false
	var current_count: int = get_spell_charges(spell_id)
	if current_count >= data.max_charges:
		return false
	var next_count: int = mini(current_count + amount, data.max_charges)
	spell_charges[spell_id] = next_count
	EventBus.spell_charges_changed.emit(spell_id, next_count)
	return true


func buy_spell(data: SpellData) -> bool:
	if data == null:
		return false
	var current_count: int = get_spell_charges(data.spell_id)
	if current_count >= data.max_charges or coins < data.shop_cost:
		return false

	var next_coins: int = coins - data.shop_cost
	var next_charges: Dictionary = spell_charges.duplicate()
	var next_count: int = current_count + 1
	next_charges[data.spell_id] = next_count
	if _write_save(next_coins, current_level, upgrades, highest_unlocked_level, completed_levels, next_charges) != OK:
		return false

	spell_charges = next_charges
	coins = next_coins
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


func _upgrade_value(data: UpgradeData) -> float:
	return float(mini(get_upgrade_level(data.id), data.max_level)) * data.value_per_level


func save_game() -> Error:
	return _write_save(coins, current_level, upgrades, highest_unlocked_level, completed_levels, spell_charges)


func reset_save() -> Error:
	var empty_upgrades: Dictionary = {}
	var empty_completed_levels: Array[int] = []
	var empty_spell_charges: Dictionary = {}
	var result: Error = _write_save(STARTING_COINS, STARTING_LEVEL, empty_upgrades, 0, empty_completed_levels, empty_spell_charges)
	if result != OK:
		return result

	current_level = STARTING_LEVEL
	highest_unlocked_level = 0
	completed_levels.clear()
	upgrades = empty_upgrades
	spell_charges = empty_spell_charges
	for data: SpellData in SPELL_DEFINITIONS:
		EventBus.spell_charges_changed.emit(data.spell_id, 0)
	if coins == STARTING_COINS:
		EventBus.coins_changed.emit(coins)
	else:
		coins = STARTING_COINS
	return OK


func _write_save(
	wallet: int,
	level_number: int,
	upgrade_levels: Dictionary,
	unlocked_level: int,
	cleared_levels: Array[int],
	saved_spells: Dictionary,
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
	if not _is_saved_integer(saved_coins, 0) or not _is_saved_integer(saved_level, 1):
		return ERR_INVALID_DATA
	if not saved_upgrades is Dictionary or not _is_saved_integer(saved_highest_unlocked, 0) or not saved_completed_levels is Array:
		return ERR_INVALID_DATA
	if not saved_spell_charges is Dictionary:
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
	for spell_data: SpellData in SPELL_DEFINITIONS:
		var raw_count: Variant = raw_spell_charges.get(spell_data.spell_id, 0)
		if not _is_saved_integer(raw_count, 0):
			return ERR_INVALID_DATA
		var clamped_count: int = clampi(int(raw_count), 0, spell_data.max_charges)
		if clamped_count > 0:
			next_spell_charges[spell_data.spell_id] = clamped_count

	current_level = next_current_level
	highest_unlocked_level = next_highest_unlocked
	completed_levels = next_completed_levels
	upgrades = saved_upgrades as Dictionary
	spell_charges = next_spell_charges
	for spell_data: SpellData in SPELL_DEFINITIONS:
		EventBus.spell_charges_changed.emit(spell_data.spell_id, get_spell_charges(spell_data.spell_id))
	coins = int(saved_coins)
	return OK


func _is_saved_integer(value: Variant, minimum: int) -> bool:
	if value is int:
		return int(value) >= minimum
	if value is float:
		var number: float = float(value)
		return number >= float(minimum) and number < INT64_EXCLUSIVE_MAX and floorf(number) == number
	return false


func _on_level_completed(level_number: int) -> void:
	if level_number != current_level:
		return
	var result: Error = advance_level()
	if result != OK:
		push_warning("Could not save %s (%s)." % [SAVE_PATH, error_string(result)])


func _on_player_died() -> void:
	var result: Error = save_game()
	if result != OK:
		push_warning("Could not save %s (%s)." % [SAVE_PATH, error_string(result)])
