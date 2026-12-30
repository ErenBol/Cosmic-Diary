class_name GameHUD
extends CanvasLayer

const DOUBLE_ATTACK: StringName = &"double_attack"
const TIME_SLOW: StringName = &"time_slow"
const SHIELD_BUFF: StringName = &"shield"
const TENTHS_PER_SECOND: float = 10.0
const SPELL_EMPTY_ALPHA: float = 0.35
const SPELL_COOLDOWN_ALPHA: float = 0.65
const SPELL_PRIMARY_TEXT: Color = Color("#F8FAFC")
const SPELL_MUTED_TEXT: Color = Color("#94A3B8")
const UNEARNED_STAR_TINT: Color = Color(0.24, 0.28, 0.40, 0.65)
const COMBO_GOLD: Color = Color("#FFD166")
const COMBO_CORAL: Color = Color("#FF5C77")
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
var _shield_remaining: float = 0.0
var _double_attack_remaining: float = 0.0
var _time_slow_remaining: float = 0.0
var _weapon_remaining: float = 0.0
var _banner_tween: Tween
var _tutorial_tween: Tween
var _toast_tween: Tween
var _toast_queue: Array[AchievementData] = []
var _toast_showing: bool = false
var _run_active: bool = true
var _spell_cooldowns: Dictionary[String, float] = {}
var _spell_buttons: Dictionary[String, Button] = {}
var _heart_slots: Array[TextureRect] = []
var _last_summary: Dictionary = {}
var _combo_active: bool = false

