class_name DraftOverlay
extends ColorRect

const CARD_BG: Color = Color(0.086, 0.106, 0.192, 0.96)
const CARD_BG_HOVER: Color = Color(0.125, 0.157, 0.275, 0.98)
const CARD_BG_PRESSED: Color = Color(0.067, 0.082, 0.149, 0.98)
const SYNERGY_GOLD: Color = Color("#FFD166")
const TEXT_PRIMARY: Color = Color("#F8FAFC")
const TEXT_MUTED: Color = Color("#CBD5E1")

@onready var _safe_margin: MarginContainer = $SafeMargin
@onready var _cards_row: HBoxContainer = $SafeMargin/Center/Panel/Margin/Content/Cards
@onready var _subtitle_label: Label = $SafeMargin/Center/Panel/Margin/Content/Subtitle


func _ready() -> void:
	hide()
	EventBus.run_draft_requested.connect(_on_draft_requested)
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


func reset_for_run() -> void:
	_clear_cards()
	hide()


func _apply_safe_area() -> void:
	var safe: Vector4 = UISafeArea.get_margins(get_viewport())
	_safe_margin.add_theme_constant_override("margin_left", int(24.0 + safe.x))
	_safe_margin.add_theme_constant_override("margin_top", int(20.0 + safe.y))
	_safe_margin.add_theme_constant_override("margin_right", int(24.0 + safe.z))
	_safe_margin.add_theme_constant_override("margin_bottom", int(20.0 + safe.w))


func _on_draft_requested(options: Array[RunModData], matching_tag: int) -> void:
	_clear_cards()
	if options.is_empty():
		return
	_subtitle_label.text = "MATCH YOUR FIRST TAG FOR A SYNERGY OVERDRIVE!" if matching_tag >= 0 else "PICK ONE MODIFIER FOR THIS RUN"
	for mod_data: RunModData in options:
		if mod_data == null:
			continue
		var is_synergy_match: bool = matching_tag >= 0 and int(mod_data.tag) == matching_tag
		_cards_row.add_child(_build_card(mod_data, is_synergy_match))
	show()


func _build_card(mod_data: RunModData, is_synergy_match: bool) -> Button:
	var accent: Color = mod_data.accent_color
	var card: Button = Button.new()
	card.custom_minimum_size = Vector2(260.0, 290.0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.focus_mode = Control.FOCUS_NONE
	card.add_theme_stylebox_override("normal", _make_card_style(CARD_BG, accent, 3 if is_synergy_match else 2))
	card.add_theme_stylebox_override("hover", _make_card_style(CARD_BG_HOVER, accent.lightened(0.15), 3))
	card.add_theme_stylebox_override("pressed", _make_card_style(CARD_BG_PRESSED, accent, 3))
	card.pressed.connect(_on_card_pressed.bind(mod_data))

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 14)
	card.add_child(margin)

	var body: VBoxContainer = VBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_constant_override("separation", 10)
	margin.add_child(body)

	var badges: HBoxContainer = HBoxContainer.new()
	badges.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badges.add_theme_constant_override("separation", 8)
	body.add_child(badges)

	badges.add_child(_make_pill(mod_data.get_tag_label(), accent))
	if is_synergy_match:
		badges.add_child(_make_pill("SYNERGY!", SYNERGY_GOLD))

	var icon_wrap: CenterContainer = CenterContainer.new()
	icon_wrap.custom_minimum_size = Vector2(0.0, 68.0)
	icon_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(icon_wrap)

	var icon: TextureRect = TextureRect.new()
	icon.custom_minimum_size = Vector2(58.0, 58.0)
	icon.texture = mod_data.icon_texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_wrap.add_child(icon)

	var title: Label = Label.new()
	title.text = mod_data.display_name
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_color_override("font_color", TEXT_PRIMARY)
	title.add_theme_font_size_override("font_size", 20)
	body.add_child(title)

	var desc: Label = Label.new()
	desc.text = mod_data.description
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc.add_theme_color_override("font_color", TEXT_MUTED)
	desc.add_theme_font_size_override("font_size", 15)
	body.add_child(desc)

	var cta: Label = Label.new()
	cta.text = "TAP TO EQUIP"
	cta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cta.add_theme_color_override("font_color", SYNERGY_GOLD if is_synergy_match else accent)
	cta.add_theme_font_size_override("font_size", 14)
	body.add_child(cta)

	return card


func _make_card_style(bg_color: Color, border_color: Color, border_width: int) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.border_width_left = border_width
	style.border_width_top = border_width
	style.border_width_right = border_width
	style.border_width_bottom = border_width
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_right = 14
	style.corner_radius_bottom_left = 14
	return style


func _make_pill(text_value: String, tint: Color) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(tint.r, tint.g, tint.b, 0.22)
	style.border_color = tint
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_right = 8
	style.corner_radius_bottom_left = 8
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 2.0
	style.content_margin_bottom = 2.0
	panel.add_theme_stylebox_override("panel", style)

	var label: Label = Label.new()
	label.text = text_value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
