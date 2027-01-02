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
const COMBO_WARM: Color = Color("#FF9F1C")
const COMBO_CORAL: Color = Color("#FF5C77")
const TOP_BAR_HEIGHT: float = 56.0
const SPELL_BAR_WIDTH: float = 212.0
const SPELL_BAR_HEIGHT: float = 64.0
const ENERGY_PANEL_WIDTH: float = 124.0
const ENERGY_PANEL_HEIGHT: float = 80.0
const MAX_HEART_ICONS: int = 8
const HEART_ICON_SIZE: Vector2 = Vector2(28.0, 28.0)

const BOLD_FONT: FontFile = preload("res://assets/fonts/ChakraPetch-Bold.ttf")
const HEART_FULL_TEXTURE: Texture2D = preload("res://assets/sprites/ui/heart_full.svg")
const HEART_EMPTY_TEXTURE: Texture2D = preload("res://assets/sprites/ui/heart_empty.svg")
const AUDIO_ON_TEXTURE: Texture2D = preload("res://assets/sprites/ui/icon_audio_on.svg")
const AUDIO_OFF_TEXTURE: Texture2D = preload("res://assets/sprites/ui/icon_audio_off.svg")
const STAR_TEXTURE: Texture2D = preload("res://assets/sprites/ui/icon_star.svg")
const TUTORIAL_OPENING_DELAY: float = 0.35

var _wave_count: int = 0
var _shield_remaining: float = 0.0
var _overdrive_remaining: float = 0.0
var _double_attack_remaining: float = 0.0
var _time_slow_remaining: float = 0.0
var _weapon_remaining: float = 0.0
var _energy_current: float = 0.0
var _energy_max: float = 100.0
var _banner_tween: Tween
var _toast_tween: Tween
var _toast_queue: Array[AchievementData] = []
var _toast_showing: bool = false
var _run_active: bool = true
var _spell_cooldowns: Dictionary[String, float] = {}
var _spell_max_cooldowns: Dictionary[String, float] = {}
var _slot_buttons: Array[Button] = []
var _heart_slots: Array[TextureRect] = []
var _last_summary: Dictionary = {}
var _combo_active: bool = false
var _last_combo_mult: int = 1
var _displayed_score: int = 0
var _score_tween: Tween
var _result_tween: Tween
var _star_tweens: Array[Tween] = []
var _was_energy_ready: bool = false
var _boss_warning_strip: PanelContainer
var _boss_warning_tween: Tween
var _tutorial_overlay: TutorialOverlay
var _tutorial_run_serial: int = 0
var _tutorial_opening_shown: bool = false
var _tutorial_spell_shown: bool = false
var _tutorial_energy_shown: bool = false
var _active_tutorial_moment: StringName = &""
var _pending_tutorial_moments: Array[StringName] = []
var _last_spell_charges: Dictionary[String, int] = {}
var _finale_banner_label: Label
var _celebration_nodes: Array[Control] = []

@onready var _top_bar: PanelContainer = $TopBar
@onready var _hearts_container: HBoxContainer = $TopBar/Content/Left/Hearts
@onready var _health_numeric: Label = $TopBar/Content/Left/HealthNumeric
@onready var _coin_label: Label = $TopBar/Content/Center/Stats/CoinBox/Value
@onready var _pot_mult_label: Label = $TopBar/Content/Center/Stats/CoinBox/PotMult
@onready var _score_label: Label = $TopBar/Content/Center/Stats/Score
@onready var _combo_box: VBoxContainer = $TopBar/Content/Center/Stats/ComboBox
@onready var _combo_label: Label = $TopBar/Content/Center/Stats/ComboBox/Combo
@onready var _combo_bar: ProgressBar = $TopBar/Content/Center/Stats/ComboBox/ComboBar
@onready var _hard_badge: PanelContainer = $TopBar/Content/Right/HardBadge
@onready var _hard_badge_label: Label = $TopBar/Content/Right/HardBadge/Label
@onready var _wave_label: Label = $TopBar/Content/Right/Wave
@onready var _status: HBoxContainer = $CombatStatus
@onready var _shield_label: Label = $CombatStatus/Shield
@onready var _overdrive_label: Label = $CombatStatus/Overdrive
@onready var _double_attack_label: Label = $CombatStatus/DoubleAttack
@onready var _time_slow_label: Label = $CombatStatus/TimeSlow
@onready var _weapon_display: HBoxContainer = $CombatStatus/Weapon
@onready var _weapon_swatch: ColorRect = $CombatStatus/Weapon/Swatch
@onready var _weapon_name_label: Label = $CombatStatus/Weapon/WeaponName
@onready var _weapon_countdown: Label = $CombatStatus/Weapon/Countdown
@onready var _boss_health: VBoxContainer = $BossHealth
@onready var _boss_name_label: Label = $BossHealth/BossName
@onready var _boss_health_bar: ProgressBar = $BossHealth/Bar
@onready var _energy_panel: VBoxContainer = $EnergyPanel
@onready var _energy_bar: ProgressBar = $EnergyPanel/Bar
@onready var _repair_button: Button = $EnergyPanel/Buttons/RepairButton
@onready var _overdrive_button: Button = $EnergyPanel/Buttons/OverdriveButton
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
@onready var _result_combo_detail: Label = $ResultOverlay/Center/Card/Margin/Message/Summary/DetailsRow/ComboDetail
@onready var _result_coins_earned: Label = $ResultOverlay/Center/Card/Margin/Message/Summary/DetailsRow/CoinEarnedBox/Value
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
@onready var _pause_title_label: Label = $PauseOverlay/Center/Panel/Margin/Layout/Buttons/Title
@onready var _resume_button: Button = $PauseOverlay/Center/Panel/Margin/Layout/Buttons/Resume
@onready var _pause_settings_button: Button = $PauseOverlay/Center/Panel/Margin/Layout/Buttons/Settings
@onready var _pause_how_to_play_button: Button = $PauseOverlay/Center/Panel/Margin/Layout/Buttons/HowToPlay
@onready var _restart_button: Button = $PauseOverlay/Center/Panel/Margin/Layout/Buttons/Restart
@onready var _pause_level_select_button: Button = $PauseOverlay/Center/Panel/Margin/Layout/Buttons/LevelSelect
@onready var _pause_mods_list: VBoxContainer = $PauseOverlay/Center/Panel/Margin/Layout/ActiveDairies/ModsList
@onready var _draft_overlay: DraftOverlay = $DraftOverlay
@onready var _settings_overlay: SettingsOverlay = $SettingsOverlay
@onready var _how_to_play_overlay: HowToPlayOverlay = $HowToPlayOverlay
@onready var _endless_checkpoint_overlay: EndlessCheckpointOverlay = $EndlessCheckpointOverlay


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
	EventBus.equipped_spells_changed.connect(_on_equipped_spells_changed)
	EventBus.debug_state_changed.connect(_on_debug_state_changed)
	EventBus.achievement_unlocked.connect(_on_achievement_unlocked)
	EventBus.run_synergy_unlocked.connect(_on_run_synergy_unlocked)
	EventBus.energy_changed.connect(_on_energy_changed)
	EventBus.overdrive_activated.connect(_on_overdrive_activated)
	EventBus.overdrive_ended.connect(_on_overdrive_ended)
	EventBus.endless_pot_changed.connect(_on_endless_pot_changed)
	EventBus.endless_decision_made.connect(_on_endless_decision_made)
	_continue_run_button.pressed.connect(_on_continue_run_pressed)
	_shop_button.pressed.connect(_on_shop_pressed)
	_level_select_button.pressed.connect(_on_level_select_pressed)
	_pause_button.pressed.connect(_on_pause_pressed)
	_mute_button.pressed.connect(_on_mute_pressed)
	_resume_button.pressed.connect(_on_resume_pressed)
	_pause_settings_button.pressed.connect(_on_pause_settings_pressed)
	_pause_how_to_play_button.pressed.connect(_on_pause_how_to_play_pressed)
	_restart_button.pressed.connect(_restart_level)
	_pause_level_select_button.pressed.connect(_on_level_select_pressed)
	_slot_buttons = [_nova_button, _emp_button, _wingman_button]
	for slot_idx: int in range(_slot_buttons.size()):
		var button: Button = _slot_buttons[slot_idx]
		button.pressed.connect(_try_cast_spell_slot.bind(slot_idx))
		AudioManager.bind_disabled_sfx(button)
	for spell_data: SpellData in GameState.SPELL_DEFINITIONS:
		_spell_cooldowns[spell_data.spell_id] = 0.0
		_spell_max_cooldowns[spell_data.spell_id] = spell_data.cooldown
		_last_spell_charges[spell_data.spell_id] = GameState.get_spell_charges(spell_data.spell_id)
	_refresh_all_spell_slots()
	_repair_button.pressed.connect(_on_repair_pressed)
	_overdrive_button.pressed.connect(_on_overdrive_pressed)
	AudioManager.bind_disabled_sfx(_repair_button)
	AudioManager.bind_disabled_sfx(_overdrive_button)
	_refresh_energy_ui()
	_refresh_coin_display()
	_refresh_mute_button()
	_refresh_difficulty_badge()
	_apply_hud_visual_polish()
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()
	_schedule_opening_tutorial_if_needed()


