extends Node2D

const LEVEL_SELECT_PATH: String = "res://scenes/ui/level_select.tscn"
const MAIN_MENU_SHIP_BOB: float = 14.0
const MAIN_MENU_BOB_SECONDS: float = 2.2
const PREVIEW_TARGET_WIDTH: float = 236.0

var _bob_tween: Tween
var _coin_tween: Tween
var _displayed_coins: int = 0

@onready var _player_preview: Sprite2D = $PlayerPreview
@onready var _top_right_counters: HBoxContainer = $UI/TopRightCounters
@onready var _coin_vial: PanelContainer = $UI/TopRightCounters/CoinVial
@onready var _coins_label: Label = $UI/TopRightCounters/CoinVial/Box/Value
@onready var _medals_button: Button = $UI/TopRightCounters/Medals
@onready var _panel: Control = $UI/Panel
@onready var _panel_margin: MarginContainer = $UI/Panel/Margin
@onready var _play_button: Button = $UI/Panel/Margin/Content/Play
@onready var _how_to_play_button: Button = $UI/Panel/Margin/Content/BottomButtons/HowToPlay
@onready var _audio_button: Button = $UI/Panel/Margin/Content/BottomButtons/Audio
@onready var _settings_button: Button = $UI/Panel/Margin/Content/BottomButtons/Settings
@onready var _settings_overlay: SettingsOverlay = $SettingsOverlay
@onready var _hangar_overlay: HangarOverlay = $HangarOverlay
@onready var _how_to_play_overlay: HowToPlayOverlay = $HowToPlayOverlay


func _ready() -> void:
	AudioManager.play_bgm("menu", 0.5)
	_coin_vial.add_theme_stylebox_override("panel", UIStyle.make_counter_pill(UIStyle.TEAL))
	UIStyle.style_primary(_play_button)
	UIStyle.style_quiet(_how_to_play_button)
	UIStyle.style_quiet(_audio_button)
	UIStyle.style_quiet(_settings_button)
	_play_button.pressed.connect(_open_level_select)
	_medals_button.pressed.connect(_open_medals)
	_how_to_play_button.pressed.connect(_open_how_to_play)
	_audio_button.pressed.connect(_toggle_audio)
	_settings_button.pressed.connect(_open_settings)
	EventBus.coins_changed.connect(_on_coins_changed)
	EventBus.ship_equipped.connect(_on_ship_equipped)
	EventBus.achievement_claimed.connect(_on_achievement_changed)
	EventBus.debug_state_changed.connect(_on_debug_state_changed)
	_displayed_coins = GameState.coins
	_coins_label.text = str(_displayed_coins)
	_refresh_medals_badge()
	_refresh_audio_button()
	_refresh_ship_preview()
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _how_to_play_overlay.visible:
			_how_to_play_overlay.close_overlay()
		elif _settings_overlay.visible:
			_settings_overlay.close_overlay()
		elif _hangar_overlay.visible:
			_hangar_overlay.close_overlay()
		else:
			get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		if _how_to_play_overlay.visible:
			_how_to_play_overlay.close_overlay()
			get_viewport().set_input_as_handled()
		elif _settings_overlay.visible:
			_settings_overlay.close_overlay()
			get_viewport().set_input_as_handled()
		elif _hangar_overlay.visible:
			_hangar_overlay.close_overlay()
			get_viewport().set_input_as_handled()


