class_name HowToPlayOverlay
extends CanvasLayer

@onready var _panel: PanelContainer = $Backdrop/Panel
@onready var _panel_margin: MarginContainer = $Backdrop/Panel/Margin
@onready var _close_button: Button = $Backdrop/Panel/Margin/Content/Close


func _ready() -> void:
	UIStyle.style_quiet(_close_button, 12)
	_close_button.pressed.connect(close_overlay)
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


func open() -> void:
	show()


func close_overlay() -> void:
	if not visible:
		return
	AudioManager.play_sfx("ui_click")
	hide()


func _apply_safe_area() -> void:
	var viewport: Viewport = get_viewport()
	var safe: Vector4 = UISafeArea.get_margins(viewport)
	var viewport_height: float = viewport.get_visible_rect().size.y
	var half_height: float = minf(276.0, maxf((viewport_height - safe.y - safe.w) * 0.5 - 12.0, 210.0))
	var y_shift: float = (safe.y - safe.w) * 0.5
	_panel.offset_left = safe.x
	_panel.offset_right = -safe.z
	_panel.offset_top = -half_height + y_shift
	_panel.offset_bottom = half_height + y_shift
	UISafeArea.apply_to_margin_container(_panel_margin, Vector4(26.0, 20.0, 26.0, 20.0), viewport)