@onready var _top_bar: PanelContainer = $TopBar
@onready var _hearts_container: HBoxContainer = $TopBar/Content/Left/Hearts
@onready var _health_numeric: Label = $TopBar/Content/Left/HealthNumeric
@onready var _coin_label: Label = $TopBar/Content/Center/Stats/Coins
@onready var _score_label: Label = $TopBar/Content/Center/Stats/Score
@onready var _combo_box: VBoxContainer = $TopBar/Content/Center/Stats/ComboBox
@onready var _combo_label: Label = $TopBar/Content/Center/Stats/ComboBox/Combo
@onready var _combo_bar: ProgressBar = $TopBar/Content/Center/Stats/ComboBox/ComboBar
@onready var _hard_badge: PanelContainer = $TopBar/Content/Right/HardBadge
@onready var _hard_badge_label: Label = $TopBar/Content/Right/HardBadge/Label
@onready var _wave_label: Label = $TopBar/Content/Right/Wave
@onready var _status: HBoxContainer = $CombatStatus
@onready var _shield_label: Label = $CombatStatus/Shield
@onready var _double_attack_label: Label = $CombatStatus/DoubleAttack
@onready var _time_slow_label: Label = $CombatStatus/TimeSlow
@onready var _weapon_display: HBoxContainer = $CombatStatus/Weapon
@onready var _weapon_swatch: ColorRect = $CombatStatus/Weapon/Swatch
@onready var _weapon_name_label: Label = $CombatStatus/Weapon/WeaponName
@onready var _weapon_countdown: Label = $CombatStatus/Weapon/Countdown
@onready var _tutorial_hint: PanelContainer = $TutorialHint
@onready var _boss_health: VBoxContainer = $BossHealth
@onready var _boss_name_label: Label = $BossHealth/BossName
@onready var _boss_health_bar: ProgressBar = $BossHealth/Bar
@onready var _spell_bar: HBoxContainer = $SpellBar
@onready var _nova_button: Button = $SpellBar/NovaButton
@onready var _emp_button: Button = $SpellBar/EmpButton
@onready var _wingman_button: Button = $SpellBar/WingmanButton
@onready var _overlay: ColorRect = $ResultOverlay
@onready var _result_label: Label = $ResultOverlay/Center/Card/Margin/Message/Result
@onready var _result_stars_row: HBoxContainer = $ResultOverlay/Center/Card/Margin/Message/Stars
@onready var _result_star_1: TextureRect = $ResultOverlay/Center/Card/Margin/Message/Stars/Star1
@onready var _result_star_2: TextureRect = $ResultOverlay/Center/Card/Margin/Message/Stars/Star2
@onready var _result_star_3: TextureRect = $ResultOverlay/Center/Card/Margin/Message/Stars/Star3
@onready var _result_score: Label = $ResultOverlay/Center/Card/Margin/Message/Summary/Score
@onready var _result_best_badge: Label = $ResultOverlay/Center/Card/Margin/Message/Summary/BestBadge
@onready var _result_details: Label = $ResultOverlay/Center/Card/Margin/Message/Summary/Details
@onready var _progress_box: VBoxContainer = $ResultOverlay/Center/Card/Margin/Message/ProgressBox
@onready var _progress_title: Label = $ResultOverlay/Center/Card/Margin/Message/ProgressBox/Header/Title
@onready var _progress_new_best: Label = $ResultOverlay/Center/Card/Margin/Message/ProgressBox/Header/NewBestReach
@onready var _progress_bar: ProgressBar = $ResultOverlay/Center/Card/Margin/Message/ProgressBox/BarWrap/Bar
@onready var _progress_best_marker: ColorRect = $ResultOverlay/Center/Card/Margin/Message/ProgressBox/BarWrap/BestMarker
@onready var _progress_detail: Label = $ResultOverlay/Center/Card/Margin/Message/ProgressBox/Detail
@onready var _continue_run_button: Button = $ResultOverlay/Center/Card/Margin/Message/ContinueRun
@onready var _shop_button: Button = $ResultOverlay/Center/Card/Margin/Message/OpenUpgradeShop
@onready var _level_select_button: Button = $ResultOverlay/Center/Card/Margin/Message/LevelSelect
@onready var _pause_button: Button = $TopBar/Content/Right/PauseButton
@onready var _mute_button: Button = $TopBar/Content/Right/MuteButton
@onready var _banner: Label = $Announcement
@onready var _achievement_toast: PanelContainer = $AchievementToast
@onready var _toast_title: Label = $AchievementToast/Margin/Row/Text/Title
@onready var _toast_subtitle: Label = $AchievementToast/Margin/Row/Text/Subtitle
@onready var _pause_overlay: ColorRect = $PauseOverlay
@onready var _resume_button: Button = $PauseOverlay/Center/Panel/Margin/Layout/Buttons/Resume
@onready var _pause_settings_button: Button = $PauseOverlay/Center/Panel/Margin/Layout/Buttons/Settings
@onready var _restart_button: Button = $PauseOverlay/Center/Panel/Margin/Layout/Buttons/Restart
@onready var _pause_level_select_button: Button = $PauseOverlay/Center/Panel/Margin/Layout/Buttons/LevelSelect
@onready var _pause_mods_list: VBoxContainer = $PauseOverlay/Center/Panel/Margin/Layout/ActiveDairies/ModsList
@onready var _draft_overlay: DraftOverlay = $DraftOverlay
@onready var _settings_overlay: SettingsOverlay = $SettingsOverlay


