class_name GameHUD
extends CanvasLayer

const DOUBLE_ATTACK: StringName = &"double_attack"
const TIME_SLOW: StringName = &"time_slow"
const TENTHS_PER_SECOND: float = 10.0
const SPELL_EMPTY_ALPHA: float = 0.35
const SPELL_COOLDOWN_ALPHA: float = 0.65
const SPELL_PRIMARY_TEXT: Color = Color("#F8FAFC")
const SPELL_MUTED_TEXT: Color = Color("#94A3B8")
const TOP_BAR_HEIGHT: float = 56.0
const SPELL_BAR_WIDTH: float = 212.0
const SPELL_BAR_HEIGHT: float = 64.0
const MAX_HEART_ICONS: int = 8
const HEART_ICON_SIZE: Vector2 = Vector2(28.0, 28.0)

const HEART_FULL_TEXTURE: Texture2D = preload("res://assets/sprites/ui/heart_full.svg")
const HEART_EMPTY_TEXTURE: Texture2D = preload("res://assets/sprites/ui/heart_empty.svg")
const AUDIO_ON_TEXTURE: Texture2D = preload("res://assets/sprites/ui/icon_audio_on.svg")
const AUDIO_OFF_TEXTURE: Texture2D = preload("res://assets/sprites/ui/icon_audio_off.svg")

var _wave_count: int = 0
var _double_attack_remaining: float = 0.0
var _time_slow_remaining: float = 0.0
var _weapon_remaining: float = 0.0
var _banner_tween: Tween
var _run_active: bool = true
var _spell_cooldowns: Dictionary[String, float] = {}
var _spell_buttons: Dictionary[String, Button] = {}
var _heart_slots: Array[TextureRect] = []

@onready var _top_bar: PanelContainer = $TopBar
@onready var _hearts_container: HBoxContainer = $TopBar/Content/Left/Hearts
@onready var _health_numeric: Label = $TopBar/Content/Left/HealthNumeric
@onready var _coin_label: Label = $TopBar/Content/Center/Coins
@onready var _wave_label: Label = $TopBar/Content/Right/Wave
@onready var _status: HBoxContainer = $CombatStatus
@onready var _shield_label: Label = $CombatStatus/Shield
@onready var _double_attack_label: Label = $CombatStatus/DoubleAttack
@onready var _time_slow_label: Label = $CombatStatus/TimeSlow
@onready var _weapon_display: HBoxContainer = $CombatStatus/Weapon
@onready var _weapon_swatch: ColorRect = $CombatStatus/Weapon/Swatch
@onready var _weapon_name_label: Label = $CombatStatus/Weapon/WeaponName
@onready var _weapon_countdown: Label = $CombatStatus/Weapon/Countdown
@onready var _boss_health: VBoxContainer = $BossHealth
@onready var _boss_name_label: Label = $BossHealth/BossName
@onready var _boss_health_bar: ProgressBar = $BossHealth/Bar
@onready var _spell_bar: HBoxContainer = $SpellBar
@onready var _nova_button: Button = $SpellBar/NovaButton
@onready var _emp_button: Button = $SpellBar/EmpButton
@onready var _wingman_button: Button = $SpellBar/WingmanButton
@onready var _overlay: ColorRect = $ResultOverlay
@onready var _result_overlay: ColorRect = $ResultOverlay
@onready var _result_label: Label = $ResultOverlay/Center/Message/Result
@onready var _restart_hint: Label = $ResultOverlay/Center/Message/Restart
@onready var _shop_button: Button = $ResultOverlay/Center/Message/OpenUpgradeShop
@onready var _level_select_button: Button = $ResultOverlay/Center/Message/LevelSelect
@onready var _pause_button: Button = $TopBar/Content/Right/PauseButton
@onready var _mute_button: Button = $TopBar/Content/Right/MuteButton
@onready var _banner: Label = $Announcement
@onready var _pause_overlay: ColorRect = $PauseOverlay
@onready var _resume_button: Button = $PauseOverlay/Center/Panel/Buttons/Resume
@onready var _restart_button: Button = $PauseOverlay/Center/Panel/Buttons/Restart
@onready var _pause_level_select_button: Button = $PauseOverlay/Center/Panel/Buttons/LevelSelect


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
	EventBus.level_completed.connect(_on_level_clear_started)
	EventBus.level_clear_sequence_finished.connect(_on_level_completed)
	EventBus.player_died.connect(_on_player_died)
	EventBus.spell_charges_changed.connect(_on_spell_charges_changed)
	EventBus.spell_cast.connect(_on_spell_cast)
	_shop_button.pressed.connect(_on_shop_pressed)
	_level_select_button.pressed.connect(_on_level_select_pressed)
	_pause_button.pressed.connect(_on_pause_pressed)
	_mute_button.pressed.connect(_on_mute_pressed)
	_resume_button.pressed.connect(_on_resume_pressed)
	_restart_button.pressed.connect(_restart_level)
	_pause_level_select_button.pressed.connect(_on_level_select_pressed)
	_spell_buttons = {
		"nova_bomb": _nova_button,
		"emp_zap": _emp_button,
		"orbital_wingman": _wingman_button,
	}
	for spell_id: String in _spell_buttons:
		var button: Button = _spell_buttons[spell_id]
		button.pressed.connect(_try_cast_spell.bind(spell_id))
		_spell_cooldowns[spell_id] = 0.0
		_refresh_spell_button(spell_id)
	_refresh_mute_button()
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