func _apply_hud_visual_polish() -> void:
	# Lighter floating TopBar (keeps exact HP hearts intact without a heavy opaque top slab)
	_top_bar.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	for bold_label: Label in [_score_label, _combo_label, _wave_label, _boss_name_label, _banner, _coin_label]:
		bold_label.add_theme_font_override("font", BOLD_FONT)
		bold_label.add_theme_color_override("font_outline_color", UIStyle.INK)
		bold_label.add_theme_constant_override("outline_size", 5)

	UIStyle.style_display_label(_result_label, 40, UIStyle.CREAM, 8)
	UIStyle.style_display_label(_pause_title_label, 34, UIStyle.CREAM, 8)
	_achievement_toast.add_theme_stylebox_override("panel", UIStyle.make_card_box(Color(0.11, 0.14, 0.25, 0.96), UIStyle.GOLD))

	# Clear Space-Dairy button role hierarchy across HUD, Pause & Result overlays
	UIStyle.style_quiet(_pause_button)
	UIStyle.style_quiet(_mute_button)
	UIStyle.style_primary(_continue_run_button)
	UIStyle.style_secondary(_shop_button)
	UIStyle.style_quiet(_level_select_button)
	UIStyle.style_primary(_resume_button)
	UIStyle.style_quiet(_pause_settings_button)
	UIStyle.style_quiet(_pause_how_to_play_button)
	UIStyle.style_danger(_restart_button)
	UIStyle.style_quiet(_pause_level_select_button)
	for slot_btn: Button in _slot_buttons:
		UIStyle.attach_juicy(slot_btn)
	UIStyle.attach_juicy(_repair_button)
	UIStyle.attach_juicy(_overdrive_button)
	_build_boss_warning_strip()
	_build_tutorial_overlay()
	_build_finale_banner()


func _build_tutorial_overlay() -> void:
	if _tutorial_overlay != null:
		return
	_tutorial_overlay = TutorialOverlay.new()
	_tutorial_overlay.name = "TutorialOverlay"
	_tutorial_overlay.sequence_finished.connect(_on_tutorial_sequence_finished)
	add_child(_tutorial_overlay)
	move_child(_tutorial_overlay, _overlay.get_index())


func _build_finale_banner() -> void:
	if _finale_banner_label != null:
		return
	_finale_banner_label = Label.new()
	_finale_banner_label.visible = false
	_finale_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_finale_banner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_finale_banner_label.add_theme_font_override("font", BOLD_FONT)
	_finale_banner_label.add_theme_font_size_override("font_size", 14)
	_finale_banner_label.add_theme_color_override("font_color", UIStyle.TEAL)
	var msg_parent: Node = _result_label.get_parent()
	if msg_parent != null:
		msg_parent.add_child(_finale_banner_label)
		msg_parent.move_child(_finale_banner_label, _result_label.get_index() + 1)


