class_name SettingsOverlay
extends CanvasLayer

var _syncing: bool = false

@onready var _panel: PanelContainer = $Backdrop/Panel
@onready var _panel_margin: MarginContainer = $Backdrop/Panel/Margin
@onready var _title_label: Label = $Backdrop/Panel/Margin/Content/Title
@onready var _bgm_slider: HSlider = $Backdrop/Panel/Margin/Content/BgmRow/Slider
@onready var _bgm_value: Label = $Backdrop/Panel/Margin/Content/BgmRow/Value
@onready var _sfx_slider: HSlider = $Backdrop/Panel/Margin/Content/SfxRow/Slider
@onready var _sfx_value: Label = $Backdrop/Panel/Margin/Content/SfxRow/Value
@onready var _drag_slider: HSlider = $Backdrop/Panel/Margin/Content/DragRow/Slider
@onready var _drag_value: Label = $Backdrop/Panel/Margin/Content/DragRow/Value
@onready var _haptics_button: Button = $Backdrop/Panel/Margin/Content/HapticsRow/Toggle
@onready var _shake_button: Button = $Backdrop/Panel/Margin/Content/ShakeRow/Toggle
@onready var _close_button: Button = $Backdrop/Panel/Margin/Content/Close


func _ready() -> void:
	UIStyle.style_display_label(_title_label, 34, UIStyle.CREAM, 8)
	UIStyle.style_quiet(_close_button)
	_bgm_slider.value_changed.connect(_on_bgm_changed)
	_sfx_slider.value_changed.connect(_on_sfx_changed)
	_drag_slider.value_changed.connect(_on_drag_changed)
	_haptics_button.pressed.connect(_on_haptics_pressed)
	_shake_button.pressed.connect(_on_shake_pressed)
	_close_button.pressed.connect(close_overlay)
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


func open() -> void:
	_sync_from_state()
	show()


func close_overlay() -> void:
	if not visible:
		return
	var _save_result: Error = GameState.save_settings()
	AudioManager.play_sfx("ui_click")
	hide()


func _sync_from_state() -> void:
	_syncing = true
	var bgm: float = GameState.get_bgm_volume()
	var sfx: float = GameState.get_sfx_volume()
	var drag: float = GameState.get_drag_sensitivity()
	_bgm_slider.value = bgm
	_sfx_slider.value = sfx
	_drag_slider.value = drag
	_refresh_labels(bgm, sfx, drag)
	_refresh_haptics_button()
	_refresh_shake_button()
	_syncing = false


func _apply_safe_area() -> void:
	var viewport: Viewport = get_viewport()
	var safe: Vector4 = UISafeArea.get_margins(viewport)
	var viewport_height: float = viewport.get_visible_rect().size.y
	var half_height: float = minf(278.0, maxf((viewport_height - safe.y - safe.w) * 0.5 - 12.0, 210.0))
	var y_shift: float = (safe.y - safe.w) * 0.5
	_panel.offset_left = safe.x
	_panel.offset_right = -safe.z
	_panel.offset_top = -half_height + y_shift
	_panel.offset_bottom = half_height + y_shift
	UISafeArea.apply_to_margin_container(_panel_margin, Vector4(28.0, 34.0, 28.0, 20.0), viewport)


func _on_bgm_changed(value: float) -> void:
	if _syncing:
		return
	GameState.set_bgm_volume(value)
	_bgm_value.text = "%d%%" % int(roundf(value * 100.0))


func _on_sfx_changed(value: float) -> void:
	if _syncing:
		return
	GameState.set_sfx_volume(value)
	_sfx_value.text = "%d%%" % int(roundf(value * 100.0))
	AudioManager.play_sfx("ui_click", 0.02)


func _on_drag_changed(value: float) -> void:
	if _syncing:
		return
	GameState.set_drag_sensitivity(value)
	_drag_value.text = "%.2fx" % value


func _on_haptics_pressed() -> void:
	var next_enabled: bool = not GameState.is_haptics_enabled()
	GameState.set_haptics_enabled(next_enabled)
	_refresh_haptics_button()
	AudioManager.play_sfx("ui_click")
	if next_enabled and DisplayServer.get_name() != "headless" and (OS.get_name() == "Android" or OS.get_name() == "iOS"):
		Input.vibrate_handheld(25)


func _on_shake_pressed() -> void:
	var next_enabled: bool = not GameState.is_screen_shake_enabled()
	GameState.set_screen_shake_enabled(next_enabled)
	_refresh_shake_button()
	AudioManager.play_sfx("ui_click")


func _refresh_labels(bgm: float, sfx: float, drag: float) -> void:
	_bgm_value.text = "%d%%" % int(roundf(bgm * 100.0))
	_sfx_value.text = "%d%%" % int(roundf(sfx * 100.0))
	_drag_value.text = "%.2fx" % drag


func _refresh_haptics_button() -> void:
	var enabled: bool = GameState.is_haptics_enabled()
	_haptics_button.text = "On" if enabled else "Off"
	if enabled:
		UIStyle.style_secondary(_haptics_button)
	else:
		UIStyle.style_quiet(_haptics_button)


func _refresh_shake_button() -> void:
	var enabled: bool = GameState.is_screen_shake_enabled()
	_shake_button.text = "On" if enabled else "Off"
	if enabled:
		UIStyle.style_secondary(_shake_button)
	else:
		UIStyle.style_quiet(_shake_button)
