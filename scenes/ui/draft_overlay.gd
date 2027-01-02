class_name DraftOverlay
extends ColorRect

const BOLD_FONT: FontFile = preload("res://assets/fonts/ChakraPetch-Bold.ttf")
const DIVIDER_COLOR: Color = Color(1.0, 1.0, 1.0, 0.12)
const SYNERGY_GOLD: Color = Color("#FFD166")
const TEXT_PRIMARY: Color = Color("#F8FAFC")
const TEXT_MUTED: Color = Color("#94A3B8")

@onready var _safe_margin: MarginContainer = $SafeMargin
@onready var _title_label: Label = $SafeMargin/Center/Content/Title
@onready var _cards_row: HBoxContainer = $SafeMargin/Center/Content/Cards
@onready var _subtitle_label: Label = $SafeMargin/Center/Content/Subtitle


func _ready() -> void:
	UIStyle.style_display_label(_title_label, 46, UIStyle.CREAM, 8)
	hide()
	EventBus.run_draft_requested.connect(_on_draft_requested)
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


func reset_for_run() -> void:
	_clear_cards()
	hide()


func _apply_safe_area() -> void:
	var safe: Vector4 = UISafeArea.get_margins(get_viewport())
	_safe_margin.add_theme_constant_override("margin_left", int(40.0 + safe.x))
	_safe_margin.add_theme_constant_override("margin_top", int(32.0 + safe.y))
	_safe_margin.add_theme_constant_override("margin_right", int(40.0 + safe.z))
	_safe_margin.add_theme_constant_override("margin_bottom", int(32.0 + safe.w))


func _on_draft_requested(options: Array[RunModData], matching_tag: int) -> void:
	_clear_cards()
	if options.is_empty():
		return
	_subtitle_label.text = "MATCH SYNERGY FOR BONUS POWER" if matching_tag >= 0 else "CHOOSE ONE UPGRADE"
	for index: int in range(options.size()):
		var mod_data: RunModData = options[index]
		if mod_data == null:
			continue
		if index > 0:
			_cards_row.add_child(_build_divider())
		var is_synergy_match: bool = matching_tag >= 0 and int(mod_data.tag) == matching_tag
		_cards_row.add_child(_build_column(mod_data, is_synergy_match))
	show()


func _build_divider() -> ColorRect:
	var line: ColorRect = ColorRect.new()
	line.custom_minimum_size = Vector2(1.0, 290.0)
	line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.color = DIVIDER_COLOR
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


func _build_column(mod_data: RunModData, is_synergy_match: bool) -> Button:
	var accent: Color = mod_data.accent_color
	var card: Button = Button.new()
	card.custom_minimum_size = Vector2(300.0, 340.0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.focus_mode = Control.FOCUS_NONE
	card.add_theme_stylebox_override("normal", _make_column_style(Color(accent.r, accent.g, accent.b, 0.05 if is_synergy_match else 0.0), Color(SYNERGY_GOLD.r, SYNERGY_GOLD.g, SYNERGY_GOLD.b, 0.45 if is_synergy_match else 0.0), 1 if is_synergy_match else 0))
	card.add_theme_stylebox_override("hover", _make_column_style(Color(accent.r, accent.g, accent.b, 0.14), Color(accent.r, accent.g, accent.b, 0.65), 2))
	card.add_theme_stylebox_override("pressed", _make_column_style(Color(accent.r, accent.g, accent.b, 0.22), accent, 2))
	card.pressed.connect(_on_card_pressed.bind(mod_data))
	UIStyle.attach_juicy(card)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 18)
	card.add_child(margin)

	var body: VBoxContainer = VBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 14)
	margin.add_child(body)

	var icon_wrap: CenterContainer = CenterContainer.new()
	icon_wrap.custom_minimum_size = Vector2(0.0, 168.0)
	icon_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(icon_wrap)

	var icon: TextureRect = TextureRect.new()
	icon.custom_minimum_size = Vector2(156.0, 156.0)
	icon.texture = mod_data.icon_texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_wrap.add_child(icon)

	var title: Label = Label.new()
	title.text = mod_data.display_name.to_upper()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_font_override("font", BOLD_FONT)
	title.add_theme_color_override("font_color", TEXT_PRIMARY)
	title.add_theme_font_size_override("font_size", 24)
	body.add_child(title)

	var desc: Label = Label.new()
	desc.text = mod_data.description
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc.add_theme_color_override("font_color", TEXT_MUTED)
	desc.add_theme_font_size_override("font_size", 16)
	body.add_child(desc)

	if is_synergy_match:
		var syn_wrap: CenterContainer = CenterContainer.new()
		syn_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		syn_wrap.add_child(_make_pill("SYNERGY MATCH", SYNERGY_GOLD))
		body.add_child(syn_wrap)

	return card


func _make_column_style(bg_color: Color, border_color: Color, border_width: int) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(18)
	return style


func _make_pill(text_value: String, tint: Color) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(tint.r, tint.g, tint.b, 0.16)
	style.border_color = tint
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	panel.add_theme_stylebox_override("panel", style)

	var label: Label = Label.new()
	label.text = text_value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", BOLD_FONT)
	label.add_theme_color_override("font_color", tint)
	label.add_theme_font_size_override("font_size", 12)
	panel.add_child(label)
	return panel


func _on_card_pressed(mod_data: RunModData) -> void:
	AudioManager.play_sfx("ui_click")
	hide()
	_clear_cards()
	var manager: RunModManager = get_tree().get_first_node_in_group(&"run_mod_manager") as RunModManager
	if manager != null:
		manager.select_mod(mod_data)


func _clear_cards() -> void:
	for child: Node in _cards_row.get_children():
		child.queue_free()
