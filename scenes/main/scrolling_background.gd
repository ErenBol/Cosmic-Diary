class_name ScrollingBackground
extends Node2D

const BACKGROUND_COLOR: Color = Color("#121629")
const SECTOR_TWO_BACKGROUND: Color = Color("#17142B")
const SECTOR_THREE_BACKGROUND: Color = Color("#221626")
const SECTOR_FOUR_BACKGROUND: Color = Color("#0E1C2D")
const SECTOR_FIVE_BACKGROUND: Color = Color("#241412")
const SECTOR_SIX_BACKGROUND: Color = Color("#140F29")
const EASY_MODE_BACKGROUND: Color = Color("#101A2B")
const HARD_MODE_BACKGROUND: Color = Color("#161124")
const STAR_COLOR: Color = Color(0.66, 0.71, 0.88, 0.42)
const EASY_STAR_COLOR: Color = Color(0.76, 0.96, 0.88, 0.56)
const HARD_STAR_COLOR: Color = Color(1.0, 0.78, 0.74, 0.58)
const DUST_COLOR: Color = Color(0.66, 0.71, 0.88, 0.18)
const EASY_DUST_COLOR: Color = Color(0.54, 0.90, 0.78, 0.20)
const HARD_DUST_COLOR: Color = Color(1.0, 0.58, 0.64, 0.24)
const NEBULA_TEXTURE: Texture2D = preload("res://assets/sprites/background/nebula_blob.svg")
const RINGED_PLANET: Texture2D = preload("res://assets/sprites/background/planet_ringed.svg")
const PASTEL_PLANET: Texture2D = preload("res://assets/sprites/background/planet_pastel.svg")
const ASTEROID_BELT: Texture2D = preload("res://assets/sprites/background/asteroid_belt.svg")
const CHEDDAR_RING: Texture2D = preload("res://assets/sprites/background/cheddar_ring.svg")
const ICE_CRYSTALS: Texture2D = preload("res://assets/sprites/background/ice_crystals.svg")
const CARAMEL_EMBERS: Texture2D = preload("res://assets/sprites/background/caramel_embers.svg")
const ASTRAL_VORTEX: Texture2D = preload("res://assets/sprites/background/astral_vortex.svg")
const DUST_SPACING: float = 37.0
const STAR_SPACING: float = 137.0
const PLANET_LOOP_MIN: float = 1800.0
const ASTEROID_LOOP_MIN: float = 1620.0

var _distant_offset: float = 0.0
var _planet_offset: float = 0.0
var _asteroid_offset: float = 0.0
var _dust_offset: float = 0.0
var _sector_theme: int = 1
var _difficulty_visual: GameState.Difficulty = GameState.Difficulty.NORMAL
var _star_anim_elapsed: float = 0.0


func _ready() -> void:
	refresh_theme()


func set_difficulty_visual(difficulty: GameState.Difficulty) -> void:
	_difficulty_visual = difficulty
	queue_redraw()


func set_hard_mode_visual(enabled: bool) -> void:
	set_difficulty_visual(GameState.Difficulty.HARD if enabled else GameState.Difficulty.NORMAL)


func refresh_theme() -> void:
	var next_sector: int = _get_sector_theme()
	if next_sector == 2 and _sector_theme != 2:
		_asteroid_offset = 0.0
	_sector_theme = next_sector
	queue_redraw()


func _process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	var speed_mult: float = 1.0
	if _difficulty_visual == GameState.Difficulty.HARD:
		speed_mult = 1.35
	elif _difficulty_visual == GameState.Difficulty.EASY:
		speed_mult = 0.80
	var step_delta: float = world_delta * speed_mult
	if _difficulty_visual != GameState.Difficulty.NORMAL:
		_star_anim_elapsed += delta
	_distant_offset = fposmod(_distant_offset + 18.0 * step_delta, STAR_SPACING)
	var viewport_width: float = get_viewport_rect().size.x
	_planet_offset = fposmod(_planet_offset + 34.0 * step_delta, maxf(viewport_width + 520.0, PLANET_LOOP_MIN))
	_asteroid_offset = fposmod(_asteroid_offset + 48.0 * step_delta, maxf(viewport_width + 360.0, ASTEROID_LOOP_MIN))
	_dust_offset = fposmod(_dust_offset + 72.0 * step_delta, DUST_SPACING)
	queue_redraw()


func _draw() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var sector_color: Color = BACKGROUND_COLOR
	match _sector_theme:
		2: sector_color = SECTOR_TWO_BACKGROUND
		3: sector_color = SECTOR_THREE_BACKGROUND
		4: sector_color = SECTOR_FOUR_BACKGROUND
		5: sector_color = SECTOR_FIVE_BACKGROUND
		6: sector_color = SECTOR_SIX_BACKGROUND
	var bg_color: Color = sector_color
	if _difficulty_visual == GameState.Difficulty.HARD:
		bg_color = HARD_MODE_BACKGROUND
	elif _difficulty_visual == GameState.Difficulty.EASY:
		bg_color = EASY_MODE_BACKGROUND
	draw_rect(Rect2(Vector2.ZERO, viewport_size), bg_color)
	_draw_distant_layer(viewport_size, _sector_theme)
	_draw_planet_layer(viewport_size)
	if _sector_theme == 2:
		_draw_asteroid_layer(viewport_size)
	elif _sector_theme == 3:
		_draw_sector_feature(viewport_size, CHEDDAR_RING, Color(1.0, 0.66, 0.24, 0.30))
	elif _sector_theme == 4:
		_draw_sector_feature(viewport_size, ICE_CRYSTALS, Color(0.35, 0.82, 1.0, 0.25))
	elif _sector_theme == 5:
		_draw_sector_feature(viewport_size, CARAMEL_EMBERS, Color(1.0, 0.56, 0.24, 0.30))
	elif _sector_theme == 6:
		_draw_sector_feature(viewport_size, ASTRAL_VORTEX, Color(0.70, 0.55, 1.0, 0.28))
	_draw_dust_layer(viewport_size)


