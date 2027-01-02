class_name TutorialOverlay
extends Control

signal sequence_finished(was_skipped: bool)

const DIM_COLOR: Color = Color(0.02, 0.03, 0.08, 0.72)
const CARD_MAX_WIDTH: float = 456.0
const CARD_MIN_HEIGHT: float = 196.0
const SPOTLIGHT_PAD: float = 10.0
const ARROW_GAP: float = 16.0
const ARROW_BOB_AMPLITUDE: float = 7.0
const ARROW_BOB_SPEED: float = 4.5

var _steps: Array[Dictionary] = []
var _current_index: int = -1
var _spotlight_rect: Rect2 = Rect2()
var _has_spotlight: bool = false
var _anim_time: float = 0.0
var _arrow_tip: Vector2 = Vector2.ZERO
var _arrow_dir: Vector2 = Vector2.DOWN

var _card: PanelContainer
var _step_badge: Label
var _title_label: Label
var _body_label: Label
var _next_button: Button
var _skip_button: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	set_process(false)
	_build_card_ui()
	get_viewport().size_changed.connect(_on_viewport_resized)


func _build_card_ui() -> void:
	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(360.0, CARD_MIN_HEIGHT)
	_card.add_theme_stylebox_override("panel", UIStyle.make_hull_panel(true))
	add_child(_card)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_top", 34)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_bottom", 16)
	_card.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	vbox.add_child(header)

	_title_label = Label.new()
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_display_label(_title_label, 28, UIStyle.CREAM, 6)
	header.add_child(_title_label)

	_step_badge = Label.new()
	_step_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_step_badge.add_theme_font_override("font", UIStyle.BOLD_FONT)
	_step_badge.add_theme_font_size_override("font_size", 13)
	_step_badge.add_theme_color_override("font_color", UIStyle.TEAL)
	header.add_child(_step_badge)

	_body_label = Label.new()
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_label.add_theme_font_override("font", UIStyle.MED_FONT)
	_body_label.add_theme_font_size_override("font_size", 17)
	_body_label.add_theme_color_override("font_color", Color("#E2E8F0"))
	vbox.add_child(_body_label)

	var spacer: Control = Control.new()
	spacer.custom_minimum_size = Vector2(0.0, 2.0)
	vbox.add_child(spacer)

	var actions: HBoxContainer = HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	vbox.add_child(actions)

	_skip_button = Button.new()
	_skip_button.custom_minimum_size = Vector2(128.0, 44.0)
	_skip_button.focus_mode = Control.FOCUS_NONE
	_skip_button.text = "Skip Tutorial"
	_skip_button.add_theme_font_size_override("font_size", 14)
	UIStyle.style_quiet(_skip_button)
	_skip_button.pressed.connect(_on_skip_pressed)
	actions.add_child(_skip_button)

	var gap: Control = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(gap)

	_next_button = Button.new()
	_next_button.custom_minimum_size = Vector2(158.0, 48.0)
	_next_button.focus_mode = Control.FOCUS_NONE
	_next_button.text = "NEXT"
	_next_button.add_theme_font_size_override("font_size", 22)
	UIStyle.style_primary(_next_button)
	_next_button.pressed.connect(_on_next_pressed)
	actions.add_child(_next_button)


func start_sequence(steps: Array[Dictionary]) -> void:
	if steps.is_empty():
		return
	_steps = steps
	_current_index = 0
	_anim_time = 0.0
	visible = true
	set_process(true)
	_apply_current_step()


func is_active() -> bool:
	return visible


func advance_step() -> void:
	if not visible:
		return
	_on_next_pressed()


func dismiss_silently() -> void:
	_steps.clear()
	_current_index = -1
	_has_spotlight = false
	visible = false
	set_process(false)
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var key_event: InputEventKey = event as InputEventKey
	if key_event != null and key_event.pressed and not key_event.echo:
		if key_event.physical_keycode == KEY_SPACE or key_event.physical_keycode == KEY_ENTER or key_event.physical_keycode == KEY_KP_ENTER:
			_on_next_pressed()
			get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		return
	_anim_time += delta
	queue_redraw()


func _on_viewport_resized() -> void:
	if visible and _current_index >= 0 and _current_index < _steps.size():
		_layout_current_step()


func _apply_current_step() -> void:
	if _current_index < 0 or _current_index >= _steps.size():
		_finish_sequence(false)
		return
	var step: Dictionary = _steps[_current_index]
	_title_label.text = str(step.get("title", "TIP"))
	_body_label.text = str(step.get("body", ""))
	_step_badge.text = str(step.get("badge", ""))
	_next_button.text = str(step.get("cta", "NEXT"))
	_skip_button.visible = bool(step.get("show_skip", true))
	_layout_current_step()
	UIStyle.pop_control(_card, 1.04, 0.16)
	queue_redraw()


