class_name UIStyle
extends RefCounted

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
const SLATE_BG: Color = Color(0.106, 0.137, 0.243, 0.94)
const SLATE_HOVER: Color = Color(0.153, 0.196, 0.337, 0.98)
const SLATE_PRESSED: Color = Color(0.075, 0.098, 0.180, 0.98)
const SLATE_BORDER: Color = Color(0.247, 0.314, 0.510, 0.95)
const DISABLED_BG: Color = Color(0.125, 0.153, 0.235, 0.72)
const DISABLED_BORDER: Color = Color(0.180, 0.216, 0.322, 0.75)
const TEXT_MUTED: Color = Color("#8D9BB5")
const COUNTER_BG: Color = Color(0.067, 0.086, 0.165, 0.90)


static func make_chunky_box(bg: Color, lip: Color, border: Color = INK, radius: int = 12, border_w: int = 3, lip_extra: int = 3, pad_x: float = 16.0, pad_y: float = 6.0) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left = border_w
	s.border_width_top = border_w
	s.border_width_right = border_w
	s.border_width_bottom = border_w + lip_extra
	if lip_extra > 0:
		s.border_color = border
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y + float(lip_extra) * 0.5
	s.shadow_color = Color(lip.r * 0.35, lip.g * 0.35, lip.b * 0.35, 0.35) if lip_extra > 0 else SHADOW
	s.shadow_size = 4
	s.shadow_offset = Vector2(0.0, 3.0)
	return s


static func _make_bevel_button_box(bg: Color, lip: Color, radius: int, pressed: bool, pad_x: float = 16.0) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = INK if pressed else lip
	s.border_width_left = 3
	s.border_width_right = 3
	s.border_width_top = 4 if pressed else 2
	s.border_width_bottom = 2 if pressed else 6
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = 8.0 if pressed else 5.0
	s.content_margin_bottom = 5.0 if pressed else 8.0
	s.shadow_color = Color(0.02, 0.03, 0.08, 0.55)
	s.shadow_size = 2 if pressed else 6
	s.shadow_offset = Vector2(0.0, 1.0 if pressed else 4.0)
	return s


static func style_primary(button: Button, radius: int = 14) -> void:
	if button == null:
		return
	var normal: StyleBoxFlat = _make_bevel_button_box(GOLD, GOLD_LIP, radius, false, 20.0)
	var hover: StyleBoxFlat = _make_bevel_button_box(GOLD_HOVER, GOLD_LIP, radius, false, 20.0)
	var pressed: StyleBoxFlat = _make_bevel_button_box(GOLD_LIP.lightened(0.18), GOLD_LIP, radius, true, 20.0)
	var disabled: StyleBoxFlat = _make_disabled_box(radius)
	_apply_button_styles(button, normal, hover, pressed, disabled, INK, TEXT_MUTED)
	attach_juicy(button)


static func style_secondary(button: Button, radius: int = 12) -> void:
	if button == null:
		return
	var normal: StyleBoxFlat = _make_bevel_button_box(TEAL, TEAL_LIP, radius, false, 16.0)
	var hover: StyleBoxFlat = _make_bevel_button_box(TEAL_HOVER, TEAL_LIP, radius, false, 16.0)
	var pressed: StyleBoxFlat = _make_bevel_button_box(TEAL_LIP.lightened(0.12), TEAL_LIP, radius, true, 16.0)
	var disabled: StyleBoxFlat = _make_disabled_box(radius)
	_apply_button_styles(button, normal, hover, pressed, disabled, INK, TEXT_MUTED)
	attach_juicy(button)


static func style_emerald(button: Button, radius: int = 12) -> void:
	if button == null:
		return
	var normal: StyleBoxFlat = _make_bevel_button_box(EMERALD, EMERALD_LIP, radius, false, 16.0)
	var hover: StyleBoxFlat = _make_bevel_button_box(EMERALD_HOVER, EMERALD_LIP, radius, false, 16.0)
	var pressed: StyleBoxFlat = _make_bevel_button_box(EMERALD_LIP.lightened(0.14), EMERALD_LIP, radius, true, 16.0)
	var disabled: StyleBoxFlat = _make_disabled_box(radius)
	_apply_button_styles(button, normal, hover, pressed, disabled, INK, TEXT_MUTED)
	attach_juicy(button)