func _ready() -> void:
	set_process(false)
	EventBus.player_health_changed.connect(_on_health_changed)
	EventBus.coins_changed.connect(_on_coins_changed)
	EventBus.score_changed.connect(_on_score_changed)
	EventBus.run_summary_ready.connect(_on_run_summary_ready)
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
	EventBus.achievement_unlocked.connect(_on_achievement_unlocked)
	EventBus.run_synergy_unlocked.connect(_on_run_synergy_unlocked)
	_continue_run_button.pressed.connect(_on_continue_run_pressed)
	_shop_button.pressed.connect(_on_shop_pressed)
	_level_select_button.pressed.connect(_on_level_select_pressed)
	_pause_button.pressed.connect(_on_pause_pressed)
	_mute_button.pressed.connect(_on_mute_pressed)
	_resume_button.pressed.connect(_on_resume_pressed)
	_pause_settings_button.pressed.connect(_on_pause_settings_pressed)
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
		AudioManager.bind_disabled_sfx(button)
		_spell_cooldowns[spell_id] = 0.0
		_refresh_spell_button(spell_id)
	_refresh_mute_button()
	_refresh_difficulty_badge()
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()
	_maybe_show_tutorial_hint()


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

	_achievement_toast.offset_top = TOP_BAR_HEIGHT + 8.0 + safe.y
	_achievement_toast.offset_bottom = TOP_BAR_HEIGHT + 66.0 + safe.y

	_spell_bar.offset_right = -18.0 - safe.z
	_spell_bar.offset_left = -18.0 - SPELL_BAR_WIDTH - safe.z
	_spell_bar.offset_top = -(14.0 + SPELL_BAR_HEIGHT) - safe.w
	_spell_bar.offset_bottom = -14.0 - safe.w

	_boss_health.offset_top = -32.0 - safe.w
	_boss_health.offset_bottom = -5.0 - safe.w

	_tutorial_hint.offset_top = -126.0 - safe.w
	_tutorial_hint.offset_bottom = -86.0 - safe.w


func _maybe_show_tutorial_hint() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if GameState.current_level != 1 or GameState.has_seen_tutorial():
		return
	GameState.mark_tutorial_seen()
	_tutorial_hint.modulate.a = 0.0
	_tutorial_hint.show()
	_tutorial_tween = create_tween()
	_tutorial_tween.tween_property(_tutorial_hint, "modulate:a", 1.0, 0.3)
	_tutorial_tween.tween_interval(3.6)
	_tutorial_tween.tween_property(_tutorial_hint, "modulate:a", 0.0, 0.4)
	_tutorial_tween.tween_callback(_tutorial_hint.hide)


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
	_shield_remaining = maxf(_shield_remaining - delta, 0.0)
	_double_attack_remaining = maxf(_double_attack_remaining - delta, 0.0)
	_time_slow_remaining = maxf(_time_slow_remaining - delta, 0.0)
	_weapon_remaining = maxf(_weapon_remaining - delta, 0.0)
	for spell_id: String in _spell_cooldowns:
		var remaining: float = _spell_cooldowns[spell_id]
		if remaining > 0.0:
			_spell_cooldowns[spell_id] = maxf(remaining - delta, 0.0)
			_refresh_spell_button(spell_id)
	if _combo_active:
		var tracker: ScoreTracker = get_tree().get_first_node_in_group(&"score_tracker") as ScoreTracker
		if tracker != null:
			_combo_bar.set_value_no_signal(tracker.get_combo_ratio())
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


func _on_score_changed(score: int, _combo: int, multiplier: int) -> void:
	_score_label.text = "SCORE  %d" % score
	_combo_active = multiplier > 1
	_combo_box.visible = _combo_active
	if _combo_active:
		var combo_color: Color = COMBO_CORAL if multiplier >= 4 else COMBO_GOLD
		_combo_label.text = "x%d" % multiplier
		_combo_label.add_theme_color_override("font_color", combo_color)
		var fill_style: StyleBoxFlat = _combo_bar.get_theme_stylebox("fill") as StyleBoxFlat
		if fill_style != null:
			fill_style.bg_color = combo_color
		var tracker: ScoreTracker = get_tree().get_first_node_in_group(&"score_tracker") as ScoreTracker
		_combo_bar.set_value_no_signal(tracker.get_combo_ratio() if tracker != null else 1.0)
	_refresh_timers()


func _on_run_summary_ready(summary: Dictionary) -> void:
	_last_summary = summary
	_apply_summary_to_card()


