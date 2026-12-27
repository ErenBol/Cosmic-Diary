extends CanvasLayer

var _wave_count: int = 0

@onready var _health_label: Label = $TopBar/Readouts/Health
@onready var _coin_label: Label = $TopBar/Readouts/Coins
@onready var _wave_label: Label = $TopBar/Readouts/Wave
@onready var _overlay: ColorRect = $ResultOverlay
@onready var _result_label: Label = $ResultOverlay/Center/Message/Result


func _ready() -> void:
	EventBus.player_health_changed.connect(_on_health_changed)
	EventBus.coins_changed.connect(_on_coins_changed)
	EventBus.wave_started.connect(_on_wave_started)
	EventBus.wave_cleared.connect(_on_wave_cleared)
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.player_died.connect(_on_player_died)


func _on_health_changed(current_hp: int, max_hp: int) -> void:
	_health_label.text = "HP  %d / %d" % [current_hp, max_hp]


func _on_coins_changed(total: int) -> void:
	_coin_label.text = "COINS  %d" % total


func _on_wave_started(wave_number: int, wave_count: int) -> void:
	_wave_count = wave_count
	_wave_label.text = "WAVE  %d / %d" % [wave_number, _wave_count]


func _on_wave_cleared(wave_number: int) -> void:
	_wave_label.text = "WAVE  %d / %d CLEARED" % [wave_number, _wave_count]


func _on_level_completed(_level_number: int) -> void:
	_show_result("LEVEL COMPLETE")


func _on_player_died() -> void:
	_show_result("GAME OVER")


func _show_result(message: String) -> void:
	_result_label.text = message
	_overlay.show()
