class_name ShieldBubble
extends Node2D

const RADIUS_X: float = 68.0
const RADIUS_Y: float = 46.0
const RING_SEGMENTS: int = 44
const POP_DURATION: float = 0.28
const POP_DROPLET_COUNT: int = 10

const FILL_COLOR: Color = Color(0.24, 0.94, 0.85, 0.14)
const BLOOM_COLOR: Color = Color(0.32, 0.96, 0.88, 0.24)
const RIM_COLOR: Color = Color(0.54, 1.0, 0.90, 0.86)
const HIGHLIGHT_COLOR: Color = Color(0.92, 1.0, 0.98, 0.55)
const POP_FLASH_COLOR: Color = Color(0.86, 1.0, 0.96, 1.0)

var _active: bool = false
var _popping: bool = false
var _warning: bool = false
var _elapsed: float = 0.0
var _pop_progress: float = 0.0
var _scale_tween: Tween


func _ready() -> void:
	hide()
	set_process(false)


func set_shield_active(active: bool, immediate: bool = false) -> void:
	if _scale_tween != null and _scale_tween.is_running():
		_scale_tween.kill()
	if active:
		var was_active: bool = _active
		_active = true
		_popping = false
		_warning = false
		_pop_progress = 0.0
		show()
		set_process(true)
		if immediate or was_active:
			scale = Vector2.ONE
		else:
			scale = Vector2(0.45, 0.45)
			_scale_tween = create_tween()
			_scale_tween.tween_property(self, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		queue_redraw()
	else:
		_active = false
		_popping = false
		_warning = false
		_pop_progress = 0.0
		scale = Vector2.ONE
		hide()
		set_process(false)


func set_warning(enabled: bool) -> void:
	_warning = enabled


func pop_shield() -> void:
	if _scale_tween != null and _scale_tween.is_running():
		_scale_tween.kill()
	_active = false
	_popping = true
	_pop_progress = 0.0
	scale = Vector2.ONE
	show()
	set_process(true)
	AudioManager.play_sfx("shield_pop", 0.06, -1.0)
	queue_redraw()


func _process(delta: float) -> void:
	if _popping:
		_pop_progress = minf(_pop_progress + delta / POP_DURATION, 1.0)
		queue_redraw()
		if _pop_progress >= 1.0:
			_popping = false
			hide()
			set_process(false)
		return
	if _active:
		_elapsed += delta
		queue_redraw()


func _draw() -> void:
	if _popping:
		_draw_pop()
		return
	if not _active:
		return
	var pulse: float = 0.5 + 0.5 * sin(_elapsed * 3.6)
	var warn_blink: float = (0.45 + 0.55 * absf(sin(_elapsed * 16.0))) if _warning else 1.0
	var breathe_x: float = RADIUS_X + sin(_elapsed * 3.6) * 1.8
	var breathe_y: float = RADIUS_Y + cos(_elapsed * 3.6) * 1.4
	var outline: PackedVector2Array = _ellipse_points(breathe_x, breathe_y, RING_SEGMENTS)

	var fill: Color = FILL_COLOR
	fill.a = (0.13 + pulse * 0.06) * warn_blink
	draw_colored_polygon(outline, fill)

	var closed: PackedVector2Array = outline.duplicate()
	closed.append(outline[0])
	var bloom: Color = Color(1.0, 0.82, 0.42, 0.28) if _warning else BLOOM_COLOR
	bloom.a = (0.20 + pulse * 0.10) * warn_blink
	draw_polyline(closed, bloom, 7.0, true)

	var rim: Color = Color(1.0, 0.86, 0.48, 0.90) if _warning else RIM_COLOR
	rim.a = (0.78 + pulse * 0.16) * warn_blink
	draw_polyline(closed, rim, 2.4, true)

	# Glossy upper-left balloon reflection arc
	var gloss: PackedVector2Array = PackedVector2Array()
	var gloss_steps: int = 12
	for step: int in range(gloss_steps + 1):
		var frac: float = float(step) / float(gloss_steps)
		var angle: float = lerpf(deg_to_rad(-148.0), deg_to_rad(-98.0), frac)
		gloss.append(Vector2(cos(angle) * (breathe_x * 0.80), sin(angle) * (breathe_y * 0.78)))
	var gloss_col: Color = HIGHLIGHT_COLOR
	gloss_col.a = (0.42 + pulse * 0.18) * warn_blink
	draw_polyline(gloss, gloss_col, 3.6, true)


func _draw_pop() -> void:
	var eased: float = 1.0 - pow(1.0 - _pop_progress, 2.0)
	var alpha: float = maxf(1.0 - _pop_progress, 0.0)
	var expand: float = lerpf(1.0, 1.52, eased)
	var rx: float = RADIUS_X * expand
	var ry: float = RADIUS_Y * expand

	var ring: PackedVector2Array = _ellipse_points(rx, ry, RING_SEGMENTS)
	ring.append(ring[0])
	var ring_color: Color = POP_FLASH_COLOR.lerp(RIM_COLOR, _pop_progress)
	ring_color.a = alpha * 0.92
	draw_polyline(ring, ring_color, lerpf(5.5, 1.2, _pop_progress), true)

	if _pop_progress < 0.35:
		var flash_alpha: float = (1.0 - _pop_progress / 0.35) * 0.32
		var flash_col: Color = POP_FLASH_COLOR
		flash_col.a = flash_alpha
		draw_colored_polygon(_ellipse_points(rx * 0.96, ry * 0.96, 28), flash_col)

	# Radial popping bubble droplets
	for index: int in range(POP_DROPLET_COUNT):
		var angle: float = TAU * float(index) / float(POP_DROPLET_COUNT) + 0.25
		var base_dir: Vector2 = Vector2(cos(angle) * RADIUS_X, sin(angle) * RADIUS_Y)
		var travel: float = lerpf(0.95, 1.72, eased)
		var drop_pos: Vector2 = base_dir * travel
		var drop_radius: float = lerpf(5.2, 1.4, _pop_progress)
		var drop_color: Color = RIM_COLOR
		drop_color.a = alpha * 0.90
		draw_circle(drop_pos, drop_radius, drop_color)


func _ellipse_points(rx: float, ry: float, segments: int) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	points.resize(segments)
	for index: int in range(segments):
		var angle: float = TAU * float(index) / float(segments)
		points[index] = Vector2(cos(angle) * rx, sin(angle) * ry)
	return points