func _layout_current_step() -> void:
	if _current_index < 0 or _current_index >= _steps.size():
		return
	var step: Dictionary = _steps[_current_index]
	var rect_provider: Variant = step.get("rect_provider", Callable())
	var target_global_rect: Rect2 = Rect2()
	if rect_provider is Callable and (rect_provider as Callable).is_valid():
		var raw_rect: Variant = (rect_provider as Callable).call()
		if raw_rect is Rect2:
			target_global_rect = raw_rect

	var viewport_size: Vector2 = get_viewport_rect().size
	var safe: Vector4 = UISafeArea.get_margins(get_viewport())
	var inv: Transform2D = get_global_transform().affine_inverse()

	if target_global_rect.size.x > 2.0 and target_global_rect.size.y > 2.0:
		var local_pos: Vector2 = inv * target_global_rect.position
		var pad: float = float(step.get("pad", SPOTLIGHT_PAD))
		var padded: Rect2 = Rect2(
			local_pos - Vector2(pad, pad),
			target_global_rect.size + Vector2(pad * 2.0, pad * 2.0)
		)
		var clip_bounds: Rect2 = Rect2(Vector2.ZERO, viewport_size)
		_spotlight_rect = padded.intersection(clip_bounds)
		_has_spotlight = _spotlight_rect.size.x > 4.0 and _spotlight_rect.size.y > 4.0
	else:
		_spotlight_rect = Rect2()
		_has_spotlight = false

	var max_w: float = maxf(viewport_size.x - safe.x - safe.z - 40.0, 320.0)
	var card_w: float = minf(CARD_MAX_WIDTH, max_w)
	_card.custom_minimum_size = Vector2(card_w, CARD_MIN_HEIGHT)
	_card.size = Vector2(card_w, maxf(_card.get_combined_minimum_size().y, CARD_MIN_HEIGHT))
	var card_size: Vector2 = _card.size

	var min_x: float = safe.x + 20.0
	var max_x: float = maxf(viewport_size.x - safe.z - 20.0 - card_size.x, min_x)
	var min_y: float = safe.y + 20.0
	var max_y: float = maxf(viewport_size.y - safe.w - 20.0 - card_size.y, min_y)

	var preferred_side: String = str(step.get("card_side", "auto"))
	var card_pos: Vector2 = Vector2((viewport_size.x - card_size.x) * 0.5, (viewport_size.y - card_size.y) * 0.5)

	if _has_spotlight:
		var spot_center: Vector2 = _spotlight_rect.get_center()
		var side: String = preferred_side
		if side == "auto":
			if spot_center.y < viewport_size.y * 0.35:
				side = "below"
			elif spot_center.y > viewport_size.y * 0.65:
				side = "above"
			elif spot_center.x < viewport_size.x * 0.45:
				side = "right"
			else:
				side = "left"

		match side:
			"right":
				card_pos = Vector2(_spotlight_rect.end.x + 74.0, spot_center.y - card_size.y * 0.5)
				_arrow_dir = Vector2.LEFT
				_arrow_tip = Vector2(_spotlight_rect.end.x + ARROW_GAP, spot_center.y)
			"left":
				card_pos = Vector2(_spotlight_rect.position.x - 74.0 - card_size.x, spot_center.y - card_size.y * 0.5)
				_arrow_dir = Vector2.RIGHT
				_arrow_tip = Vector2(_spotlight_rect.position.x - ARROW_GAP, spot_center.y)
			"below":
				card_pos = Vector2(spot_center.x - card_size.x * 0.5, _spotlight_rect.end.y + 72.0)
				_arrow_dir = Vector2.UP
				_arrow_tip = Vector2(clampf(spot_center.x, 48.0, viewport_size.x - 48.0), _spotlight_rect.end.y + ARROW_GAP)
			_:
				var bias_x: float = spot_center.x - card_size.x * 0.5
				if spot_center.x < viewport_size.x * 0.35:
					bias_x = maxf(bias_x, _spotlight_rect.position.x + 40.0)
				elif spot_center.x > viewport_size.x * 0.65:
					bias_x = minf(bias_x, _spotlight_rect.end.x - card_size.x - 40.0)
				card_pos = Vector2(bias_x, _spotlight_rect.position.y - 74.0 - card_size.y)
				_arrow_dir = Vector2.DOWN
				_arrow_tip = Vector2(clampf(spot_center.x, 48.0, viewport_size.x - 48.0), _spotlight_rect.position.y - ARROW_GAP)

	_card.position = Vector2(clampf(card_pos.x, min_x, max_x), clampf(card_pos.y, min_y, max_y))


