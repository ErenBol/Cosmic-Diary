class_name UISafeArea
extends RefCounted

const MAX_INSET_RATIO: float = 0.25


## Returns safe-area insets in viewport coordinates as Vector4(left, top, right, bottom).
## Returns Vector4.ZERO on desktop/headless or when DisplayServer reports invalid bounds.
static func get_margins(viewport: Viewport) -> Vector4:
	if viewport == null or DisplayServer.get_name() == "headless":
		return Vector4.ZERO
	var os_name: String = OS.get_name()
	if os_name != "Android" and os_name != "iOS":
		return Vector4.ZERO

	var safe_area: Rect2i = DisplayServer.get_display_safe_area()
	var window_size: Vector2i = DisplayServer.window_get_size()
	var viewport_size: Vector2 = viewport.get_visible_rect().size
	if window_size.x <= 0 or window_size.y <= 0:
		return Vector4.ZERO
	if safe_area.size.x <= 0 or safe_area.size.y <= 0:
		return Vector4.ZERO
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return Vector4.ZERO

	var scale_x: float = float(window_size.x) / viewport_size.x
	var scale_y: float = float(window_size.y) / viewport_size.y
	var uniform_scale: float = minf(scale_x, scale_y)
	if uniform_scale <= 0.0:
		return Vector4.ZERO

	var rendered_size: Vector2 = viewport_size * uniform_scale
	var rendered_origin: Vector2 = (Vector2(window_size) - rendered_size) * 0.5
	var rendered_end: Vector2 = rendered_origin + rendered_size

	var inset_left_px: float = maxf(float(safe_area.position.x) - rendered_origin.x, 0.0)
	var inset_top_px: float = maxf(float(safe_area.position.y) - rendered_origin.y, 0.0)
	var inset_right_px: float = maxf(rendered_end.x - float(safe_area.end.x), 0.0)
	var inset_bottom_px: float = maxf(rendered_end.y - float(safe_area.end.y), 0.0)

	var max_x: float = viewport_size.x * MAX_INSET_RATIO
	var max_y: float = viewport_size.y * MAX_INSET_RATIO
	return Vector4(
		clampf(inset_left_px / uniform_scale, 0.0, max_x),
		clampf(inset_top_px / uniform_scale, 0.0, max_y),
		clampf(inset_right_px / uniform_scale, 0.0, max_x),
		clampf(inset_bottom_px / uniform_scale, 0.0, max_y),
	)


static func apply_to_margin_container(container: MarginContainer, base_margins: Vector4, viewport: Viewport) -> void:
	if container == null:
		return
	var safe: Vector4 = get_margins(viewport)
	container.add_theme_constant_override("margin_left", int(roundf(base_margins.x + safe.x)))
	container.add_theme_constant_override("margin_top", int(roundf(base_margins.y + safe.y)))
	container.add_theme_constant_override("margin_right", int(roundf(base_margins.z + safe.z)))
	container.add_theme_constant_override("margin_bottom", int(roundf(base_margins.w + safe.w)))