func _apply_summary_to_card() -> void:
	if _last_summary.is_empty():
		return
	var won: bool = bool(_last_summary.get("won", false))
	var score: int = int(_last_summary.get("score", 0))
	var is_new_best: bool = bool(_last_summary.get("is_new_best", false))
	var max_combo: int = int(_last_summary.get("max_combo", 0))
	var coins_earned: int = int(_last_summary.get("coins_earned", 0))
	var stars: int = int(_last_summary.get("stars", 0))
	var run_progress: float = clampf(float(_last_summary.get("run_progress", 0.0)), 0.0, 1.0)
	var previous_best_progress: float = clampf(float(_last_summary.get("previous_best_progress", 0.0)), 0.0, 1.0)
	var is_new_best_progress: bool = bool(_last_summary.get("is_new_best_progress", false))
	var progress_detail: String = str(_last_summary.get("progress_detail", ""))

	_result_stars_row.visible = won
	if won:
		var star_nodes: Array[TextureRect] = [_result_star_1, _result_star_2, _result_star_3]
		for index: int in range(star_nodes.size()):
			star_nodes[index].modulate = Color.WHITE if index < stars else UNEARNED_STAR_TINT

	_progress_box.visible = not won
	if not won:
		_progress_title.text = "SO CLOSE!" if run_progress >= 0.70 else "RUN PROGRESS"
		_progress_new_best.visible = is_new_best_progress and run_progress > 0.05
		_progress_bar.set_value_no_signal(run_progress)
		_progress_best_marker.visible = previous_best_progress > 0.01 and previous_best_progress < 0.995
		if _progress_best_marker.visible:
			_progress_best_marker.anchor_left = previous_best_progress
			_progress_best_marker.anchor_right = previous_best_progress
		_progress_detail.text = progress_detail

	_result_score.text = "SCORE  %d" % score
	_result_best_badge.visible = is_new_best and score > 0
	_result_details.text = "MAX COMBO  %d   •   COINS  +%d" % [max_combo, coins_earned]


func _on_wave_started(wave_number: int, wave_count: int) -> void:
	_wave_count = wave_count
	_wave_label.text = "W %d/%d" % [wave_number, _wave_count]
	if wave_number == wave_count and GameState.get_level_data().has_boss:
		_show_announcement("WARNING: BOSS INCOMING")


func _on_wave_cleared(wave_number: int) -> void:
	_boss_health.hide()
	_wave_label.text = "W %d/%d" % [wave_number, _wave_count]
	_show_announcement("WAVE %d / %d CLEARED" % [wave_number, _wave_count])