func _get_sector_theme() -> int:
	if GameState.endless_mode_active:
		return ((GameState.endless_sector - 1) % 6) + 1
	var level_data: LevelData = GameState.get_level_data()
	if level_data != null and level_data.sector_theme > 0:
		return level_data.sector_theme
	return floori(float(GameState.current_level_index) / 3.0) + 1


func _draw_distant_layer(viewport_size: Vector2, sector_theme: int) -> void:
	var nebula_size: Vector2 = Vector2(420.0, 230.0)
	var sector_tint: Color = Color(0.72, 0.76, 1.0, 0.11)
	match sector_theme:
		2: sector_tint = Color(0.76, 0.66, 0.96, 0.12)
		3: sector_tint = Color(1.0, 0.58, 0.20, 0.16)
		4: sector_tint = Color(0.34, 0.82, 1.0, 0.15)
		5: sector_tint = Color(0.98, 0.45, 0.20, 0.16)
		6: sector_tint = Color(0.68, 0.50, 0.98, 0.16)
	var nebula_tint: Color = sector_tint
	if _difficulty_visual == GameState.Difficulty.HARD:
		nebula_tint = Color(1.0, 0.36, 0.48, 0.16)
	elif _difficulty_visual == GameState.Difficulty.EASY:
		nebula_tint = Color(0.32, 0.86, 0.72, 0.14)
	var nebula_count: int = ceili(viewport_size.x / 710.0) + 2
	for index: int in range(nebula_count):
		var base_x: float = float(index) * 710.0 - _distant_offset * 1.6
		var nebula_x: float = fposmod(base_x, viewport_size.x + nebula_size.x) - nebula_size.x
		var nebula_y: float = 85.0 + float(index % 2) * 360.0
		draw_texture_rect(NEBULA_TEXTURE, Rect2(Vector2(nebula_x, nebula_y), nebula_size), false, nebula_tint)
	for index: int in range(46):
		var x: float = fposmod(float(index) * 83.0 - _distant_offset, viewport_size.x)
		var y: float = fposmod(float(index) * 127.0 + 31.0, viewport_size.y)
		if _difficulty_visual == GameState.Difficulty.HARD:
			var streak_len: float = 10.0 + float(index % 3) * 6.0
			var streak_color: Color = HARD_STAR_COLOR
			streak_color.a = 0.34 + float(index % 4) * 0.09
			draw_line(Vector2(x, y), Vector2(x + streak_len, y), streak_color, 1.4, true)
		elif _difficulty_visual == GameState.Difficulty.EASY:
			var twinkle: float = 0.5 + 0.5 * sin(_star_anim_elapsed * 2.2 + float(index) * 1.1)
			var star_color: Color = EASY_STAR_COLOR
			star_color.a = 0.28 + twinkle * 0.38
			draw_circle(Vector2(x, y), 1.35, star_color)
		else:
			draw_circle(Vector2(x, y), 1.2, STAR_COLOR)


func _draw_sector_feature(viewport_size: Vector2, texture: Texture2D, tint: Color) -> void:
	var feature_x: float = fposmod(viewport_size.x + 160.0 - _asteroid_offset * 0.65, viewport_size.x + 420.0) - 240.0
	draw_texture_rect(texture, Rect2(Vector2(feature_x, viewport_size.y * 0.35), Vector2(240.0, 190.0)), false, tint)


func _draw_planet_layer(viewport_size: Vector2) -> void:
	var planet_loop: float = maxf(viewport_size.x + 520.0, PLANET_LOOP_MIN)
	var ringed_x: float = fposmod(viewport_size.x + 180.0 - _planet_offset, planet_loop) - 200.0
	var pastel_x: float = fposmod(viewport_size.x * 0.5 - _planet_offset, planet_loop) - 200.0
	var ringed_tint: Color = Color(0.60, 0.66, 0.90, 0.42)
	var pastel_tint: Color = Color(0.63, 0.69, 0.91, 0.38)
	draw_texture_rect(RINGED_PLANET, Rect2(Vector2(ringed_x, viewport_size.y * 0.18), Vector2(190.0, 150.0)), false, ringed_tint)
	draw_texture_rect(PASTEL_PLANET, Rect2(Vector2(pastel_x, viewport_size.y * 0.69), Vector2(120.0, 120.0)), false, pastel_tint)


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
	var dust_tint: Color = DUST_COLOR
	var dust_radius: float = 0.8
	if _difficulty_visual == GameState.Difficulty.HARD:
		dust_tint = HARD_DUST_COLOR
		dust_radius = 1.0
	elif _difficulty_visual == GameState.Difficulty.EASY:
		dust_tint = EASY_DUST_COLOR
		dust_radius = 0.9
	for index: int in range(70):
		var x: float = fposmod(float(index) * DUST_SPACING - _dust_offset, viewport_size.x)
		var y: float = fposmod(float(index) * 89.0 + 13.0, viewport_size.y)
		if _difficulty_visual == GameState.Difficulty.HARD:
			draw_line(Vector2(x, y), Vector2(x + 5.0, y), dust_tint, 1.0, true)
		else:
			draw_circle(Vector2(x, y), dust_radius, dust_tint)
