class_name UIStyle
extends RefCounted

const DISPLAY_FONT: FontFile = preload("res://assets/fonts/LilitaOne-Regular.ttf")
const BOLD_FONT: FontFile = preload("res://assets/fonts/ChakraPetch-Bold.ttf")
const MED_FONT: FontFile = preload("res://assets/fonts/ChakraPetch-Medium.ttf")
const COIN_ICON: Texture2D = preload("res://assets/sprites/pickups/coin.svg")

const INK: Color = Color("#12162A")
const SHADOW: Color = Color(0.03, 0.04, 0.09, 0.58)
const CREAM: Color = Color("#FFF7E8")
const GOLD: Color = Color("#FFD166")
const GOLD_HOVER: Color = Color("#FFE08A")
const GOLD_LIP: Color = Color("#C97A0A")
const TEAL: Color = Color("#2EC4B6")
const TEAL_HOVER: Color = Color("#45D9CB")
const TEAL_LIP: Color = Color("#147D76")
const CORAL: Color = Color("#FF5C77")
const CORAL_HOVER: Color = Color("#FF7A90")
const CORAL_LIP: Color = Color("#B51F41")
const EMERALD: Color = Color("#4ADE80")
const EMERALD_HOVER: Color = Color("#72F0A0")
const EMERALD_LIP: Color = Color("#1B8A48")
const ORANGE_ACCENT: Color = Color("#FF9F1C")
const HULL_BG: Color = Color("#141B35")
const HULL_LIP: Color = Color("#0A0E1E")
const SLATE_BG: Color = Color(0.094, 0.122, 0.220, 0.94)
const SLATE_HOVER: Color = Color(0.145, 0.188, 0.325, 0.98)
const SLATE_PRESSED: Color = Color(0.068, 0.090, 0.168, 0.98)
const SLATE_BORDER: Color = Color(0.247, 0.314, 0.510, 0.95)
const DISABLED_BG: Color = Color(0.118, 0.145, 0.224, 0.78)
const DISABLED_BORDER: Color = Color(0.180, 0.216, 0.322, 0.80)
const TEXT_MUTED: Color = Color("#8D9BB5")
const COUNTER_BG: Color = Color("#0A0F20")


static func style_display_label(label: Label, font_size: int = 36, color: Color = CREAM, outline_size: int = 8) -> void:
	if label == null:
		return
	label.add_theme_font_override("font", DISPLAY_FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_color_override("font_shadow_color", Color(0.04, 0.05, 0.12, 0.82))
	label.add_theme_constant_override("outline_size", outline_size)
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 4)


static func make_hull_panel(show_cow_spots: bool = true) -> SpaceDairyStyleBox:
	var s: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
	s.kind = SpaceDairyStyleBox.Kind.PANEL_HULL
	s.fill_color = HULL_BG
	s.lip_color = HULL_LIP
	s.border_color = INK
	s.show_cow_spots = show_cow_spots
	s.content_margin_left = 10.0
	s.content_margin_right = 10.0
	s.content_margin_top = 10.0
	s.content_margin_bottom = 14.0
	return s


static func make_chunky_box(bg: Color, lip: Color, border: Color = INK, _radius: int = 12, _border_w: int = 3, _lip_extra: int = 3, pad_x: float = 16.0, pad_y: float = 6.0) -> SpaceDairyStyleBox:
	var s: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
	s.kind = SpaceDairyStyleBox.Kind.CARD_PLATE
	s.fill_color = bg
	s.lip_color = lip
	s.border_color = border
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y + 2.0
	return s


static func _make_primary_box(bg: Color, lip: Color, pressed: bool, pad_x: float = 28.0) -> SpaceDairyStyleBox:
	var s: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
	s.kind = SpaceDairyStyleBox.Kind.BTN_PRIMARY
	s.fill_color = bg
	s.lip_color = lip
	s.border_color = INK
	s.is_pressed = pressed
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = 10.0 if pressed else 6.0
	s.content_margin_bottom = 6.0 if pressed else 10.0
	return s