func _apply_safe_area() -> void:
	var safe: Vector4 = UISafeArea.get_margins(get_viewport())
	_top_bar.offset_left = safe.x
	_top_bar.offset_top = safe.y
	_top_bar.offset_right = -safe.z
	_top_bar.offset_bottom = TOP_BAR_HEIGHT + safe.y

	_status.offset_left = 24.0 + safe.x
	_status.offset_top = TOP_BAR_HEIGHT + 6.0 + safe.y
	_status.offset_right = -24.0 - safe.z
	_status.offset_bottom = TOP_BAR_HEIGHT + 28.0 + safe.y

	_banner.offset_top = TOP_BAR_HEIGHT + 32.0 + safe.y
	_banner.offset_bottom = TOP_BAR_HEIGHT + 64.0 + safe.y

	_spell_bar.offset_right = -18.0 - safe.z
	_spell_bar.offset_left = -18.0 - SPELL_BAR_WIDTH - safe.z
	_spell_bar.offset_top = -(14.0 + SPELL_BAR_HEIGHT) - safe.w
	_spell_bar.offset_bottom = -14.0 - safe.w

	_boss_health.offset_top = -32.0 - safe.w
	_boss_health.offset_bottom = -5.0 - safe.w


func _unhandled_input(event: InputEvent) -> void:
	if not _run_active or get_tree().paused:
		return
	if event.is_action_pressed(&"spell_1"):
		_try_cast_spell("nova_bomb")
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"spell_2"):
		_try_cast_spell("emp_zap")
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"spell_3"):
		_try_cast_spell("orbital_wingman")
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_double_attack_remaining = maxf(_double_attack_remaining - delta, 0.0)
	_time_slow_remaining = maxf(_time_slow_remaining - delta, 0.0)
	_weapon_remaining = maxf(_weapon_remaining - delta, 0.0)
	for spell_id: String in _spell_cooldowns:
		var remaining: float = _spell_cooldowns[spell_id]
		if remaining > 0.0:
			_spell_cooldowns[spell_id] = maxf(remaining - delta, 0.0)
			_refresh_spell_button(spell_id)
	_refresh_timers()


func _on_health_changed(current_hp: int, max_hp: int) -> void:
	if max_hp > MAX_HEART_ICONS:
		_hearts_container.hide()
		_health_numeric.text = "HP  %d / %d" % [current_hp, max_hp]
		_health_numeric.show()
		return
	_health_numeric.hide()
	_hearts_container.show()
	_ensure_heart_slots(max_hp)
	for index: int in range(_heart_slots.size()):
		_heart_slots[index].texture = HEART_FULL_TEXTURE if index < current_hp else HEART_EMPTY_TEXTURE


func _ensure_heart_slots(count: int) -> void:
	var target_count: int = maxi(count, 0)
	if _heart_slots.size() == target_count:
		return
	for slot: TextureRect in _heart_slots:
		slot.queue_free()
	_heart_slots.clear()
	for _index: int in range(target_count):
		var heart: TextureRect = TextureRect.new()
		heart.custom_minimum_size = HEART_ICON_SIZE
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hearts_container.add_child(heart)
		_heart_slots.append(heart)


func _on_coins_changed(total: int) -> void:
	_coin_label.text = "COINS  %d" % total


func _on_wave_started(wave_number: int, wave_count: int) -> void:
	_wave_count = wave_count
	_wave_label.text = "W %d/%d" % [wave_number, _wave_count]
	if wave_number == wave_count and GameState.get_level_data().has_boss:
		_show_announcement("WARNING: BOSS INCOMING")


func _on_wave_cleared(wave_number: int) -> void:
	_wave_label.text = "W %d/%d" % [wave_number, _wave_count]
	_show_announcement("WAVE %d / %d CLEARED" % [wave_number, _wave_count])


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
	set_process(
		_double_attack_label.visible
		or _time_slow_label.visible
		or _weapon_countdown.visible
		or _has_active_spell_cooldown()
	)


func _format_time(seconds: float) -> String:
	return "%.1fs" % (ceilf(seconds * TENTHS_PER_SECOND) / TENTHS_PER_SECOND)


func _on_boss_spawned(boss_name: String, max_hp: float) -> void:
	if _overlay.visible:
		return
	var title: String = boss_name.strip_edges()
	_boss_name_label.text = title.to_upper() if not title.is_empty() else "MEGA UDDER-CRUISER"
	_on_boss_hp_changed(max_hp, max_hp)
	_boss_health.show()