func _on_next_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_current_index += 1
	if _current_index >= _steps.size():
		_finish_sequence(false)
	else:
		_apply_current_step()


func _on_skip_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_finish_sequence(true)


func _finish_sequence(was_skipped: bool) -> void:
	_steps.clear()
	_current_index = -1
	_has_spotlight = false
	visible = false
	set_process(false)
	queue_redraw()
	sequence_finished.emit(was_skipped)


func _draw() -> void:
	if not visible:
		return
	var full: Vector2 = size
	if full.x <= 2.0 or full.y <= 2.0:
		return

	if not _has_spotlight:
		draw_rect(Rect2(Vector2.ZERO, full), DIM_COLOR, true)
		return

	var r: Rect2 = _spotlight_rect
	# 4-rect dimmed mask leaving a bright unblurred cutout window around the target
	if r.position.y > 0.0:
		draw_rect(Rect2(0.0, 0.0, full.x, r.position.y), DIM_COLOR, true)
	if r.end.y < full.y:
		draw_rect(Rect2(0.0, r.end.y, full.x, full.y - r.end.y), DIM_COLOR, true)
	if r.position.x > 0.0:
		draw_rect(Rect2(0.0, r.position.y, r.position.x, r.size.y), DIM_COLOR, true)
	if r.end.x < full.x:
		draw_rect(Rect2(r.end.x, r.position.y, full.x - r.end.x, r.size.y), DIM_COLOR, true)

	# Pulsing cartoon highlight ring around the spotlight cutout
	var pulse: float = 0.5 + 0.5 * sin(_anim_time * 5.0)
	var expand: float = pulse * 3.0
	var outer_glow: Rect2 = Rect2(r.position - Vector2(expand + 3.0, expand + 3.0), r.size + Vector2((expand + 3.0) * 2.0, (expand + 3.0) * 2.0))
	draw_rect(outer_glow, Color(UIStyle.TEAL.r, UIStyle.TEAL.g, UIStyle.TEAL.b, 0.35 + pulse * 0.25), false, 4.0, true)
	draw_rect(r, UIStyle.CREAM, false, 3.0, true)

	_draw_pointing_arrow()


func _draw_pointing_arrow() -> void:
	var bob: float = (0.5 + 0.5 * sin(_anim_time * ARROW_BOB_SPEED)) * ARROW_BOB_AMPLITUDE
	var dir: Vector2 = _arrow_dir.normalized()
	var perp: Vector2 = Vector2(-dir.y, dir.x)
	var tip: Vector2 = _arrow_tip - dir * bob

	var head_len: float = 20.0
	var head_half_w: float = 17.0
	var shaft_len: float = 22.0
	var shaft_half_w: float = 7.0

	var base_head: Vector2 = tip - dir * head_len
	var shaft_end: Vector2 = base_head - dir * shaft_len

	var pts: PackedVector2Array = PackedVector2Array([
		tip,
		base_head + perp * head_half_w,
		base_head + perp * shaft_half_w,
		shaft_end + perp * shaft_half_w,
		shaft_end - perp * shaft_half_w,
		base_head - perp * shaft_half_w,
		base_head - perp * head_half_w,
	])

	# Thick midnight-ink outline behind cream arrow + teal accent strip
	var outline_pts: PackedVector2Array = PackedVector2Array([
		tip + dir * 3.5,
		base_head + perp * (head_half_w + 3.5) - dir * 1.5,
		base_head + perp * (shaft_half_w + 3.0) - dir * 1.5,
		shaft_end + perp * (shaft_half_w + 3.0) - dir * 3.0,
		shaft_end - perp * (shaft_half_w + 3.0) - dir * 3.0,
		base_head - perp * (shaft_half_w + 3.0) - dir * 1.5,
		base_head - perp * (head_half_w + 3.5) - dir * 1.5,
	])
	draw_colored_polygon(outline_pts, UIStyle.INK)
	draw_colored_polygon(pts, UIStyle.CREAM)

	var inner_head: PackedVector2Array = PackedVector2Array([
		tip - dir * 4.5,
		base_head + perp * (head_half_w - 6.0) + dir * 2.5,
		base_head - perp * (head_half_w - 6.0) + dir * 2.5,
	])
	draw_colored_polygon(inner_head, UIStyle.TEAL)