static func _make_secondary_box(bg: Color, lip: Color, pressed: bool, pad_x: float = 22.0) -> SpaceDairyStyleBox:
	var s: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
	s.kind = SpaceDairyStyleBox.Kind.BTN_SECONDARY
	s.fill_color = bg
	s.lip_color = lip
	s.border_color = INK
	s.is_pressed = pressed
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = 9.0 if pressed else 6.0
	s.content_margin_bottom = 6.0 if pressed else 9.0
	return s


static func _make_quiet_box(bg: Color, border: Color, pressed: bool) -> SpaceDairyStyleBox:
	var s: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
	s.kind = SpaceDairyStyleBox.Kind.BTN_QUIET
	s.fill_color = bg
	s.border_color = border
	s.is_pressed = pressed
	s.content_margin_left = 14.0
	s.content_margin_right = 14.0
	s.content_margin_top = 7.0 if pressed else 6.0
	s.content_margin_bottom = 5.0 if pressed else 6.0
	return s


static func _make_disabled_box(kind: SpaceDairyStyleBox.Kind) -> SpaceDairyStyleBox:
	var s: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
	s.kind = kind
	s.fill_color = DISABLED_BG
	s.border_color = DISABLED_BORDER
	s.lip_color = DISABLED_BORDER
	s.is_disabled = true
	s.content_margin_left = 18.0
	s.content_margin_right = 18.0
	s.content_margin_top = 6.0
	s.content_margin_bottom = 6.0
	return s


static func style_primary(button: Button, _radius: int = 16) -> void:
	if button == null:
		return
	var normal: SpaceDairyStyleBox = _make_primary_box(GOLD, GOLD_LIP, false, 28.0)
	var hover: SpaceDairyStyleBox = _make_primary_box(GOLD_HOVER, GOLD_LIP, false, 28.0)
	var pressed: SpaceDairyStyleBox = _make_primary_box(GOLD_LIP.lightened(0.20), GOLD_LIP, true, 28.0)
	var disabled: SpaceDairyStyleBox = _make_disabled_box(SpaceDairyStyleBox.Kind.BTN_PRIMARY)
	_apply_button_styles(button, normal, hover, pressed, disabled, INK, TEXT_MUTED, DISPLAY_FONT)
	attach_juicy(button)


static func style_secondary(button: Button, _radius: int = 12) -> void:
	if button == null:
		return
	var normal: SpaceDairyStyleBox = _make_secondary_box(TEAL, TEAL_LIP, false, 22.0)
	var hover: SpaceDairyStyleBox = _make_secondary_box(TEAL_HOVER, TEAL_LIP, false, 22.0)
	var pressed: SpaceDairyStyleBox = _make_secondary_box(TEAL_LIP.lightened(0.14), TEAL_LIP, true, 22.0)
	var disabled: SpaceDairyStyleBox = _make_disabled_box(SpaceDairyStyleBox.Kind.BTN_SECONDARY)
	_apply_button_styles(button, normal, hover, pressed, disabled, INK, TEXT_MUTED, BOLD_FONT)
	attach_juicy(button)


static func style_emerald(button: Button, _radius: int = 12) -> void:
	if button == null:
		return
	var normal: SpaceDairyStyleBox = _make_secondary_box(EMERALD, EMERALD_LIP, false, 22.0)
	var hover: SpaceDairyStyleBox = _make_secondary_box(EMERALD_HOVER, EMERALD_LIP, false, 22.0)
	var pressed: SpaceDairyStyleBox = _make_secondary_box(EMERALD_LIP.lightened(0.14), EMERALD_LIP, true, 22.0)
	var disabled: SpaceDairyStyleBox = _make_disabled_box(SpaceDairyStyleBox.Kind.BTN_SECONDARY)
	_apply_button_styles(button, normal, hover, pressed, disabled, INK, TEXT_MUTED, BOLD_FONT)
	attach_juicy(button)