func _on_boss_hp_changed(current_hp: float, max_hp: float) -> void:
	_boss_health_bar.max_value = max_hp
	_boss_health_bar.set_value_no_signal(current_hp)


func _on_boss_defeated(_world_position: Vector2) -> void:
	_boss_health.hide()


func _on_level_clear_started(_level_number: int) -> void:
	_run_active = false
	for spell_id: String in _spell_buttons:
		_refresh_spell_button(spell_id)


func _on_level_completed(level_number: int) -> void:
	if GameState.is_final_level(level_number):
		_show_result("VICTORY", "Press R to Replay")
	else:
		_show_result("LEVEL COMPLETE", "Press R for the Next Level")


func _on_player_died() -> void:
	_run_active = false
	_show_result("GAME OVER", "Press R to Retry")


func _show_result(message: String, restart_hint: String) -> void:
	if _overlay.visible:
		return
	set_process(false)
	_status.hide()
	_boss_health.hide()
	_spell_bar.hide()
	_result_label.text = message
	_restart_hint.text = restart_hint
	_overlay.show()


func _try_cast_spell(spell_id: String) -> void:
	if not _run_active or get_tree().paused:
		return
	if _spell_cooldowns.get(spell_id, 0.0) > 0.0:
		return
	if not GameState.consume_spell(spell_id):
		return


func _on_spell_charges_changed(spell_id: String, _count: int) -> void:
	_refresh_spell_button(spell_id)


func _on_spell_cast(spell_id: String) -> void:
	var data: SpellData = GameState.get_spell_data(spell_id)
	if data == null:
		return
	_spell_cooldowns[spell_id] = data.cooldown
	_refresh_spell_button(spell_id)
	_refresh_timers()


func _has_active_spell_cooldown() -> bool:
	for spell_id: String in _spell_cooldowns:
		if _spell_cooldowns[spell_id] > 0.0:
			return true
	return false


func _refresh_spell_button(spell_id: String) -> void:
	var button: Button = _spell_buttons.get(spell_id)
	if button == null:
		return
	var data: SpellData = GameState.get_spell_data(spell_id)
	var count: int = GameState.get_spell_charges(spell_id)
	var cooldown_left: float = _spell_cooldowns.get(spell_id, 0.0)
	var on_cooldown: bool = cooldown_left > 0.0

	var icon: TextureRect = button.get_node("Icon") as TextureRect
	var cooldown_overlay: ColorRect = button.get_node("CooldownOverlay") as ColorRect
	var cooldown_label: Label = button.get_node("CooldownLabel") as Label
	var count_label: Label = button.get_node("Badge/Count") as Label

	button.disabled = (not _run_active) or count <= 0 or on_cooldown
	count_label.text = str(count)
	count_label.add_theme_color_override("font_color", SPELL_PRIMARY_TEXT if count > 0 else SPELL_MUTED_TEXT)
	if count <= 0:
		icon.modulate = Color(1.0, 1.0, 1.0, SPELL_EMPTY_ALPHA)
	elif on_cooldown:
		icon.modulate = Color(1.0, 1.0, 1.0, SPELL_COOLDOWN_ALPHA)
	else:
		icon.modulate = Color.WHITE

	cooldown_overlay.visible = on_cooldown
	cooldown_label.visible = on_cooldown
	if on_cooldown and data != null and data.cooldown > 0.0:
		var fraction: float = clampf(cooldown_left / data.cooldown, 0.0, 1.0)
		cooldown_overlay.anchor_top = 1.0 - fraction
		cooldown_label.text = "%.1f" % (ceilf(cooldown_left * TENTHS_PER_SECOND) / TENTHS_PER_SECOND)


func _on_shop_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	EventBus.upgrade_shop_requested.emit()


func _on_level_select_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	EventBus.level_select_requested.emit()


func _on_mute_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	AudioManager.toggle_mute()
	_refresh_mute_button()


func _refresh_mute_button() -> void:
	_mute_button.icon = AUDIO_OFF_TEXTURE if AudioManager.is_muted else AUDIO_ON_TEXTURE
	_mute_button.tooltip_text = "Audio: Off" if AudioManager.is_muted else "Audio: On"


func toggle_pause() -> void:
	if _result_overlay.visible:
		return
	if _pause_overlay.visible:
		_resume_game()
		return
	_pause_overlay.show()
	get_tree().paused = true


func _on_pause_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	toggle_pause()


func _on_resume_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_resume_game()


func _resume_game() -> void:
	_pause_overlay.hide()
	get_tree().paused = false


func _restart_level() -> void:
	AudioManager.play_sfx("ui_click")
	get_tree().paused = false
	var result: Error = get_tree().reload_current_scene()
	if result != OK:
		push_error("Could not restart the current level (%s)." % error_string(result))


func _show_announcement(message: String) -> void:
	if _banner_tween != null:
		_banner_tween.kill()
	_banner.text = message
	_banner.modulate.a = 1.0
	_banner.show()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(1.05)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.25)
	_banner_tween.tween_callback(_banner.hide)