func _build_boss_warning_strip() -> void:
	if _boss_warning_strip != null:
		return
	_boss_warning_strip = PanelContainer.new()
	_boss_warning_strip.visible = false
	_boss_warning_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_warning_strip.anchor_left = 0.0
	_boss_warning_strip.anchor_right = 1.0
	_boss_warning_strip.anchor_top = 0.22
	_boss_warning_strip.anchor_bottom = 0.22
	_boss_warning_strip.offset_top = -34.0
	_boss_warning_strip.offset_bottom = 34.0
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.30, 0.065, 0.125, 0.90)
	style.border_color = UIStyle.CORAL
	style.border_width_top = 4
	style.border_width_bottom = 4
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	_boss_warning_strip.add_theme_stylebox_override("panel", style)

	var label: Label = Label.new()
	label.name = "WarningText"
	label.text = "WARNING  •  BOSS APPROACHING"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIStyle.style_display_label(label, 30, UIStyle.CREAM, 7)
	_boss_warning_strip.add_child(label)
	add_child(_boss_warning_strip)


func _show_boss_warning() -> void:
	if _boss_warning_strip == null:
		_build_boss_warning_strip()
	if _boss_warning_tween != null and _boss_warning_tween.is_running():
		_boss_warning_tween.kill()
	_boss_warning_strip.modulate.a = 0.0
	_boss_warning_strip.show()
	_boss_warning_tween = create_tween()
	_boss_warning_tween.tween_property(_boss_warning_strip, "modulate:a", 1.0, 0.18)
	_boss_warning_tween.tween_property(_boss_warning_strip, "modulate:a", 0.55, 0.22)
	_boss_warning_tween.tween_property(_boss_warning_strip, "modulate:a", 1.0, 0.22)
	_boss_warning_tween.tween_property(_boss_warning_strip, "modulate:a", 0.55, 0.22)
	_boss_warning_tween.tween_property(_boss_warning_strip, "modulate:a", 1.0, 0.20)
	_boss_warning_tween.tween_interval(0.35)
	_boss_warning_tween.tween_property(_boss_warning_strip, "modulate:a", 0.0, 0.30)
	_boss_warning_tween.tween_callback(_boss_warning_strip.hide)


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

	_energy_panel.offset_left = 18.0 + safe.x
	_energy_panel.offset_right = 18.0 + ENERGY_PANEL_WIDTH + safe.x
	_energy_panel.offset_top = -(14.0 + ENERGY_PANEL_HEIGHT) - safe.w
	_energy_panel.offset_bottom = -14.0 - safe.w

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
		_try_cast_spell_slot(0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"spell_2"):
		_try_cast_spell_slot(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"spell_3"):
		_try_cast_spell_slot(2)
		get_viewport().set_input_as_handled()
	else:
		var key_event: InputEventKey = event as InputEventKey
		if key_event != null and key_event.pressed and not key_event.echo:
			if key_event.physical_keycode == KEY_Q:
				_on_repair_pressed()
				get_viewport().set_input_as_handled()
			elif key_event.physical_keycode == KEY_E:
				_on_overdrive_pressed()
				get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_shield_remaining = maxf(_shield_remaining - delta, 0.0)
	_overdrive_remaining = maxf(_overdrive_remaining - delta, 0.0)
	_double_attack_remaining = maxf(_double_attack_remaining - delta, 0.0)
	_time_slow_remaining = maxf(_time_slow_remaining - delta, 0.0)
	_weapon_remaining = maxf(_weapon_remaining - delta, 0.0)
	for spell_id: String in _spell_cooldowns:
		var remaining: float = _spell_cooldowns[spell_id]
		if remaining > 0.0:
			_spell_cooldowns[spell_id] = maxf(remaining - delta, 0.0)
			_refresh_spell_by_id(spell_id)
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
	if GameState.endless_mode_active:
		_refresh_coin_display()
		return
	_pot_mult_label.hide()
	var prev_text: String = _coin_label.text
	_coin_label.text = str(total)
	if prev_text != _coin_label.text and total > 0:
		UIStyle.pop_control(_coin_label, 1.24, 0.18)


func _on_endless_pot_changed(_unbanked: int, _mult: float, _sector: int) -> void:
	_refresh_coin_display()
	UIStyle.pop_control(_coin_label, 1.22, 0.18)


func _refresh_coin_display() -> void:
	if GameState.endless_mode_active:
		_coin_label.text = str(GameState.endless_unbanked_coins)
		_pot_mult_label.text = "x%.1f" % GameState.endless_pot_multiplier
		_pot_mult_label.show()
	else:
		_pot_mult_label.hide()
		_coin_label.text = str(GameState.coins)


func _on_score_changed(score: int, _combo: int, multiplier: int) -> void:
	_animate_hud_score(score)
	_combo_active = multiplier > 1
	_combo_box.visible = _combo_active
	if _combo_active:
		var combo_color: Color = COMBO_CORAL if multiplier >= 4 else COMBO_WARM
		_combo_label.text = "x%d" % multiplier
		_combo_label.add_theme_font_override("font", UIStyle.DISPLAY_FONT if multiplier >= 4 else BOLD_FONT)
		_combo_label.add_theme_color_override("font_color", combo_color)
		var fill_style: StyleBoxFlat = _combo_bar.get_theme_stylebox("fill") as StyleBoxFlat
		if fill_style != null:
			fill_style.bg_color = combo_color
		var tracker: ScoreTracker = get_tree().get_first_node_in_group(&"score_tracker") as ScoreTracker
		_combo_bar.set_value_no_signal(tracker.get_combo_ratio() if tracker != null else 1.0)
		if multiplier > _last_combo_mult:
			UIStyle.pop_control(_combo_box, 1.44 if multiplier >= 4 else 1.32, 0.24)
	_last_combo_mult = multiplier
	_refresh_timers()