static func style_danger(button: Button, _radius: int = 12) -> void:
	if button == null:
		return
	var normal: SpaceDairyStyleBox = _make_secondary_box(CORAL, CORAL_LIP, false, 22.0)
	var hover: SpaceDairyStyleBox = _make_secondary_box(CORAL_HOVER, CORAL_LIP, false, 22.0)
	var pressed: SpaceDairyStyleBox = _make_secondary_box(CORAL_LIP.lightened(0.10), CORAL_LIP, true, 22.0)
	var disabled: SpaceDairyStyleBox = _make_disabled_box(SpaceDairyStyleBox.Kind.BTN_SECONDARY)
	_apply_button_styles(button, normal, hover, pressed, disabled, CREAM, TEXT_MUTED, BOLD_FONT)
	attach_juicy(button)


static func style_quiet(button: Button, _radius: int = 11) -> void:
	if button == null:
		return
	var normal: SpaceDairyStyleBox = _make_quiet_box(SLATE_BG, SLATE_BORDER, false)
	var hover: SpaceDairyStyleBox = _make_quiet_box(SLATE_HOVER, SLATE_BORDER.lightened(0.18), false)
	var pressed: SpaceDairyStyleBox = _make_quiet_box(SLATE_PRESSED, TEAL, true)
	var disabled: SpaceDairyStyleBox = _make_disabled_box(SpaceDairyStyleBox.Kind.BTN_QUIET)
	_apply_button_styles(button, normal, hover, pressed, disabled, Color("#D8E2F0"), TEXT_MUTED, MED_FONT)
	attach_juicy(button)


static func style_tab(button: Button, is_active: bool, accent: Color = TEAL) -> void:
	if button == null:
		return
	var normal: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
	if is_active:
		normal.kind = SpaceDairyStyleBox.Kind.TAB_ACTIVE
		normal.fill_color = CREAM
		normal.border_color = INK
		normal.accent_color = accent
		normal.content_margin_left = 18.0
		normal.content_margin_right = 18.0
		normal.content_margin_top = 6.0
		normal.content_margin_bottom = 8.0
	else:
		normal.kind = SpaceDairyStyleBox.Kind.TAB_INACTIVE
		normal.fill_color = Color("#121830")
		normal.border_color = SLATE_BORDER
		normal.accent_color = accent
		normal.content_margin_left = 18.0
		normal.content_margin_right = 18.0
		normal.content_margin_top = 9.0
		normal.content_margin_bottom = 5.0
	var hover: SpaceDairyStyleBox = normal.duplicate() as SpaceDairyStyleBox
	if not is_active:
		hover.fill_color = SLATE_HOVER
	var text_col: Color = INK if is_active else Color("#9FB0CC")
	_apply_button_styles(button, normal, hover, hover, normal, text_col, TEXT_MUTED, BOLD_FONT)
	attach_juicy(button)


static func make_counter_pill(border_col: Color = Color(0.24, 0.78, 0.73, 0.72), _radius: int = 18) -> SpaceDairyStyleBox:
	var s: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
	s.kind = SpaceDairyStyleBox.Kind.COUNTER_VIAL
	s.fill_color = COUNTER_BG
	s.border_color = Color(border_col.r, border_col.g, border_col.b, 0.78)
	s.accent_color = border_col
	s.content_margin_left = 14.0
	s.content_margin_right = 14.0
	s.content_margin_top = 5.0
	s.content_margin_bottom = 6.0
	return s


static func make_card_box(bg: Color, border: Color, _border_w: int = 2, _radius: int = 14) -> SpaceDairyStyleBox:
	var s: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
	s.kind = SpaceDairyStyleBox.Kind.CARD_PLATE
	s.fill_color = bg
	s.border_color = border
	s.content_margin_left = 14.0
	s.content_margin_right = 14.0
	s.content_margin_top = 12.0
	s.content_margin_bottom = 12.0
	return s