func _on_shield_changed(active: bool) -> void:
	_shield_label.visible = active
	if not active:
		_shield_remaining = 0.0
	_refresh_timers()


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
		SHIELD_BUFF:
			_shield_remaining = duration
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
	if _shield_label.visible:
		_shield_label.text = ("SHIELD ACTIVE  %s" % _format_time(_shield_remaining)) if _shield_remaining > 0.0 else "SHIELD ACTIVE"
	if _double_attack_label.visible:
		_double_attack_label.text = "DOUBLE ATTACK  %s" % _format_time(_double_attack_remaining)
	if _time_slow_label.visible:
		_time_slow_label.text = "TIME SLOW  %s" % _format_time(_time_slow_remaining)
	if _weapon_countdown.visible:
		_weapon_countdown.text = _format_time(_weapon_remaining)
	set_process(
		(_shield_label.visible and _shield_remaining > 0.0)
		or _double_attack_label.visible
		or _time_slow_label.visible
		or _weapon_countdown.visible
		or _has_active_spell_cooldown()
		or _combo_active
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
	if GameState.has_next_level(level_number):
		_continue_run_button.text = "Next Level"
		_show_result("LEVEL COMPLETE")
	else:
		_continue_run_button.text = "Replay Level"
		_show_result("SECTOR CLEARED")


func _on_player_died() -> void:
	_run_active = false
	_continue_run_button.text = "Retry Level"
	_show_result("GAME OVER")


func _show_result(message: String) -> void:
	if _overlay.visible:
		return
	set_process(false)
	_status.hide()
	_boss_health.hide()
	_spell_bar.hide()
	_tutorial_hint.hide()
	_result_label.text = message
	_apply_summary_to_card()
	_overlay.show()


func reset_for_run() -> void:
	_run_active = true
	_shield_remaining = 0.0
	_double_attack_remaining = 0.0
	_time_slow_remaining = 0.0
	_weapon_remaining = 0.0
	_combo_active = false
	_combo_box.hide()
	_last_summary.clear()
	for spell_id: String in _spell_cooldowns:
		_spell_cooldowns[spell_id] = 0.0
		_refresh_spell_button(spell_id)
	_overlay.hide()
	_progress_box.hide()
	_pause_overlay.hide()
	_settings_overlay.hide()
	_draft_overlay.reset_for_run()
	_boss_health.hide()
	if _banner_tween != null and _banner_tween.is_running():
		_banner_tween.kill()
	_banner.hide()
	if _toast_tween != null and _toast_tween.is_running():
		_toast_tween.kill()
	_toast_queue.clear()
	_toast_showing = false
	_achievement_toast.hide()
	if _tutorial_tween != null and _tutorial_tween.is_running():
		_tutorial_tween.kill()
	_tutorial_hint.hide()
	_status.show()
	_spell_bar.show()
	_refresh_difficulty_badge()
	_refresh_timers()


func _refresh_difficulty_badge() -> void:
	var difficulty: GameState.Difficulty = GameState.get_difficulty()
	if difficulty == GameState.Difficulty.NORMAL:
		_hard_badge.hide()
		return
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 2.0
	style.content_margin_bottom = 2.0
	if difficulty == GameState.Difficulty.EASY:
		style.bg_color = Color(0.08, 0.25, 0.20, 0.94)
		style.border_color = Color("#4ADE80")
		_hard_badge_label.text = "EASY"
		_hard_badge_label.add_theme_color_override("font_color", Color("#86EFAC"))
	else:
		style.bg_color = Color(0.32, 0.11, 0.18, 0.94)
		style.border_color = Color("#FF5C77")
		_hard_badge_label.text = "HARD"
		_hard_badge_label.add_theme_color_override("font_color", COMBO_GOLD)
	_hard_badge.add_theme_stylebox_override("panel", style)
	_hard_badge.show()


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


func _on_continue_run_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	EventBus.next_run_requested.emit()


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
	if _settings_overlay.visible:
		_settings_overlay.close_overlay()
		return
	if _overlay.visible or _draft_overlay.visible:
		return
	if _pause_overlay.visible:
		_resume_game()
		return
	_refresh_pause_dairies()
	_pause_overlay.show()
	get_tree().paused = true


func _refresh_pause_dairies() -> void:
	for child: Node in _pause_mods_list.get_children():
		child.queue_free()
	var manager: RunModManager = get_tree().get_first_node_in_group(&"run_mod_manager") as RunModManager
	var mods: Array[RunModData] = []
	if manager != null:
		mods = manager.get_active_mods()
	if mods.is_empty():
		var empty_panel: PanelContainer = _make_pause_card_panel(Color(0.231, 0.275, 0.459, 0.85), Color(0.086, 0.106, 0.192, 0.82))
		var empty_label: Label = Label.new()
		empty_label.text = "No Dairy Drafts equipped yet.\nClear Wave 2 to draft your first modifier!"
		empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_label.add_theme_font_size_override("font_size", 14)
		empty_label.add_theme_color_override("font_color", SPELL_MUTED_TEXT)
		empty_panel.add_child(empty_label)
		_pause_mods_list.add_child(empty_panel)
		return

	for mod_data: RunModData in mods:
		if mod_data == null:
			continue
		var card: PanelContainer = _make_pause_card_panel(mod_data.accent_color, Color(0.086, 0.106, 0.192, 0.92))
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var icon: TextureRect = TextureRect.new()
		icon.custom_minimum_size = Vector2(34.0, 34.0)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.texture = mod_data.icon_texture
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)

		var text_col: VBoxContainer = VBoxContainer.new()
		text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_col.add_theme_constant_override("separation", 2)
		row.add_child(text_col)

		var title_row: HBoxContainer = HBoxContainer.new()
		title_row.add_theme_constant_override("separation", 6)
		text_col.add_child(title_row)

		var name_label: Label = Label.new()
		name_label.text = mod_data.display_name
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_font_size_override("font_size", 15)
		name_label.add_theme_color_override("font_color", SPELL_PRIMARY_TEXT)
		title_row.add_child(name_label)

		var tag_label: Label = Label.new()
		tag_label.text = mod_data.get_tag_label()
		tag_label.add_theme_font_size_override("font_size", 11)
		tag_label.add_theme_color_override("font_color", mod_data.accent_color)
		title_row.add_child(tag_label)

		var desc_label: Label = Label.new()
		desc_label.text = mod_data.description
		desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_label.add_theme_font_size_override("font_size", 13)
		desc_label.add_theme_color_override("font_color", Color("#CBD5E1"))
		text_col.add_child(desc_label)
		_pause_mods_list.add_child(card)

	var synergy: Dictionary = manager.get_active_synergy_info() if manager != null else {}
	if not synergy.is_empty():
		var synergy_color: Color = synergy.get("color", COMBO_GOLD) as Color
		var syn_card: PanelContainer = _make_pause_card_panel(synergy_color, Color(synergy_color.r, synergy_color.g, synergy_color.b, 0.16))
		var syn_col: VBoxContainer = VBoxContainer.new()
		syn_col.add_theme_constant_override("separation", 2)
		syn_card.add_child(syn_col)

		var syn_title: Label = Label.new()
		syn_title.text = "SYNERGY: %s" % str(synergy.get("title", ""))
		syn_title.add_theme_font_size_override("font_size", 14)
		syn_title.add_theme_color_override("font_color", COMBO_GOLD)
		syn_col.add_child(syn_title)

		var syn_desc: Label = Label.new()
		syn_desc.text = str(synergy.get("description", ""))
		syn_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		syn_desc.add_theme_font_size_override("font_size", 13)
		syn_desc.add_theme_color_override("font_color", SPELL_PRIMARY_TEXT)
		syn_col.add_child(syn_desc)
		_pause_mods_list.add_child(syn_card)