static func style_danger(button: Button, radius: int = 12) -> void:
	if button == null:
		return
	var normal: StyleBoxFlat = _make_bevel_button_box(CORAL, CORAL_LIP, radius, false, 16.0)
	var hover: StyleBoxFlat = _make_bevel_button_box(CORAL_HOVER, CORAL_LIP, radius, false, 16.0)
	var pressed: StyleBoxFlat = _make_bevel_button_box(CORAL_LIP.lightened(0.10), CORAL_LIP, radius, true, 16.0)
	var disabled: StyleBoxFlat = _make_disabled_box(radius)
	_apply_button_styles(button, normal, hover, pressed, disabled, CREAM, TEXT_MUTED)
	attach_juicy(button)


static func style_quiet(button: Button, radius: int = 11) -> void:
	if button == null:
		return
	var normal: StyleBoxFlat = _make_quiet_box(SLATE_BG, SLATE_BORDER, radius)
	var hover: StyleBoxFlat = _make_quiet_box(SLATE_HOVER, SLATE_BORDER.lightened(0.18), radius)
	var pressed: StyleBoxFlat = _make_quiet_box(SLATE_PRESSED, TEAL, radius)
	var disabled: StyleBoxFlat = _make_disabled_box(radius)
	_apply_button_styles(button, normal, hover, pressed, disabled, Color("#D8E2F0"), TEXT_MUTED)
	attach_juicy(button)


static func style_tab(button: Button, is_active: bool, accent: Color = TEAL) -> void:
	if button == null:
		return
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.set_corner_radius_all(11)
	if is_active:
		normal.bg_color = CREAM
		normal.border_color = accent
		normal.border_width_left = 2
		normal.border_width_right = 2
		normal.border_width_top = 2
		normal.border_width_bottom = 5
		normal.shadow_color = Color(0.02, 0.03, 0.08, 0.35)
		normal.shadow_size = 4
		normal.shadow_offset = Vector2(0.0, 2.0)
	else:
		normal.bg_color = Color(0.082, 0.102, 0.188, 0.90)
		normal.border_color = SLATE_BORDER
		normal.set_border_width_all(2)
	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	if not is_active:
		hover.bg_color = SLATE_HOVER
	var text_col: Color = INK if is_active else Color("#9FB0CC")
	_apply_button_styles(button, normal, hover, hover, normal, text_col, TEXT_MUTED)
	attach_juicy(button)


static func make_counter_pill(border_col: Color = Color(1.0, 0.82, 0.42, 0.72), radius: int = 18) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = COUNTER_BG
	s.border_color = border_col
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 12.0
	s.content_margin_right = 12.0
	s.content_margin_top = 4.0
	s.content_margin_bottom = 4.0
	s.shadow_color = Color(0.02, 0.03, 0.08, 0.40)
	s.shadow_size = 4
	s.shadow_offset = Vector2(0.0, 2.0)
	return s


static func make_card_box(bg: Color, border: Color, border_w: int = 2, radius: int = 14) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left = border_w
	s.border_width_top = border_w
	s.border_width_right = border_w
	s.border_width_bottom = border_w + 2
	s.set_corner_radius_all(radius)
	s.content_margin_left = 14.0
	s.content_margin_right = 14.0
	s.content_margin_top = 12.0
	s.content_margin_bottom = 12.0
	s.shadow_color = Color(0.02, 0.03, 0.08, 0.42)
	s.shadow_size = 5
	s.shadow_offset = Vector2(0.0, 3.0)
	return s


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
	tween.tween_property(button, "scale", Vector2(0.94, 0.92), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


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


static func _make_quiet_box(bg: Color, border: Color, radius: int) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left = 2
	s.border_width_top = 2
	s.border_width_right = 2
	s.border_width_bottom = 3
	s.set_corner_radius_all(radius)
	s.content_margin_left = 14.0
	s.content_margin_right = 14.0
	s.content_margin_top = 5.0
	s.content_margin_bottom = 6.0
	return s


static func _make_disabled_box(radius: int) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = DISABLED_BG
	s.border_color = DISABLED_BORDER
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 14.0
	s.content_margin_right = 14.0
	s.content_margin_top = 5.0
	s.content_margin_bottom = 5.0
	return s


static func _apply_button_styles(button: Button, normal: StyleBoxFlat, hover: StyleBoxFlat, pressed: StyleBoxFlat, disabled: StyleBoxFlat, text_color: Color, disabled_color: Color) -> void:
	button.add_theme_font_override("font", BOLD_FONT)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_color_override("font_disabled_color", disabled_color)