func _apply_safe_area() -> void:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var safe: Vector4 = UISafeArea.get_margins(get_viewport())
	var y_shift: float = (safe.y - safe.w) * 0.5
	_top_right_counters.offset_right = -24.0 - safe.z
	_top_right_counters.offset_left = -356.0 - safe.z
	_top_right_counters.offset_top = 18.0 + safe.y
	_top_right_counters.offset_bottom = 64.0 + safe.y

	_panel.offset_left = 0.0
	_panel.offset_right = -safe.z
	_panel.offset_top = -170.0 + y_shift
	_panel.offset_bottom = 170.0 + y_shift
	UISafeArea.apply_to_margin_container(_panel_margin, Vector4(28.0, 18.0, 28.0, 18.0), get_viewport())

	var preview_x: float = maxf(safe.x + 140.0, viewport_size.x * 0.22)
	var preview_y: float = viewport_size.y * 0.5
	_player_preview.position = Vector2(preview_x, preview_y)
	if _bob_tween != null:
		_bob_tween.kill()
	_bob_tween = create_tween().set_loops()
	_bob_tween.tween_property(_player_preview, "position:y", preview_y - MAIN_MENU_SHIP_BOB, MAIN_MENU_BOB_SECONDS * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_bob_tween.tween_property(_player_preview, "position:y", preview_y + MAIN_MENU_SHIP_BOB, MAIN_MENU_BOB_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_bob_tween.tween_property(_player_preview, "position:y", preview_y, MAIN_MENU_BOB_SECONDS * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _open_medals() -> void:
	AudioManager.play_sfx("ui_click")
	_hangar_overlay.open(HangarOverlay.HangarTab.MEDALS)


func _open_level_select() -> void:
	AudioManager.play_sfx("ui_click")
	var result: Error = get_tree().change_scene_to_file(LEVEL_SELECT_PATH)
	if result != OK:
		push_error("Could not open level select (%s)." % error_string(result))


func _open_settings() -> void:
	AudioManager.play_sfx("ui_click")
	_settings_overlay.open()


func _open_how_to_play() -> void:
	AudioManager.play_sfx("ui_click")
	_how_to_play_overlay.open()


func _on_coins_changed(new_coins: int) -> void:
	if _coin_tween != null and _coin_tween.is_running():
		_coin_tween.kill()
	_coin_tween = UIStyle.animate_counter(self, _displayed_coins, new_coins, func(val: int) -> void:
		_displayed_coins = val
		_coins_label.text = str(val)
	, _coin_vial)


func _on_ship_equipped(_ship_id: String) -> void:
	_refresh_ship_preview()


func _on_achievement_changed(_achievement_id: String) -> void:
	_refresh_medals_badge()


func _on_debug_state_changed() -> void:
	_displayed_coins = GameState.coins
	_coins_label.text = str(_displayed_coins)
	_refresh_medals_badge()
	_refresh_ship_preview()


func _refresh_medals_badge() -> void:
	var unclaimed: int = GameState.get_unclaimed_achievement_count()
	_medals_button.text = "Medals (%d)" % unclaimed if unclaimed > 0 else "Medals"
	if unclaimed > 0:
		var normal: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
		normal.kind = SpaceDairyStyleBox.Kind.BTN_SECONDARY
		normal.fill_color = UIStyle.GOLD
		normal.lip_color = UIStyle.GOLD_LIP
		normal.border_color = UIStyle.INK
		normal.content_margin_left = 18.0
		normal.content_margin_right = 18.0
		normal.content_margin_top = 6.0
		normal.content_margin_bottom = 9.0
		var hover: SpaceDairyStyleBox = normal.duplicate() as SpaceDairyStyleBox
		hover.fill_color = UIStyle.GOLD_HOVER
		var pressed: SpaceDairyStyleBox = normal.duplicate() as SpaceDairyStyleBox
		pressed.fill_color = UIStyle.GOLD_LIP.lightened(0.20)
		pressed.is_pressed = true
		pressed.content_margin_top = 9.0
		pressed.content_margin_bottom = 6.0
		_medals_button.add_theme_font_override("font", UIStyle.BOLD_FONT)
		_medals_button.add_theme_stylebox_override("normal", normal)
		_medals_button.add_theme_stylebox_override("hover", hover)
		_medals_button.add_theme_stylebox_override("pressed", pressed)
		_medals_button.add_theme_color_override("font_color", UIStyle.INK)
		_medals_button.add_theme_color_override("font_hover_color", UIStyle.INK)
		_medals_button.add_theme_color_override("font_pressed_color", UIStyle.INK)
		UIStyle.attach_juicy(_medals_button)
	else:
		UIStyle.style_secondary(_medals_button)


func _refresh_ship_preview() -> void:
	var ship: ShipData = GameState.get_equipped_ship()
	if ship == null or ship.sprite_texture == null:
		return
	_player_preview.texture = ship.sprite_texture
	_player_preview.scale = Vector2.ONE * (PREVIEW_TARGET_WIDTH / ship.sprite_texture.get_size().x)


func _toggle_audio() -> void:
	AudioManager.play_sfx("ui_click")
	AudioManager.toggle_mute()
	_refresh_audio_button()


func _refresh_audio_button() -> void:
	_audio_button.text = "Audio: Off" if AudioManager.is_muted else "Audio: On"
