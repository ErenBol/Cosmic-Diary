extends Node2D

const LEVEL_SELECT_PATH: String = "res://scenes/ui/level_select.tscn"
const MAIN_MENU_SHIP_BOB: float = 12.0
const MAIN_MENU_BOB_SECONDS: float = 2.4

var _bob_tween: Tween

@onready var _player_preview: Sprite2D = $PlayerPreview
@onready var _panel: PanelContainer = $UI/Panel
@onready var _panel_margin: MarginContainer = $UI/Panel/Margin
@onready var _play_button: Button = $UI/Panel/Margin/Content/Play
@onready var _shop_button: Button = $UI/Panel/Margin/Content/Shop
@onready var _audio_button: Button = $UI/Panel/Margin/Content/BottomButtons/Audio
@onready var _settings_button: Button = $UI/Panel/Margin/Content/BottomButtons/Settings
@onready var _upgrade_shop: UpgradeShop = $UpgradeShop
@onready var _settings_overlay: SettingsOverlay = $SettingsOverlay


func _ready() -> void:
	_play_button.pressed.connect(_open_level_select)
	_shop_button.pressed.connect(_open_shop)
	_audio_button.pressed.connect(_toggle_audio)
	_settings_button.pressed.connect(_open_settings)
	_refresh_audio_button()
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _settings_overlay.visible:
			_settings_overlay.close_overlay()
		elif _upgrade_shop.visible:
			_upgrade_shop.close_overlay()
		else:
			get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		if _settings_overlay.visible:
			_settings_overlay.close_overlay()
			get_viewport().set_input_as_handled()
		elif _upgrade_shop.visible:
			_upgrade_shop.close_overlay()
			get_viewport().set_input_as_handled()


func _apply_safe_area() -> void:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var safe: Vector4 = UISafeArea.get_margins(get_viewport())
	var y_shift: float = (safe.y - safe.w) * 0.5
	_panel.offset_left = 0.0
	_panel.offset_right = -safe.z
	_panel.offset_top = -236.0 + y_shift
	_panel.offset_bottom = 236.0 + y_shift
	UISafeArea.apply_to_margin_container(_panel_margin, Vector4(38.0, 34.0, 38.0, 34.0), get_viewport())

	var preview_x: float = maxf(safe.x + 120.0, viewport_size.x * 0.22)
	var preview_y: float = viewport_size.y * 0.5
	_player_preview.position = Vector2(preview_x, preview_y)
	if _bob_tween != null:
		_bob_tween.kill()
	_bob_tween = create_tween().set_loops()
	_bob_tween.tween_property(_player_preview, "position:y", preview_y - MAIN_MENU_SHIP_BOB, MAIN_MENU_BOB_SECONDS * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_bob_tween.tween_property(_player_preview, "position:y", preview_y + MAIN_MENU_SHIP_BOB, MAIN_MENU_BOB_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_bob_tween.tween_property(_player_preview, "position:y", preview_y, MAIN_MENU_BOB_SECONDS * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _open_level_select() -> void:
	AudioManager.play_sfx("ui_click")
	var result: Error = get_tree().change_scene_to_file(LEVEL_SELECT_PATH)
	if result != OK:
		push_error("Could not open level select (%s)." % error_string(result))


func _open_shop() -> void:
	AudioManager.play_sfx("ui_click")
	_upgrade_shop.open_menu()


func _open_settings() -> void:
	AudioManager.play_sfx("ui_click")
	_settings_overlay.open()


func _toggle_audio() -> void:
	AudioManager.play_sfx("ui_click")
	AudioManager.toggle_mute()
	_refresh_audio_button()


func _refresh_audio_button() -> void:
	_audio_button.text = "Audio: Off" if AudioManager.is_muted else "Audio: On"
