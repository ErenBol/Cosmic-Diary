extends CanvasLayer

const DOUBLE_ATTACK: StringName = &"double_attack"
const TIME_SLOW: StringName = &"time_slow"
const TENTHS_PER_SECOND: float = 10.0

var _wave_count: int = 0
var _double_attack_remaining: float = 0.0
var _time_slow_remaining: float = 0.0
var _weapon_remaining: float = 0.0

@onready var _health_label: Label = $TopBar/Readouts/Health
@onready var _coin_label: Label = $TopBar/Readouts/Coins
@onready var _wave_label: Label = $TopBar/TopRight/Wave
@onready var _status: HBoxContainer = $CombatStatus
@onready var _shield_label: Label = $CombatStatus/Shield
@onready var _weapon_display: HBoxContainer = $CombatStatus/Weapon
@onready var _weapon_swatch: ColorRect = $CombatStatus/Weapon/Swatch
@onready var _weapon_name_label: Label = $CombatStatus/Weapon/WeaponName
@onready var _weapon_countdown: Label = $CombatStatus/Weapon/Countdown
@onready var _double_attack_label: Label = $CombatStatus/DoubleAttack
@onready var _time_slow_label: Label = $CombatStatus/TimeSlow
@onready var _boss_health: VBoxContainer = $BossHealth
@onready var _boss_name_label: Label = $BossHealth/BossName
@onready var _boss_health_bar: ProgressBar = $BossHealth/Bar
@onready var _overlay: ColorRect = $ResultOverlay
@onready var _result_label: Label = $ResultOverlay/Center/Message/Result
@onready var _restart_hint: Label = $ResultOverlay/Center/Message/Restart
@onready var _shop_button: Button = $ResultOverlay/Center/Message/OpenUpgradeShop
@onready var _mute_button: Button = $TopBar/TopRight/MuteButton


func _ready() -> void:
	set_process(false)
	EventBus.player_health_changed.connect(_on_health_changed)
	EventBus.coins_changed.connect(_on_coins_changed)
	EventBus.wave_started.connect(_on_wave_started)
	EventBus.wave_cleared.connect(_on_wave_cleared)
	EventBus.shield_changed.connect(_on_shield_changed)
	EventBus.weapon_changed.connect(_on_weapon_changed)
	EventBus.powerup_activated.connect(_on_powerup_activated)
	EventBus.boss_spawned.connect(_on_boss_spawned)
	EventBus.boss_hp_changed.connect(_on_boss_hp_changed)
	EventBus.boss_defeated.connect(_on_boss_defeated)
	EventBus.level_clear_sequence_finished.connect(_on_level_completed)
	EventBus.player_died.connect(_on_player_died)
	_shop_button.pressed.connect(_on_shop_pressed)
	_mute_button.pressed.connect(_on_mute_pressed)
	_refresh_mute_button()


func _process(delta: float) -> void:
	_double_attack_remaining = maxf(_double_attack_remaining - delta, 0.0)
	_time_slow_remaining = maxf(_time_slow_remaining - delta, 0.0)
	_weapon_remaining = maxf(_weapon_remaining - delta, 0.0)
	_refresh_timers()


func _on_health_changed(current_hp: int, max_hp: int) -> void:
	_health_label.text = "HP  %d / %d" % [current_hp, max_hp]


func _on_coins_changed(total: int) -> void:
	_coin_label.text = "COINS  %d" % total


func _on_wave_started(wave_number: int, wave_count: int) -> void:
	_wave_count = wave_count
	_wave_label.text = "WAVE  %d / %d" % [wave_number, _wave_count]


func _on_wave_cleared(wave_number: int) -> void:
	_wave_label.text = "WAVE  %d / %d CLEARED" % [wave_number, _wave_count]


func _on_shield_changed(active: bool) -> void:
	_shield_label.visible = active


func _on_weapon_changed(weapon_name: String, accent_color: Color, duration: float) -> void:
	if _overlay.visible:
		return
	_weapon_name_label.text = weapon_name
	_weapon_swatch.color = accent_color
	_weapon_remaining = duration
	_weapon_display.show()
	_refresh_timers()


func _on_powerup_activated(powerup_id: StringName, duration: float) -> void:
	if _overlay.visible:
		return
	match powerup_id:
		DOUBLE_ATTACK:
			_double_attack_remaining = duration
		TIME_SLOW:
			_time_slow_remaining = duration
		_:
			return
	_refresh_timers()


func _refresh_timers() -> void:
	_double_attack_label.visible = _double_attack_remaining > 0.0
	_time_slow_label.visible = _time_slow_remaining > 0.0
	_weapon_countdown.visible = _weapon_remaining > 0.0
	if _double_attack_label.visible:
		_double_attack_label.text = "DOUBLE ATTACK  %s" % _format_time(_double_attack_remaining)
	if _time_slow_label.visible:
		_time_slow_label.text = "TIME SLOW  %s" % _format_time(_time_slow_remaining)
	if _weapon_countdown.visible:
		_weapon_countdown.text = _format_time(_weapon_remaining)
	set_process(_double_attack_label.visible or _time_slow_label.visible or _weapon_countdown.visible)


func _format_time(seconds: float) -> String:
	return "%.1fs" % (ceilf(seconds * TENTHS_PER_SECOND) / TENTHS_PER_SECOND)


func _on_boss_spawned(boss_name: String, max_hp: float) -> void:
	if _overlay.visible:
		return
	_boss_name_label.text = boss_name.to_upper()
	_on_boss_hp_changed(max_hp, max_hp)
	_boss_health.show()


func _on_boss_hp_changed(current_hp: float, max_hp: float) -> void:
	_boss_health_bar.max_value = max_hp
	_boss_health_bar.set_value_no_signal(current_hp)


func _on_boss_defeated(_world_position: Vector2) -> void:
	_boss_health.hide()


func _on_level_completed(level_number: int) -> void:
	if GameState.is_final_level(level_number):
		_show_result("VICTORY", "Press R to Replay")
	else:
		_show_result("LEVEL COMPLETE", "Press R for the Next Level")


func _on_player_died() -> void:
	_show_result("GAME OVER", "Press R to Retry")


func _show_result(message: String, restart_hint: String) -> void:
	if _overlay.visible:
		return
	set_process(false)
	_status.hide()
	_boss_health.hide()
	_result_label.text = message
	_restart_hint.text = restart_hint
	_overlay.show()


func _on_shop_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	EventBus.upgrade_shop_requested.emit()


func _on_mute_pressed() -> void:
	AudioManager.toggle_mute()
	_refresh_mute_button()


func _refresh_mute_button() -> void:
	_mute_button.text = "Audio: Off" if AudioManager.is_muted else "Audio: On"
