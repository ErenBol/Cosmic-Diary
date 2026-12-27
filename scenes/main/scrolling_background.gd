extends Node2D

const BACKGROUND_COLOR: Color = Color(0.045, 0.062, 0.09)
const GRID_COLOR: Color = Color(0.095, 0.129, 0.17)
const GRID_SPACING: float = 64.0
const SCROLL_SPEED: float = 160.0

var _offset: float = 0.0


func _process(delta: float) -> void:
	_offset = fposmod(_offset + SCROLL_SPEED * TimeManager.get_world_delta(delta), GRID_SPACING)
	queue_redraw()


func _draw() -> void:
	var size: Vector2 = get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND_COLOR)

	var x: float = GRID_SPACING - _offset
	while x < size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, size.y), GRID_COLOR, 1.0)
		x += GRID_SPACING

	var y: float = GRID_SPACING
	while y < size.y:
		draw_line(Vector2(0.0, y), Vector2(size.x, y), GRID_COLOR, 1.0)
		y += GRID_SPACING
