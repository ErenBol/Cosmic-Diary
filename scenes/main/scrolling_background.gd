class_name ScrollingBackground
extends Node2D

const BACKGROUND_COLOR: Color = Color("#121629")
const SECTOR_TWO_BACKGROUND: Color = Color("#17142B")
const STAR_COLOR: Color = Color(0.66, 0.71, 0.88, 0.42)
const DUST_COLOR: Color = Color(0.66, 0.71, 0.88, 0.18)
const NEBULA_TEXTURE: Texture2D = preload("res://assets/sprites/background/nebula_blob.svg")
const RINGED_PLANET: Texture2D = preload("res://assets/sprites/background/planet_ringed.svg")
const PASTEL_PLANET: Texture2D = preload("res://assets/sprites/background/planet_pastel.svg")
const ASTEROID_BELT: Texture2D = preload("res://assets/sprites/background/asteroid_belt.svg")
const DUST_SPACING: float = 37.0
const STAR_SPACING: float = 137.0
const PLANET_LOOP_MIN: float = 1800.0
const ASTEROID_LOOP_MIN: float = 1620.0

var _distant_offset: float = 0.0
var _planet_offset: float = 0.0
var _asteroid_offset: float = 0.0
var _dust_offset: float = 0.0
var _sector_two_theme: bool = false


func _ready() -> void:
	refresh_theme()


func refresh_theme() -> void:
	var next_sector_two: bool = _is_sector_two()
	if next_sector_two and not _sector_two_theme:
		_asteroid_offset = 0.0
	_sector_two_theme = next_sector_two
	queue_redraw()


func _process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	_distant_offset = fposmod(_distant_offset + 18.0 * world_delta, STAR_SPACING)
	var viewport_width: float = get_viewport_rect().size.x
	_planet_offset = fposmod(_planet_offset + 34.0 * world_delta, maxf(viewport_width + 520.0, PLANET_LOOP_MIN))
	_asteroid_offset = fposmod(_asteroid_offset + 48.0 * world_delta, maxf(viewport_width + 360.0, ASTEROID_LOOP_MIN))
	_dust_offset = fposmod(_dust_offset + 72.0 * world_delta, DUST_SPACING)
	queue_redraw()


func _draw() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, viewport_size), SECTOR_TWO_BACKGROUND if _sector_two_theme else BACKGROUND_COLOR)
	_draw_distant_layer(viewport_size, _sector_two_theme)
	_draw_planet_layer(viewport_size)
	if _sector_two_theme:
		_draw_asteroid_layer(viewport_size)
	_draw_dust_layer(viewport_size)


func _is_sector_two() -> bool:
	var level_data: LevelData = GameState.get_level_data()
	return GameState.current_level_index >= 3 or (level_data != null and level_data.sector_theme >= 2)


func _draw_distant_layer(viewport_size: Vector2, sector_two: bool) -> void:
	var nebula_size: Vector2 = Vector2(420.0, 230.0)
	var nebula_tint: Color = Color(0.76, 0.66, 0.96, 0.12) if sector_two else Color(0.72, 0.76, 1.0, 0.11)
	var nebula_count: int = ceili(viewport_size.x / 710.0) + 2
	for index: int in range(nebula_count):
		var base_x: float = float(index) * 710.0 - _distant_offset * 1.6
		var nebula_x: float = fposmod(base_x, viewport_size.x + nebula_size.x) - nebula_size.x
		var nebula_y: float = 85.0 + float(index % 2) * 360.0
		draw_texture_rect(NEBULA_TEXTURE, Rect2(Vector2(nebula_x, nebula_y), nebula_size), false, nebula_tint)
	for index: int in range(46):
		var x: float = fposmod(float(index) * 83.0 - _distant_offset, viewport_size.x)
		var y: float = fposmod(float(index) * 127.0 + 31.0, viewport_size.y)
		draw_circle(Vector2(x, y), 1.2, STAR_COLOR)


func _draw_planet_layer(viewport_size: Vector2) -> void:
	var planet_loop: float = maxf(viewport_size.x + 520.0, PLANET_LOOP_MIN)
	var ringed_x: float = fposmod(viewport_size.x + 180.0 - _planet_offset, planet_loop) - 200.0
	var pastel_x: float = fposmod(viewport_size.x * 0.5 - _planet_offset, planet_loop) - 200.0
	draw_texture_rect(RINGED_PLANET, Rect2(Vector2(ringed_x, viewport_size.y * 0.18), Vector2(190.0, 150.0)), false, Color(0.60, 0.66, 0.90, 0.42))
	draw_texture_rect(PASTEL_PLANET, Rect2(Vector2(pastel_x, viewport_size.y * 0.69), Vector2(120.0, 120.0)), false, Color(0.63, 0.69, 0.91, 0.38))


func _draw_asteroid_layer(viewport_size: Vector2) -> void:
	var asteroid_loop: float = maxf(viewport_size.x + 360.0, ASTEROID_LOOP_MIN)
	var specs: Array[Vector4] = [
		Vector4(viewport_size.x * 0.14, viewport_size.y * 0.14, 122.0, 92.0),
		Vector4(viewport_size.x * 0.38, viewport_size.y * 0.46, 98.0, 74.0),
		Vector4(viewport_size.x * 0.62, viewport_size.y * 0.74, 138.0, 104.0),
		Vector4(viewport_size.x * 0.86, viewport_size.y * 0.28, 86.0, 65.0),
	]
	for index: int in range(specs.size()):
		var spec: Vector4 = specs[index]
		var rock_x: float = fposmod(spec.x - _asteroid_offset, asteroid_loop) - 180.0
		var tint: Color = Color(0.70, 0.66, 0.88, 0.34 if index % 2 == 0 else 0.26)
		draw_texture_rect(ASTEROID_BELT, Rect2(Vector2(rock_x, spec.y), Vector2(spec.z, spec.w)), false, tint)


func _draw_dust_layer(viewport_size: Vector2) -> void:
	for index: int in range(70):
		var x: float = fposmod(float(index) * DUST_SPACING - _dust_offset, viewport_size.x)
		var y: float = fposmod(float(index) * 89.0 + 13.0, viewport_size.y)
		draw_circle(Vector2(x, y), 0.8, DUST_COLOR)