static func animate_counter(host: Node, from_val: int, to_val: int, on_step: Callable, pop_target: Control = null, duration: float = 0.36) -> Tween:
	if not is_instance_valid(host):
		return null
	if from_val == to_val:
		if on_step.is_valid():
			on_step.call(to_val)
		return null
	var tween: Tween = host.create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_method(func(val: int) -> void:
		if on_step.is_valid():
			on_step.call(val)
	, from_val, to_val, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if pop_target != null:
		pop_control(pop_target, 1.16, 0.24)
	return tween


static func attach_juicy(button: BaseButton) -> void:
	if button == null or button.has_meta(&"juicy_bound"):
		return
	button.set_meta(&"juicy_bound", true)
	button.button_down.connect(_on_juicy_down.bind(button))
	button.button_up.connect(_on_juicy_up.bind(button))
	button.mouse_exited.connect(_on_juicy_reset.bind(button))


static func _on_juicy_down(button: BaseButton) -> void:
	if not is_instance_valid(button) or button.disabled:
		return
	button.pivot_offset = button.size * 0.5
	var tween: Tween = button.create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(button, "scale", Vector2(0.95, 0.92), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


static func _on_juicy_up(button: BaseButton) -> void:
	if not is_instance_valid(button):
		return
	button.pivot_offset = button.size * 0.5
	var tween: Tween = button.create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(button, "scale", Vector2(1.03, 1.03), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", Vector2.ONE, 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func _on_juicy_reset(button: BaseButton) -> void:
	if not is_instance_valid(button) or button.scale == Vector2.ONE:
		return
	button.pivot_offset = button.size * 0.5
	var tween: Tween = button.create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(button, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


static func pop_control(control: Control, peak: float = 1.24, duration: float = 0.22) -> void:
	if not is_instance_valid(control):
		return
	control.pivot_offset = control.size * 0.5
	var tween: Tween = control.create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(control, "scale", Vector2(peak, peak), duration * 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(control, "scale", Vector2.ONE, duration * 0.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


static func spawn_flying_coins(host: Node, from_global: Vector2, to_global: Vector2, count: int = 6, on_arrive: Callable = Callable()) -> void:
	if not is_instance_valid(host):
		return
	var clamped: int = clampi(count, 1, 10)
	for index: int in range(clamped):
		var coin: TextureRect = TextureRect.new()
		coin.texture = COIN_ICON
		coin.custom_minimum_size = Vector2(22.0, 22.0)
		coin.size = Vector2(22.0, 22.0)
		coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		coin.global_position = from_global + Vector2(randf_range(-18.0, 18.0), randf_range(-14.0, 14.0)) - Vector2(11.0, 11.0)
		coin.scale = Vector2(0.4, 0.4)
		coin.pivot_offset = Vector2(11.0, 11.0)
		host.add_child(coin)

		var delay: float = float(index) * 0.045
		var mid: Vector2 = coin.global_position.lerp(to_global - Vector2(11.0, 11.0), 0.45) + Vector2(randf_range(-42.0, 42.0), randf_range(-56.0, -24.0))
		var tween: Tween = coin.create_tween()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_interval(delay)
		tween.set_parallel(true)
		tween.tween_property(coin, "scale", Vector2(1.12, 1.12), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(coin, "global_position", mid, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.chain()
		tween.set_parallel(true)
		tween.tween_property(coin, "global_position", to_global - Vector2(11.0, 11.0), 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tween.tween_property(coin, "scale", Vector2(0.65, 0.65), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		var is_last: bool = index == clamped - 1
		tween.chain().tween_callback(func() -> void:
			if is_instance_valid(coin):
				coin.queue_free()
			if is_last and on_arrive.is_valid():
				on_arrive.call()
		)


static func _apply_button_styles(button: Button, normal: StyleBox, hover: StyleBox, pressed: StyleBox, disabled: StyleBox, text_color: Color, disabled_color: Color, font: FontFile = BOLD_FONT) -> void:
	button.add_theme_font_override("font", font)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_color_override("font_disabled_color", disabled_color)
