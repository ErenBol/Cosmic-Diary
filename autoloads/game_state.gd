extends Node

const SAVE_PATH: String = "user://save_data.json"
const TEMP_SAVE_PATH: String = SAVE_PATH + ".tmp"
const STARTING_COINS: int = 0
const STARTING_LEVEL: int = 1
const INT64_EXCLUSIVE_MAX: float = 9223372036854775808.0

var coins: int = STARTING_COINS:
	set(value):
		if coins != value:
			coins = value
			EventBus.coins_changed.emit(coins)

var current_level: int = STARTING_LEVEL
var upgrades: Dictionary = {}


func _ready() -> void:
	EventBus.level_completed.connect(_on_level_completed)
	if FileAccess.file_exists(SAVE_PATH):
		var result: Error = load_game()
		if result != OK:
			push_warning("Could not load %s (%s)." % [SAVE_PATH, error_string(result)])


func add_coins(value: int) -> void:
	coins += value


func save_game() -> Error:
	return _write_save({
		"coins": coins,
		"current_level": current_level,
		"upgrades": upgrades,
	})


func reset_save() -> Error:
	var empty_upgrades: Dictionary = {}
	var result: Error = _write_save({
		"coins": STARTING_COINS,
		"current_level": STARTING_LEVEL,
		"upgrades": empty_upgrades,
	})
	if result != OK:
		return result

	current_level = STARTING_LEVEL
	upgrades = empty_upgrades
	if coins == STARTING_COINS:
		EventBus.coins_changed.emit(coins)
	else:
		coins = STARTING_COINS
	return OK


func _write_save(data: Dictionary) -> Error:
	var file: FileAccess = FileAccess.open(TEMP_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()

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

	current_level = int(saved_level)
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
	current_level = maxi(current_level, level_number + 1)
	var result: Error = save_game()
	if result != OK:
		push_warning("Could not save %s (%s)." % [SAVE_PATH, error_string(result)])