func _make_pause_card_panel(border_color: Color, bg_color: Color) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _on_pause_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	toggle_pause()


func _on_pause_settings_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_settings_overlay.open()


func _on_resume_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_resume_game()


func _resume_game() -> void:
	_settings_overlay.hide()
	_pause_overlay.hide()
	get_tree().paused = false


func _restart_level() -> void:
	AudioManager.play_sfx("ui_click")
	_settings_overlay.hide()
	_pause_overlay.hide()
	EventBus.instant_retry_requested.emit()


func _on_run_synergy_unlocked(_synergy_id: String, title: String, _description: String, accent_color: Color) -> void:
	AudioManager.play_sfx("powerup", 0.04)
	_show_announcement(title, accent_color)


func _show_announcement(message: String, tint: Color = Color(0.92, 0.96, 1, 1)) -> void:
	if _banner_tween != null:
		_banner_tween.kill()
	_banner.add_theme_color_override("font_color", tint)
	_banner.text = message
	_banner.modulate.a = 1.0
	_banner.show()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(1.05)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.25)
	_banner_tween.tween_callback(_banner.hide)


func _on_achievement_unlocked(data: AchievementData) -> void:
	if data == null:
		return
	_toast_queue.append(data)
	if not _toast_showing:
		_show_next_toast()


func _show_next_toast() -> void:
	if _toast_queue.is_empty():
		_toast_showing = false
		_achievement_toast.hide()
		return
	_toast_showing = true
	var data: AchievementData = _toast_queue.pop_front()
	_toast_title.text = "MEDAL UNLOCKED!"
	_toast_subtitle.text = "%s  •  Claim in Hangar" % data.display_name
	_achievement_toast.modulate.a = 0.0
	_achievement_toast.show()
	AudioManager.play_sfx("powerup", 0.04)
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_achievement_toast, "modulate:a", 1.0, 0.2)
	_toast_tween.tween_interval(2.2)
	_toast_tween.tween_property(_achievement_toast, "modulate:a", 0.0, 0.3)
	_toast_tween.tween_callback(_show_next_toast)