func _animate_hud_score(target_score: int) -> void:
	if _score_tween != null and _score_tween.is_running():
		_score_tween.kill()
	if target_score <= _displayed_score or target_score - _displayed_score <= 10:
		_displayed_score = target_score
		_score_label.text = "SCORE  %d" % _displayed_score
		return
	var start_score: int = _displayed_score
	_score_tween = create_tween()
	_score_tween.tween_method(func(val: int) -> void:
		_displayed_score = val
		_score_label.text = "SCORE  %d" % val
	, start_score, target_score, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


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

	var is_endless: bool = bool(_last_summary.get("endless", false))
	_result_stars_row.visible = won and not is_endless
	if won and not is_endless:
		var star_nodes: Array[TextureRect] = [_result_star_1, _result_star_2, _result_star_3]
		for index: int in range(star_nodes.size()):
			star_nodes[index].modulate = Color.WHITE if index < stars else UNEARNED_STAR_TINT

	_progress_box.visible = (not won) and (not is_endless)
	if not won and not is_endless:
		_progress_title.text = "SO CLOSE!" if run_progress >= 0.70 else "RUN PROGRESS"
		_progress_new_best.visible = is_new_best_progress and run_progress > 0.05
		_progress_bar.set_value_no_signal(run_progress)
		_progress_best_marker.visible = previous_best_progress > 0.01 and previous_best_progress < 0.995
		if _progress_best_marker.visible:
			_progress_best_marker.anchor_left = previous_best_progress
			_progress_best_marker.anchor_right = previous_best_progress
		_progress_detail.text = progress_detail

	_result_score.text = "SCORE  %d" % score
	if is_endless:
		var wave_reached: int = int(_last_summary.get("wave_reached", 1))
		var best_wave: int = int(_last_summary.get("best_wave", wave_reached))
		_result_best_badge.text = "WAVE %d  •  BEST W%d" % [wave_reached, best_wave]
		_result_best_badge.show()
	else:
		_result_best_badge.text = "NEW HIGH SCORE!"
		_result_best_badge.visible = is_new_best and score > 0
	_result_combo_detail.text = "MAX COMBO  %d" % max_combo
	_result_coins_earned.text = "+%d" % coins_earned


func _on_wave_started(wave_number: int, wave_count: int) -> void:
	_wave_count = wave_count
	if wave_count <= 0:
		_wave_label.text = "S%d W%d" % [GameState.endless_sector, wave_number]
		if wave_number % WaveSpawner.ENDLESS_WAVES_PER_SECTOR == 0:
			_show_boss_warning()
		return
	_wave_label.text = "W %d/%d" % [wave_number, _wave_count]
	if wave_number == 2 and _is_tutorial_eligible() and not _tutorial_spell_shown and _has_any_equipped_spell_charge():
		_queue_tutorial_moment(&"spell")
	if wave_number == wave_count and GameState.get_level_data().has_boss:
		_show_boss_warning()


func _on_wave_cleared(wave_number: int) -> void:
	_boss_health.hide()
	if _wave_count <= 0:
		_wave_label.text = "S%d W%d" % [GameState.endless_sector, wave_number]
		_show_announcement("WAVE %d CLEARED" % wave_number)
		return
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
	_overdrive_label.visible = _overdrive_remaining > 0.0
	_double_attack_label.visible = _double_attack_remaining > 0.0
	_time_slow_label.visible = _time_slow_remaining > 0.0
	_weapon_countdown.visible = _weapon_remaining > 0.0
	if _overdrive_label.visible:
		_overdrive_label.text = "SUPER  %s" % _format_time(_overdrive_remaining)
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
		or _overdrive_label.visible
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


func _on_level_clear_started(level_number: int) -> void:
	_run_active = false
	_dismiss_tutorial_for_run_end()
	if level_number == 1 and not GameState.endless_mode_active and not GameState.has_seen_tutorial():
		GameState.mark_tutorial_seen()
	_refresh_energy_ui()
	_refresh_all_spell_slots()


func _on_endless_decision_made(bank_and_exit: bool) -> void:
	if bank_and_exit:
		_run_active = false
		_refresh_energy_ui()
		_refresh_all_spell_slots()


func _on_level_completed(level_number: int) -> void:
	var level_data: LevelData = GameState.get_level_data()
	var is_finale: bool = (not GameState.endless_mode_active) and level_data != null and level_data.triggers_campaign_celebration
	if GameState.endless_mode_active:
		_continue_run_button.text = "Play Again"
		_show_result("EXTRACTED!", false)
	elif is_finale:
		_continue_run_button.text = "Replay Level"
		AudioManager.play_bgm("victory", 0.45)
		_show_result("GALAXY SAVED!", true)
	elif GameState.has_next_level(level_number):
		_continue_run_button.text = "Next Level"
		_show_result("LEVEL COMPLETE", false)
	else:
		_continue_run_button.text = "Replay Level"
		_show_result("SECTOR CLEARED", false)


func _on_player_died() -> void:
	_run_active = false
	if GameState.endless_mode_active:
		_continue_run_button.text = "Play Again"
		_show_result("RUN ENDED", false)
		return
	_continue_run_button.text = "Retry Level"
	_show_result("GAME OVER", false)


func _show_result(message: String, is_campaign_finale: bool = false) -> void:
	if _overlay.visible:
		return
	set_process(false)
	_dismiss_tutorial_for_run_end()
	_status.hide()
	_boss_health.hide()
	_energy_panel.hide()
	_spell_bar.hide()
	if _boss_warning_strip != null:
		_boss_warning_strip.hide()
	_result_label.text = message
	_result_label.add_theme_color_override("font_color", UIStyle.GOLD if is_campaign_finale else UIStyle.CREAM)
	if _finale_banner_label != null:
		_finale_banner_label.visible = is_campaign_finale
		if is_campaign_finale:
			_finale_banner_label.text = "GRAND DAIRY CHAMPION  •  ★ %d / %d  •  MORE SECTORS COMING SOON" % [GameState.get_total_stars(), GameState.get_max_total_stars()]
	_apply_summary_to_card()
	_overlay.show()
	_play_result_sequence()
	if is_campaign_finale:
		_spawn_finale_celebration_burst()


func _play_result_sequence() -> void:
	if _last_summary.is_empty():
		return
	if _result_tween != null and _result_tween.is_running():
		_result_tween.kill()
	_kill_star_tweens()
	var won: bool = bool(_last_summary.get("won", false))
	var is_endless: bool = bool(_last_summary.get("endless", false))
	var target_score: int = int(_last_summary.get("score", 0))
	var target_coins: int = int(_last_summary.get("coins_earned", 0))
	var stars: int = int(_last_summary.get("stars", 0))

	_result_tween = create_tween()
	_result_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if target_score > 0:
		_result_score.text = "SCORE  0"
		_result_tween.parallel().tween_method(func(val: int) -> void:
			_result_score.text = "SCORE  %d" % val
		, 0, target_score, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if target_coins > 0:
		_result_coins_earned.text = "+0"
		_result_tween.parallel().tween_method(func(val: int) -> void:
			_result_coins_earned.text = "+%d" % val
		, 0, target_coins, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	if won and not is_endless:
		var star_nodes: Array[TextureRect] = [_result_star_1, _result_star_2, _result_star_3]
		for index: int in range(star_nodes.size()):
			var star_node: TextureRect = star_nodes[index]
			star_node.pivot_offset = star_node.size * 0.5
			if index < stars:
				star_node.modulate = UNEARNED_STAR_TINT
				star_node.scale = Vector2(0.75, 0.75)
				var star_delay: float = 0.20 + float(index) * 0.26
				var star_pitch: float = 1.0 + float(index) * 0.18
				var star_tween: Tween = create_tween()
				star_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
				_star_tweens.append(star_tween)
				star_tween.tween_interval(star_delay)
				star_tween.tween_callback(func() -> void:
					if not is_instance_valid(star_node):
						return
					star_node.modulate = Color.WHITE
					AudioManager.play_sfx("coin", 0.0, 0.0, star_pitch)
				)
				star_tween.tween_property(star_node, "scale", Vector2(1.42, 1.42), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				star_tween.tween_property(star_node, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			else:
				star_node.scale = Vector2.ONE
				star_node.modulate = UNEARNED_STAR_TINT


func reset_for_run() -> void:
	_run_active = true
	_shield_remaining = 0.0
	_overdrive_remaining = 0.0
	_double_attack_remaining = 0.0
	_time_slow_remaining = 0.0
	_weapon_remaining = 0.0
	_energy_current = 0.0
	_combo_active = false
	_last_combo_mult = 1
	_displayed_score = 0
	_was_energy_ready = false
	if _score_tween != null and _score_tween.is_running():
		_score_tween.kill()
	if _result_tween != null and _result_tween.is_running():
		_result_tween.kill()
	_kill_star_tweens()
	if _boss_warning_tween != null and _boss_warning_tween.is_running():
		_boss_warning_tween.kill()
	if _boss_warning_strip != null:
		_boss_warning_strip.hide()
	_clear_celebration_nodes()
	if _finale_banner_label != null:
		_finale_banner_label.hide()
	_result_label.add_theme_color_override("font_color", UIStyle.CREAM)
	_dismiss_tutorial_for_run_end()
	_tutorial_opening_shown = false
	_tutorial_spell_shown = false
	_tutorial_energy_shown = false
	for spell_data: SpellData in GameState.SPELL_DEFINITIONS:
		_last_spell_charges[spell_data.spell_id] = GameState.get_spell_charges(spell_data.spell_id)
	_combo_box.hide()
	_last_summary.clear()
	for spell_id: String in _spell_cooldowns:
		_spell_cooldowns[spell_id] = 0.0
	_refresh_all_spell_slots()
	_overlay.hide()
	_progress_box.hide()
	_pause_overlay.hide()
	_settings_overlay.hide()
	_how_to_play_overlay.hide()
	_endless_checkpoint_overlay.hide()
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
	_status.show()
	_energy_panel.show()
	_spell_bar.show()
	_refresh_energy_ui()
	_refresh_coin_display()
	_refresh_difficulty_badge()
	_refresh_timers()
	_schedule_opening_tutorial_if_needed()


func is_tutorial_open() -> bool:
	return _tutorial_overlay != null and _tutorial_overlay.is_active()


func advance_tutorial_from_back() -> void:
	if is_tutorial_open():
		_tutorial_overlay.advance_step()


func drain_queued_tutorial_moments() -> void:
	if not _can_open_tutorial_now() or _pending_tutorial_moments.is_empty():
		return
	var next_moment: StringName = _pending_tutorial_moments.pop_front()
	_show_tutorial_moment(next_moment)


func _is_tutorial_eligible() -> bool:
	return (
		_run_active
		and not GameState.has_seen_tutorial()
		and not GameState.endless_mode_active
		and GameState.current_level == 1
	)


func _can_open_tutorial_now() -> bool:
	return (
		_is_tutorial_eligible()
		and not is_tutorial_open()
		and not _overlay.visible
		and not _pause_overlay.visible
		and not _draft_overlay.visible
		and not _endless_checkpoint_overlay.visible
		and not _settings_overlay.visible
		and not _how_to_play_overlay.visible
		and not get_tree().paused
	)


func _dismiss_tutorial_for_run_end() -> void:
	_tutorial_run_serial += 1
	_active_tutorial_moment = &""
	_pending_tutorial_moments.clear()
	if _tutorial_overlay != null:
		_tutorial_overlay.dismiss_silently()


func _schedule_opening_tutorial_if_needed() -> void:
	_tutorial_run_serial += 1
	if not _is_tutorial_eligible() or _tutorial_opening_shown:
		return
	var serial: int = _tutorial_run_serial
	await get_tree().create_timer(TUTORIAL_OPENING_DELAY, false).timeout
	if _tutorial_run_serial != serial or not _can_open_tutorial_now() or _tutorial_opening_shown:
		return
	_show_tutorial_moment(&"opening")


func _queue_tutorial_moment(moment_id: StringName) -> void:
	if not _is_tutorial_eligible():
		return
	if moment_id == &"spell" and _tutorial_spell_shown:
		return
	if moment_id == &"energy" and _tutorial_energy_shown:
		return
	if _active_tutorial_moment == moment_id or _pending_tutorial_moments.has(moment_id):
		return
	if _can_open_tutorial_now():
		_show_tutorial_moment(moment_id)
	else:
		_pending_tutorial_moments.append(moment_id)


func _show_tutorial_moment(moment_id: StringName) -> void:
	if _tutorial_overlay == null:
		_build_tutorial_overlay()
	var steps: Array[Dictionary] = []
	match moment_id:
		&"opening":
			_tutorial_opening_shown = true
			steps = [
				{
					"badge": "1 / 3",
					"title": "YOUR SHIP",
					"body": "Drag anywhere on screen to steer your ship.\nYour weapons fire automatically!",
					"cta": "NEXT",
					"show_skip": true,
					"card_side": "right",
					"pad": 16.0,
					"rect_provider": _get_player_spotlight_rect,
				},
				{
					"badge": "2 / 3",
					"title": "HEARTS & COINS",
					"body": "Keep your hearts safe! Grab dropped coins to buy upgrades & spells in the Shop between levels.",
					"cta": "NEXT",
					"show_skip": true,
					"card_side": "below",
					"pad": 10.0,
					"rect_provider": _get_top_stats_spotlight_rect,
				},
				{
					"badge": "3 / 3",
					"title": "ENERGY GAUGE",
					"body": "Land hits, defeat enemies, and skim close to bullets to fill Energy. Spend full Energy on Heal or Super!",
					"cta": "LET'S FLY!",
					"show_skip": true,
					"card_side": "above",
					"pad": 12.0,
					"rect_provider": _get_energy_spotlight_rect,
				},
			]
		&"spell":
			_tutorial_spell_shown = true
			steps = [
				{
					"badge": "NEW • SPELLS",
					"title": "NOVA BOMB READY!",
					"body": "You picked up a Nova Bomb! Tap a lit spell button anytime to blast enemies and erase bullets.",
					"cta": "GOT IT!",
					"show_skip": true,
					"card_side": "above",
					"pad": 12.0,
					"rect_provider": _get_spell_bar_spotlight_rect,
				},
			]
		&"energy":
			_tutorial_energy_shown = true
			steps = [
				{
					"badge": "READY • ENERGY",
					"title": "ENERGY FULL!",
					"body": "Your Energy gauge is 100%! Tap Heal to restore 1 heart, or Super for rapid-fire overdrive.",
					"cta": "BLAST OFF!",
					"show_skip": false,
					"card_side": "above",
					"pad": 12.0,
					"rect_provider": _get_energy_spotlight_rect,
				},
			]
		_:
			return
	_active_tutorial_moment = moment_id
	get_tree().paused = true
	_tutorial_overlay.start_sequence(steps)


func _on_tutorial_sequence_finished(was_skipped: bool) -> void:
	var finished_moment: StringName = _active_tutorial_moment
	_active_tutorial_moment = &""
	if was_skipped:
		_pending_tutorial_moments.clear()
		_tutorial_opening_shown = true
		_tutorial_spell_shown = true
		_tutorial_energy_shown = true
		if not GameState.has_seen_tutorial():
			GameState.mark_tutorial_seen()
	elif finished_moment == &"energy":
		if not GameState.has_seen_tutorial():
			GameState.mark_tutorial_seen()

	if not _overlay.visible and not _pause_overlay.visible and not _draft_overlay.visible and not _endless_checkpoint_overlay.visible:
		get_tree().paused = false
		_refresh_energy_ui()
		drain_queued_tutorial_moments()


func _get_player_spotlight_rect() -> Rect2:
	var player_node: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
	if is_instance_valid(player_node):
		var screen_pos: Vector2 = player_node.get_global_transform_with_canvas().origin
		return Rect2(screen_pos - Vector2(68.0, 44.0), Vector2(136.0, 88.0))
	var vp: Vector2 = get_viewport().get_visible_rect().size
	return Rect2(Vector2(vp.x * 0.14 - 68.0, vp.y * 0.5 - 44.0), Vector2(136.0, 88.0))


func _get_top_stats_spotlight_rect() -> Rect2:
	var hearts_rect: Rect2 = _hearts_container.get_global_rect()
	var score_rect: Rect2 = _score_label.get_global_rect()
	if hearts_rect.size.x > 2.0 and score_rect.size.x > 2.0:
		return hearts_rect.merge(score_rect)
	return _top_bar.get_global_rect()


func _get_energy_spotlight_rect() -> Rect2:
	return _energy_panel.get_global_rect()


func _get_spell_bar_spotlight_rect() -> Rect2:
	return _spell_bar.get_global_rect()


func _has_any_equipped_spell_charge() -> bool:
	for spell_id: String in GameState.get_equipped_spells():
		if not spell_id.is_empty() and GameState.get_spell_charges(spell_id) > 0:
			return true
	return false


func _clear_celebration_nodes() -> void:
	for node: Control in _celebration_nodes:
		if is_instance_valid(node):
			node.queue_free()
	_celebration_nodes.clear()


func _spawn_finale_celebration_burst() -> void:
	_clear_celebration_nodes()
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var origin_center: Vector2 = Vector2(viewport_size.x * 0.5, viewport_size.y * 0.42)
	for index: int in range(22):
		var icon: TextureRect = TextureRect.new()
		icon.texture = STAR_TEXTURE if index % 2 == 0 else UIStyle.COIN_ICON
		var sz: float = randf_range(18.0, 30.0)
		icon.custom_minimum_size = Vector2(sz, sz)
		icon.size = Vector2(sz, sz)
		icon.pivot_offset = Vector2(sz * 0.5, sz * 0.5)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = origin_center + Vector2(randf_range(-70.0, 70.0), randf_range(-30.0, 30.0))
		icon.scale = Vector2(0.25, 0.25)
		_overlay.add_child(icon)
		_celebration_nodes.append(icon)

		var angle: float = randf_range(-PI * 0.92, -PI * 0.08)
		var dist: float = randf_range(160.0, 390.0)
		var peak_pos: Vector2 = icon.position + Vector2.from_angle(angle) * dist
		var end_pos: Vector2 = peak_pos + Vector2(randf_range(-40.0, 40.0), randf_range(140.0, 260.0))
		var delay: float = float(index) * 0.035

		var tween: Tween = icon.create_tween()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_interval(delay)
		tween.tween_property(icon, "position", peak_pos, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(icon, "scale", Vector2(1.15, 1.15), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(icon, "rotation", randf_range(-2.6, 2.6), 0.95)
		tween.tween_property(icon, "position", end_pos, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(icon, "modulate:a", 0.0, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tween.tween_callback(func() -> void:
			_celebration_nodes.erase(icon)
			if is_instance_valid(icon):
				icon.queue_free()
		)


func _kill_star_tweens() -> void:
	for tween: Tween in _star_tweens:
		if tween != null and tween.is_running():
			tween.kill()
	_star_tweens.clear()


func _on_energy_changed(current: float, max_value: float) -> void:
	_energy_current = current
	_energy_max = maxf(max_value, 1.0)
	_refresh_energy_ui()


func _on_overdrive_activated(duration: float) -> void:
	_overdrive_remaining = duration
	_refresh_energy_ui()
	_refresh_timers()


func _on_overdrive_ended() -> void:
	_overdrive_remaining = 0.0
	_refresh_energy_ui()
	_refresh_timers()


func _refresh_energy_ui() -> void:
	_energy_bar.max_value = _energy_max
	_energy_bar.set_value_no_signal(_energy_current)
	var ready: bool = _run_active and not get_tree().paused and _energy_current >= _energy_max and _overdrive_remaining <= 0.0
	_repair_button.disabled = not ready
	_overdrive_button.disabled = not ready
	var repair_icon: TextureRect = _repair_button.get_node("Icon") as TextureRect
	var overdrive_icon: TextureRect = _overdrive_button.get_node("Icon") as TextureRect
	repair_icon.modulate = Color.WHITE if ready else Color(1.0, 1.0, 1.0, 0.24)
	overdrive_icon.modulate = Color.WHITE if ready else Color(1.0, 1.0, 1.0, 0.24)
	_style_ability_slot(_repair_button, ready, false, UIStyle.EMERALD)
	_style_ability_slot(_overdrive_button, ready, false, UIStyle.ORANGE_ACCENT)
	if ready and not _was_energy_ready:
		UIStyle.pop_control(_repair_button, 1.16, 0.22)
		UIStyle.pop_control(_overdrive_button, 1.16, 0.22)
		if _is_tutorial_eligible() and not _tutorial_energy_shown:
			_queue_tutorial_moment(&"energy")
	_was_energy_ready = ready
	var fill_style: StyleBoxFlat = _energy_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill_style != null:
		fill_style.bg_color = UIStyle.ORANGE_ACCENT if ready else UIStyle.TEAL


func _on_repair_pressed() -> void:
	if not _run_active or get_tree().paused:
		return
	var player_node: Player = get_tree().get_first_node_in_group(&"player") as Player
	if player_node != null:
		player_node.trigger_energy_repair()


func _on_overdrive_pressed() -> void:
	if not _run_active or get_tree().paused:
		return
	var player_node: Player = get_tree().get_first_node_in_group(&"player") as Player
	if player_node != null:
		player_node.trigger_energy_overdrive()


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
		_hard_badge_label.add_theme_color_override("font_color", Color("#FDA4AF"))
	_hard_badge.add_theme_stylebox_override("panel", style)
	_hard_badge.show()


func _try_cast_spell_slot(slot_idx: int) -> void:
	var equipped: Array[String] = GameState.get_equipped_spells()
	if slot_idx < 0 or slot_idx >= equipped.size():
		return
	var spell_id: String = equipped[slot_idx]
	if spell_id.is_empty():
		return
	_try_cast_spell(spell_id)


func _try_cast_spell(spell_id: String) -> void:
	if not _run_active or get_tree().paused:
		return
	if _spell_cooldowns.get(spell_id, 0.0) > 0.0:
		return
	if not GameState.consume_spell(spell_id):
		return


func _on_spell_charges_changed(spell_id: String, count: int) -> void:
	var prev_count: int = _last_spell_charges.get(spell_id, 0)
	_last_spell_charges[spell_id] = count
	_refresh_spell_by_id(spell_id)
	if count > prev_count and _is_tutorial_eligible() and not _tutorial_spell_shown:
		_queue_tutorial_moment(&"spell")


func _on_equipped_spells_changed(_equipped: Array[String]) -> void:
	_refresh_all_spell_slots()


func _on_debug_state_changed() -> void:
	_refresh_all_spell_slots()


func _on_spell_cast(spell_id: String) -> void:
	var data: SpellData = GameState.get_spell_data(spell_id)
	if data == null:
		return
	var scaled_cd: float = maxf(data.cooldown * GameState.get_spell_cooldown_mult(), 0.25)
	_spell_cooldowns[spell_id] = scaled_cd
	_spell_max_cooldowns[spell_id] = scaled_cd
	_refresh_spell_by_id(spell_id)
	_refresh_timers()


func _has_active_spell_cooldown() -> bool:
	for spell_id: String in _spell_cooldowns:
		if _spell_cooldowns[spell_id] > 0.0:
			return true
	return false


func _refresh_all_spell_slots() -> void:
	for slot_idx: int in range(_slot_buttons.size()):
		_refresh_spell_slot(slot_idx)


func _refresh_spell_by_id(spell_id: String) -> void:
	var slot_idx: int = GameState.get_spell_slot_index(spell_id)
	if slot_idx >= 0 and slot_idx < _slot_buttons.size():
		_refresh_spell_slot(slot_idx)


func _refresh_spell_slot(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= _slot_buttons.size():
		return
	var button: Button = _slot_buttons[slot_idx]
	var equipped: Array[String] = GameState.get_equipped_spells()
	var spell_id: String = equipped[slot_idx] if slot_idx < equipped.size() else ""
	var data: SpellData = GameState.get_spell_data(spell_id) if not spell_id.is_empty() else null

	var icon: TextureRect = button.get_node("Icon") as TextureRect
	var cooldown_overlay: ColorRect = button.get_node("CooldownOverlay") as ColorRect
	var cooldown_label: Label = button.get_node("CooldownLabel") as Label
	var badge: PanelContainer = button.get_node("Badge") as PanelContainer
	var count_label: Label = button.get_node("Badge/Count") as Label

	if data == null:
		button.disabled = true
		icon.visible = false
		cooldown_overlay.visible = false
		cooldown_label.visible = false
		count_label.text = "—"
		count_label.add_theme_color_override("font_color", SPELL_MUTED_TEXT)
		_style_ability_slot(button, false, false, UIStyle.SLATE_BORDER)
		_style_charge_badge(badge, false, UIStyle.SLATE_BORDER)
		return

	icon.texture = data.icon_texture
	icon.visible = true
	var count: int = GameState.get_spell_charges(spell_id)
	var cooldown_left: float = _spell_cooldowns.get(spell_id, 0.0)
	var on_cooldown: bool = cooldown_left > 0.0
	var is_ready: bool = _run_active and count > 0 and not on_cooldown

	button.disabled = not is_ready
	count_label.text = str(count)
	count_label.add_theme_font_override("font", BOLD_FONT)
	count_label.add_theme_color_override("font_color", UIStyle.INK if is_ready else SPELL_MUTED_TEXT)
	_style_ability_slot(button, is_ready, on_cooldown, data.accent_color)
	_style_charge_badge(badge, is_ready, data.accent_color)
	if count <= 0:
		icon.modulate = Color(1.0, 1.0, 1.0, 0.22)
	elif on_cooldown:
		icon.modulate = Color(1.0, 1.0, 1.0, 0.50)
	else:
		icon.modulate = Color.WHITE

	cooldown_overlay.visible = on_cooldown
	cooldown_label.visible = on_cooldown
	var max_cd: float = _spell_max_cooldowns.get(spell_id, data.cooldown)
	if on_cooldown and max_cd > 0.0:
		var fraction: float = clampf(cooldown_left / max_cd, 0.0, 1.0)
		cooldown_overlay.anchor_top = 1.0 - fraction
		cooldown_label.add_theme_font_override("font", BOLD_FONT)
		cooldown_label.text = "%.1f" % (ceilf(cooldown_left * TENTHS_PER_SECOND) / TENTHS_PER_SECOND)


func _style_ability_slot(button: Button, is_ready: bool, on_cooldown: bool, accent: Color) -> void:
	var box: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
	if is_ready:
		box.kind = SpaceDairyStyleBox.Kind.BTN_SECONDARY
		box.fill_color = Color(0.095, 0.130, 0.245, 0.95)
		box.lip_color = accent.darkened(0.28)
		box.border_color = accent
	elif on_cooldown:
		box.kind = SpaceDairyStyleBox.Kind.CARD_PLATE
		box.fill_color = Color(0.075, 0.094, 0.175, 0.86)
		box.border_color = Color(0.32, 0.38, 0.54, 0.85)
	else:
		box.kind = SpaceDairyStyleBox.Kind.BTN_QUIET
		box.fill_color = Color(0.055, 0.071, 0.133, 0.45)
		box.border_color = Color(0.18, 0.22, 0.34, 0.55)
		box.is_disabled = true
	var hover_box: SpaceDairyStyleBox = box.duplicate() as SpaceDairyStyleBox
	if is_ready:
		hover_box.fill_color = Color(0.135, 0.180, 0.320, 0.98)
	var pressed_box: SpaceDairyStyleBox = box.duplicate() as SpaceDairyStyleBox
	if is_ready:
		pressed_box.is_pressed = true
	button.add_theme_stylebox_override("normal", box)
	button.add_theme_stylebox_override("hover", hover_box)
	button.add_theme_stylebox_override("pressed", pressed_box)
	button.add_theme_stylebox_override("disabled", box)


func _style_charge_badge(badge: PanelContainer, is_ready: bool, accent: Color) -> void:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.set_corner_radius_all(7)
	s.content_margin_left = 5.0
	s.content_margin_right = 5.0
	s.content_margin_top = 0.0
	s.content_margin_bottom = 0.0
	if is_ready:
		s.bg_color = UIStyle.CREAM
		s.border_color = UIStyle.INK
		s.set_border_width_all(2)
	else:
		s.bg_color = Color(0.067, 0.086, 0.165, 0.82)
		s.border_color = Color(accent.r, accent.g, accent.b, 0.30)
		s.set_border_width_all(1)
	badge.add_theme_stylebox_override("panel", s)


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


func pause_for_focus_loss() -> void:
	if is_tutorial_open() or _overlay.visible or _draft_overlay.visible or _endless_checkpoint_overlay.visible or _pause_overlay.visible:
		return
	if _how_to_play_overlay.visible or _settings_overlay.visible:
		return
	_refresh_pause_dairies()
	_pause_overlay.show()
	get_tree().paused = true
	_refresh_energy_ui()


func toggle_pause() -> void:
	if is_tutorial_open():
		return
	if _how_to_play_overlay.visible:
		_how_to_play_overlay.close_overlay()
		return
	if _settings_overlay.visible:
		_settings_overlay.close_overlay()
		return
	if _overlay.visible or _draft_overlay.visible or _endless_checkpoint_overlay.visible:
		return
	if _pause_overlay.visible:
		_resume_game()
		return
	_refresh_pause_dairies()
	_pause_overlay.show()
	get_tree().paused = true
	_refresh_energy_ui()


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
		empty_label.text = "No active Dairies."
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
		var synergy_color: Color = synergy.get("color", COMBO_WARM) as Color
		var syn_card: PanelContainer = _make_pause_card_panel(synergy_color, Color(synergy_color.r, synergy_color.g, synergy_color.b, 0.16))
		var syn_col: VBoxContainer = VBoxContainer.new()
		syn_col.add_theme_constant_override("separation", 2)
		syn_card.add_child(syn_col)

		var syn_title: Label = Label.new()
		syn_title.text = "SYNERGY: %s" % str(synergy.get("title", ""))
		syn_title.add_theme_font_size_override("font_size", 14)
		syn_title.add_theme_color_override("font_color", synergy_color)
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
	var style: SpaceDairyStyleBox = UIStyle.make_card_box(bg_color, border_color)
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


func _on_pause_how_to_play_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_how_to_play_overlay.open()


func _on_resume_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_resume_game()


func _resume_game() -> void:
	_how_to_play_overlay.hide()
	_settings_overlay.hide()
	_pause_overlay.hide()
	get_tree().paused = false
	_refresh_energy_ui()
	drain_queued_tutorial_moments()


func _restart_level() -> void:
	AudioManager.play_sfx("ui_click")
	_how_to_play_overlay.hide()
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
	_toast_subtitle.text = data.display_name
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
