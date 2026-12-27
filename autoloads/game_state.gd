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

var coins: int = STARTING_COINS:
	set(value):
		if coins != value:
			coins = value
			EventBus.coins_changed.emit(coins)

var current_level: int = STARTING_LEVEL
var upgrades: Dictionary = {}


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
	return LEVELS[current_level - STARTING_LEVEL]


func is_final_level(level_number: int) -> bool:
	return level_number == LEVELS.size()


func advance_level() -> Error:
	var next_level: int = STARTING_LEVEL if is_final_level(current_level) else current_level + 1
	var result: Error = _write_save(coins, next_level, upgrades)
	if result == OK:
		current_level = next_level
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
	if _write_save(next_coins, current_level, next_upgrades) != OK:
		return false

	upgrades = next_upgrades
	coins = next_coins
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
	return _write_save(coins, current_level, upgrades)


func reset_save() -> Error:
	var empty_upgrades: Dictionary = {}
	var result: Error = _write_save(STARTING_COINS, STARTING_LEVEL, empty_upgrades)
	if result != OK:
		return result

	current_level = STARTING_LEVEL
	upgrades = empty_upgrades
	if coins == STARTING_COINS:
		EventBus.coins_changed.emit(coins)
	else:
		coins = STARTING_COINS
	return OK


func _write_save(wallet: int, level_number: int, upgrade_levels: Dictionary) -> Error:
	var file: FileAccess = FileAccess.open(TEMP_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()

	var data: Dictionary = {
		"coins": wallet,
		"current_level": level_number,
		"upgrades": upgrade_levels,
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
	if not _is_saved_integer(saved_coins, 0) or not _is_saved_integer(saved_level, 1):
		return ERR_INVALID_DATA
	if not saved_upgrades is Dictionary:
		return ERR_INVALID_DATA

	current_level = clampi(int(saved_level), STARTING_LEVEL, LEVELS.size())
	upgrades = saved_upgrades as Dictionary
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
