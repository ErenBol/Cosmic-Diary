class_name HowToPlayOverlay
extends CanvasLayer

@onready var _panel: PanelContainer = $Backdrop/Panel
@onready var _panel_margin: MarginContainer = $Backdrop/Panel/Margin
@onready var _title_label: Label = $Backdrop/Panel/Margin/Content/Title
@onready var _grid: GridContainer = $Backdrop/Panel/Margin/Content/Grid
@onready var _close_button: Button = $Backdrop/Panel/Margin/Content/Close


func _ready() -> void:
	UIStyle.style_display_label(_title_label, 34, UIStyle.CREAM, 8)
	var card_bg: Color = Color(0.098, 0.125, 0.224, 0.95)
	for child: Node in _grid.get_children():
		var card: PanelContainer = child as PanelContainer
		if card != null:
			card.add_theme_stylebox_override("panel", UIStyle.make_card_box(card_bg, UIStyle.INK))
	UIStyle.style_quiet(_close_button)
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
	var half_height: float = minf(284.0, maxf((viewport_height - safe.y - safe.w) * 0.5 - 12.0, 215.0))
	var y_shift: float = (safe.y - safe.w) * 0.5
	_panel.offset_left = safe.x
	_panel.offset_right = -safe.z
	_panel.offset_top = -half_height + y_shift
	_panel.offset_bottom = half_height + y_shift
	UISafeArea.apply_to_margin_container(_panel_margin, Vector4(26.0, 34.0, 26.0, 20.0), viewport)
