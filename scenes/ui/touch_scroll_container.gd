class_name TouchScrollContainer
extends ScrollContainer

const DRAG_THRESHOLD_PX: float = 12.0
const INERTIA_DECAY: float = 7.5

var _pressing: bool = false
var _dragging: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _last_y: float = 0.0
var _scroll_float: float = 0.0
var _velocity_y: float = 0.0


func _ready() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_deadzone = 100000
	prepare_children_for_touch()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_pressing = false
		_dragging = false
		_velocity_y = 0.0


func reset_scroll() -> void:
	_pressing = false
	_dragging = false
	_velocity_y = 0.0
	_scroll_float = 0.0
	scroll_vertical = 0


func prepare_children_for_touch() -> void:
	for child: Node in get_children():
		if child is ScrollBar:
			continue
		_apply_touch_filter_recursive(child)


func _apply_touch_filter_recursive(node: Node) -> void:
	if node is BaseButton:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_PASS
	elif node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child: Node in node.get_children():
		_apply_touch_filter_recursive(child)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if _pressing or absf(_velocity_y) <= 8.0:
		return
	var max_y: float = _get_max_scroll_y()
	_scroll_float += _velocity_y * delta
	if _scroll_float <= 0.0 or _scroll_float >= max_y:
		_scroll_float = clampf(_scroll_float, 0.0, max_y)
		_velocity_y = 0.0
	else:
		_velocity_y *= exp(-INERTIA_DECAY * delta)
	scroll_vertical = int(roundf(_scroll_float))


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		if _pressing or _dragging:
			_pressing = false
			_dragging = false
		return

	var mouse_button: InputEventMouseButton = event as InputEventMouseButton
	if mouse_button != null:
		if mouse_button.button_index == MOUSE_BUTTON_WHEEL_UP or mouse_button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_velocity_y = 0.0
			_scroll_float = float(scroll_vertical)
			return
		if mouse_button.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse_button.pressed:
			var local_pos: Vector2 = get_local_mouse_position()
			if not Rect2(Vector2.ZERO, size).has_point(local_pos):
				return
			var vbar: VScrollBar = get_v_scroll_bar()
			if vbar != null and vbar.visible and vbar.get_rect().has_point(local_pos):
				return
			_pressing = true
			_dragging = false
			_press_pos = local_pos
			_last_y = local_pos.y
			_scroll_float = float(scroll_vertical)
			_velocity_y = 0.0
		elif _pressing:
			var was_dragging: bool = _dragging
			_pressing = false
			_dragging = false
			if was_dragging:
				_cancel_pressed_buttons(self)
				get_viewport().set_input_as_handled()
		return

	var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
	if mouse_motion != null and _pressing:
		var local_pos: Vector2 = get_local_mouse_position()
		var dy: float = local_pos.y - _last_y
		_last_y = local_pos.y
		if not _dragging and local_pos.distance_to(_press_pos) >= DRAG_THRESHOLD_PX:
			_dragging = true
			_cancel_pressed_buttons(self)
		if _dragging:
			var max_y: float = _get_max_scroll_y()
			_scroll_float = clampf(_scroll_float - dy, 0.0, max_y)
			scroll_vertical = int(roundf(_scroll_float))
			var dt: float = maxf(get_process_delta_time(), 0.008)
			_velocity_y = lerpf(_velocity_y, -dy / dt, 0.45)
			get_viewport().set_input_as_handled()


func _get_max_scroll_y() -> float:
	var vbar: VScrollBar = get_v_scroll_bar()
	if vbar != null:
		return maxf(vbar.max_value - vbar.page, 0.0)
	for child: Node in get_children():
		if child is Control and not (child is ScrollBar):
			return maxf((child as Control).size.y - size.y, 0.0)
	return 0.0


func _cancel_pressed_buttons(node: Node) -> void:
	for child: Node in node.get_children():
		if child is BaseButton:
			var btn: BaseButton = child as BaseButton
			if not btn.disabled:
				btn.disabled = true
				btn.disabled = false
		_cancel_pressed_buttons(child)
