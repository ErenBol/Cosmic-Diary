class_name ScrollingBackground
extends Node2D

const NEBULA_TEXTURE: Texture2D = preload("res://assets/sprites/background/nebula_blob.svg")
const ASTEROID_BELT: Texture2D = preload("res://assets/sprites/background/asteroid_belt.svg")
const CHEDDAR_RING: Texture2D = preload("res://assets/sprites/background/cheddar_ring.svg")
const ICE_CRYSTALS: Texture2D = preload("res://assets/sprites/background/ice_crystals.svg")
const CARAMEL_EMBERS: Texture2D = preload("res://assets/sprites/background/caramel_embers.svg")
const ASTRAL_VORTEX: Texture2D = preload("res://assets/sprites/background/astral_vortex.svg")

const FAR_STAR_LOOP: float = 1280.0
const MID_STAR_LOOP: float = 1280.0
const DUST_SPACING: float = 41.0
const PLANET_LOOP_MIN: float = 1920.0
const FEATURE_LOOP_MIN: float = 1620.0

const SECTOR_THEMES: Array[Dictionary] = [
	{
		"sky_top": Color("#090E20"),
		"sky_mid": Color("#111A36"),
		"sky_bot": Color("#13283F"),
		"band": Color(0.24, 0.78, 0.80, 0.11),
		"nebula": Color(0.42, 0.78, 0.96, 0.14),
		"planet_body": Color("#152A47"),
		"planet_rim": Color("#5EEAD4"),
		"planet_has_ring": true,
		"moon_body": Color("#213054"),
		"moon_rim": Color("#FFF7E8"),
		"star_tint": Color(0.84, 0.93, 1.0, 0.75),
		"dust_tint": Color(0.55, 0.86, 0.92, 0.22),
	},
	{
		"sky_top": Color("#0E0A1D"),
		"sky_mid": Color("#1A1233"),
		"sky_bot": Color("#241740"),
		"band": Color(0.62, 0.45, 0.96, 0.10),
		"nebula": Color(0.68, 0.48, 0.98, 0.15),
		"planet_body": Color("#271A47"),
		"planet_rim": Color("#C4B5FD"),
		"planet_has_ring": true,
		"moon_body": Color("#322252"),
		"moon_rim": Color("#FDE68A"),
		"star_tint": Color(0.90, 0.84, 1.0, 0.75),
		"dust_tint": Color(0.76, 0.64, 0.98, 0.22),
	},
	{
		"sky_top": Color("#160D19"),
		"sky_mid": Color("#261524"),
		"sky_bot": Color("#361E1E"),
		"band": Color(0.98, 0.62, 0.20, 0.11),
		"nebula": Color(1.0, 0.56, 0.20, 0.16),
		"planet_body": Color("#3D1F22"),
		"planet_rim": Color("#FDBA74"),
		"planet_has_ring": true,
		"moon_body": Color("#44281E"),
		"moon_rim": Color("#FDE047"),
		"star_tint": Color(1.0, 0.91, 0.76, 0.78),
		"dust_tint": Color(1.0, 0.74, 0.36, 0.24),
	},
	{
		"sky_top": Color("#06101E"),
		"sky_mid": Color("#0C2036"),
		"sky_bot": Color("#0F2E44"),
		"band": Color(0.22, 0.90, 0.78, 0.12),
		"nebula": Color(0.32, 0.82, 1.0, 0.15),
		"planet_body": Color("#13314A"),
		"planet_rim": Color("#7DD3FC"),
		"planet_has_ring": false,
		"moon_body": Color("#1C4159"),
		"moon_rim": Color("#A7F3D0"),
		"star_tint": Color(0.80, 0.96, 1.0, 0.80),
		"dust_tint": Color(0.56, 0.92, 1.0, 0.24),
	},
	{
		"sky_top": Color("#160A09"),
		"sky_mid": Color("#28130F"),
		"sky_bot": Color("#3D1B12"),
		"band": Color(0.98, 0.42, 0.16, 0.12),
		"nebula": Color(0.98, 0.44, 0.18, 0.16),
		"planet_body": Color("#3B1712"),
		"planet_rim": Color("#FB923C"),
		"planet_has_ring": false,
		"moon_body": Color("#4A2116"),
		"moon_rim": Color("#FCD34D"),
		"star_tint": Color(1.0, 0.84, 0.70, 0.78),
		"dust_tint": Color(1.0, 0.56, 0.24, 0.28),
	},
	{
		"sky_top": Color("#0A061C"),
		"sky_mid": Color("#170F35"),
		"sky_bot": Color("#251548"),
		"band": Color(0.74, 0.48, 1.0, 0.13),
		"nebula": Color(0.68, 0.46, 1.0, 0.17),
		"planet_body": Color("#24144A"),
		"planet_rim": Color("#FCD34D"),
		"planet_has_ring": true,
		"moon_body": Color("#321B5E"),
		"moon_rim": Color("#E9D5FF"),
		"star_tint": Color(0.96, 0.88, 1.0, 0.82),
		"dust_tint": Color(0.98, 0.82, 0.46, 0.26),
	},
]

var _far_offset: float = 0.0
var _mid_offset: float = 0.0
var _planet_offset: float = 0.0
var _feature_offset: float = 0.0
var _dust_offset: float = 0.0
var _anim_elapsed: float = 0.0
var _sector_theme: int = 1
var _difficulty_visual: GameState.Difficulty = GameState.Difficulty.NORMAL


func _ready() -> void:
	refresh_theme()


func set_difficulty_visual(difficulty: GameState.Difficulty) -> void:
	_difficulty_visual = difficulty
	queue_redraw()


func set_hard_mode_visual(enabled: bool) -> void:
	set_difficulty_visual(GameState.Difficulty.HARD if enabled else GameState.Difficulty.NORMAL)


func refresh_theme() -> void:
	var next_sector: int = _get_sector_theme()
	if next_sector != _sector_theme:
		_feature_offset = 0.0
	_sector_theme = next_sector
	queue_redraw()


func _process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	var speed_mult: float = 1.0
	if _difficulty_visual == GameState.Difficulty.HARD:
		speed_mult = 1.35
	elif _difficulty_visual == GameState.Difficulty.EASY:
		speed_mult = 0.82
	var step_delta: float = world_delta * speed_mult
	_anim_elapsed += world_delta
	var viewport_width: float = maxf(get_viewport_rect().size.x, FAR_STAR_LOOP)
	_far_offset = fposmod(_far_offset + 12.0 * step_delta, viewport_width)
	_mid_offset = fposmod(_mid_offset + 28.0 * step_delta, viewport_width)
	_planet_offset = fposmod(_planet_offset + 22.0 * step_delta, maxf(viewport_width + 580.0, PLANET_LOOP_MIN))
	_feature_offset = fposmod(_feature_offset + 52.0 * step_delta, maxf(viewport_width + 400.0, FEATURE_LOOP_MIN))
	_dust_offset = fposmod(_dust_offset + 84.0 * step_delta, DUST_SPACING)
	queue_redraw()


func _draw() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var theme: Dictionary = SECTOR_THEMES[clampi(_sector_theme - 1, 0, SECTOR_THEMES.size() - 1)]
	_draw_sky_gradient(viewport_size, theme)
	_draw_cosmic_band(viewport_size, theme)
	_draw_nebula_clouds(viewport_size, theme)
	_draw_starfield(viewport_size, theme)
	_draw_sector_planets(viewport_size, theme)
	_draw_sector_phenomenon(viewport_size)
	_draw_dust_and_sparks(viewport_size, theme)


func _get_sector_theme() -> int:
	if GameState.endless_mode_active:
		return ((GameState.endless_sector - 1) % 6) + 1
	var level_data: LevelData = GameState.get_level_data()
	if level_data != null and level_data.sector_theme > 0:
		return clampi(level_data.sector_theme, 1, 6)
	return clampi(floori(float(GameState.current_level_index) / 3.0) + 1, 1, 6)


func _draw_sky_gradient(viewport_size: Vector2, theme: Dictionary) -> void:
	var top_col: Color = theme["sky_top"] as Color
	var mid_col: Color = theme["sky_mid"] as Color
	var bot_col: Color = theme["sky_bot"] as Color
	if _difficulty_visual == GameState.Difficulty.HARD:
		top_col = top_col.lerp(Color("#1A0B18"), 0.45)
		mid_col = mid_col.lerp(Color("#240E1E"), 0.45)
		bot_col = bot_col.lerp(Color("#321222"), 0.45)
	elif _difficulty_visual == GameState.Difficulty.EASY:
		top_col = top_col.lerp(Color("#0A1724"), 0.40)
		mid_col = mid_col.lerp(Color("#0F2334"), 0.40)
		bot_col = bot_col.lerp(Color("#132E3B"), 0.40)

	var mid_y: float = viewport_size.y * 0.52
	draw_polygon(
		PackedVector2Array([Vector2(0.0, 0.0), Vector2(viewport_size.x, 0.0), Vector2(viewport_size.x, mid_y), Vector2(0.0, mid_y)]),
		PackedColorArray([top_col, top_col, mid_col, mid_col]),
	)
	draw_polygon(
		PackedVector2Array([Vector2(0.0, mid_y), Vector2(viewport_size.x, mid_y), Vector2(viewport_size.x, viewport_size.y), Vector2(0.0, viewport_size.y)]),
		PackedColorArray([mid_col, mid_col, bot_col, bot_col]),
	)


func _draw_cosmic_band(viewport_size: Vector2, theme: Dictionary) -> void:
	var band_col: Color = theme["band"] as Color
	if _sector_theme == 4:
		# Undulating glacial aurora curtains
		for curtain: int in range(3):
			var base_y: float = viewport_size.y * (0.20 + float(curtain) * 0.24)
			var pts: PackedVector2Array = PackedVector2Array()
			var cols: PackedColorArray = PackedColorArray()
			var segments: int = 8
			for step: int in range(segments + 1):
				var t: float = float(step) / float(segments)
				var x: float = t * viewport_size.x
				var wave: float = sin(t * TAU * 1.4 + _anim_elapsed * 0.65 + float(curtain) * 1.8) * 28.0
				pts.append(Vector2(x, base_y + wave - 34.0))
				cols.append(Color(band_col.r, band_col.g, band_col.b, 0.0))
			for step: int in range(segments, -1, -1):
				var t: float = float(step) / float(segments)
				var x: float = t * viewport_size.x
				var wave: float = sin(t * TAU * 1.4 + _anim_elapsed * 0.65 + float(curtain) * 1.8) * 28.0
				pts.append(Vector2(x, base_y + wave + 34.0))
				cols.append(band_col)
			draw_polygon(pts, cols)
		return

	# Sweeping diagonal cosmic Milky Way / rift ribbon
	var clear_edge: Color = Color(band_col.r, band_col.g, band_col.b, 0.0)
	var drift: float = sin(_anim_elapsed * 0.25) * 18.0
	var y_left: float = viewport_size.y * 0.62 + drift
	var y_right: float = viewport_size.y * 0.26 - drift
	var half_w: float = viewport_size.y * 0.19
	draw_polygon(
		PackedVector2Array([
			Vector2(0.0, y_left - half_w),
			Vector2(viewport_size.x, y_right - half_w),
			Vector2(viewport_size.x, y_right),
			Vector2(0.0, y_left),
		]),
		PackedColorArray([clear_edge, clear_edge, band_col, band_col]),
	)
	draw_polygon(
		PackedVector2Array([
			Vector2(0.0, y_left),
			Vector2(viewport_size.x, y_right),
			Vector2(viewport_size.x, y_right + half_w),
			Vector2(0.0, y_left + half_w),
		]),
		PackedColorArray([band_col, band_col, clear_edge, clear_edge]),
	)


func _draw_nebula_clouds(viewport_size: Vector2, theme: Dictionary) -> void:
	var nebula_tint: Color = theme["nebula"] as Color
	if _difficulty_visual == GameState.Difficulty.HARD:
		nebula_tint = Color(1.0, 0.34, 0.46, 0.16)
	elif _difficulty_visual == GameState.Difficulty.EASY:
		nebula_tint = Color(0.30, 0.88, 0.72, 0.14)
	var nebula_size: Vector2 = Vector2(460.0, 250.0)
	var count: int = ceili(viewport_size.x / 560.0) + 2
	for index: int in range(count):
		var base_x: float = float(index) * 560.0 - _far_offset * 1.4
		var nx: float = fposmod(base_x, viewport_size.x + nebula_size.x) - nebula_size.x
		var ny: float = 40.0 + float(index % 3) * 205.0
		var tint: Color = nebula_tint
		tint.a *= 0.85 if index % 2 == 0 else 1.15
		draw_texture_rect(NEBULA_TEXTURE, Rect2(Vector2(nx, ny), nebula_size), false, tint)


func _draw_starfield(viewport_size: Vector2, theme: Dictionary) -> void:
	var star_tint: Color = theme["star_tint"] as Color
	var width: float = maxf(viewport_size.x, FAR_STAR_LOOP)

	# Far dim stars
	for index: int in range(38):
		var x: float = fposmod(float(index) * 97.0 + 19.0 - _far_offset, width)
		var y: float = fposmod(float(index) * 139.0 + 23.0, viewport_size.y)
		var col: Color = star_tint
		col.a = 0.24 + float(index % 4) * 0.08
		draw_circle(Vector2(x, y), 1.1, col)

	# Mid twinkling stars
	for index: int in range(30):
		var x: float = fposmod(float(index) * 113.0 + 47.0 - _mid_offset, width)
		var y: float = fposmod(float(index) * 173.0 + 41.0, viewport_size.y)
		var twinkle: float = 0.55 + 0.45 * sin(_anim_elapsed * (1.8 + float(index % 4) * 0.45) + float(index) * 1.7)
		if _difficulty_visual == GameState.Difficulty.HARD:
			var streak_col: Color = Color(1.0, 0.78, 0.74, 0.34 + twinkle * 0.28)
			draw_line(Vector2(x, y), Vector2(x + 12.0 + float(index % 3) * 5.0, y), streak_col, 1.4, true)
		else:
			var col: Color = Color(0.76, 0.96, 0.88, 0.32 + twinkle * 0.44) if _difficulty_visual == GameState.Difficulty.EASY else Color(star_tint.r, star_tint.g, star_tint.b, 0.30 + twinkle * 0.48)
			draw_circle(Vector2(x, y), 1.45 + float(index % 2) * 0.45, col)

	# Hero bright cross-glint stars
	for index: int in range(9):
		var x: float = fposmod(float(index) * 199.0 + 83.0 - _mid_offset * 1.2, width)
		var y: float = fposmod(float(index) * 211.0 + 67.0, viewport_size.y)
		var glint: float = 0.5 + 0.5 * sin(_anim_elapsed * 2.4 + float(index) * 2.3)
		var arm: float = 3.5 + glint * 3.5
		var gcol: Color = Color(1.0, 0.98, 0.94, 0.36 + glint * 0.40)
		draw_line(Vector2(x - arm, y), Vector2(x + arm, y), gcol, 1.2, true)
		draw_line(Vector2(x, y - arm), Vector2(x, y + arm), gcol, 1.2, true)
		draw_circle(Vector2(x, y), 1.6, gcol)


func _draw_sector_planets(viewport_size: Vector2, theme: Dictionary) -> void:
	var planet_loop: float = maxf(viewport_size.x + 580.0, PLANET_LOOP_MIN)
	var main_x: float = fposmod(viewport_size.x + 140.0 - _planet_offset, planet_loop) - 240.0
	var main_pos: Vector2 = Vector2(main_x, viewport_size.y * 0.24)
	var main_r: float = 76.0
	var body_col: Color = theme["planet_body"] as Color
	var rim_col: Color = theme["planet_rim"] as Color
	var has_ring: bool = bool(theme["planet_has_ring"])

	# Soft atmospheric halo
	var halo: Color = rim_col
	halo.a = 0.11
	draw_circle(main_pos, main_r + 18.0, halo)
	halo.a = 0.18
	draw_circle(main_pos, main_r + 7.0, halo)

	# Shaded planet sphere + crescent rim light
	var body_draw: Color = body_col
	body_draw.a = 0.72
	draw_circle(main_pos, main_r, body_draw)
	var rim_arc: Color = rim_col
	rim_arc.a = 0.58
	draw_arc(main_pos, main_r - 1.5, -PI * 0.72, PI * 0.25, 36, rim_arc, 4.5, true)

	if has_ring:
		var ring_pts: PackedVector2Array = PackedVector2Array()
		for step: int in range(37):
			var a: float = lerpf(-0.25, PI + 0.25, float(step) / 36.0)
			var rx: float = cos(a) * (main_r * 1.68)
			var ry: float = sin(a) * (main_r * 0.36)
			var rotated: Vector2 = Vector2(rx, ry).rotated(-0.24)
			ring_pts.append(main_pos + rotated)
		var ring_col: Color = rim_col
		ring_col.a = 0.34
		draw_polyline(ring_pts, ring_col, 7.0, true)
		ring_col.a = 0.55
		draw_polyline(ring_pts, ring_col, 2.2, true)

	# Distant secondary moon
	var moon_x: float = fposmod(viewport_size.x * 0.45 - _planet_offset * 0.72, planet_loop) - 180.0
	var moon_pos: Vector2 = Vector2(moon_x, viewport_size.y * 0.76)
	var moon_r: float = 38.0
	var moon_body: Color = theme["moon_body"] as Color
	moon_body.a = 0.65
	var moon_rim: Color = theme["moon_rim"] as Color
	moon_rim.a = 0.45
	draw_circle(moon_pos, moon_r + 6.0, Color(moon_rim.r, moon_rim.g, moon_rim.b, 0.12))
	draw_circle(moon_pos, moon_r, moon_body)
	draw_arc(moon_pos, moon_r - 1.0, -PI * 0.65, PI * 0.2, 24, moon_rim, 3.0, true)


func _draw_sector_phenomenon(viewport_size: Vector2) -> void:
	var loop_w: float = maxf(viewport_size.x + 400.0, FEATURE_LOOP_MIN)
	match _sector_theme:
		2:
			var specs: Array[Vector4] = [
				Vector4(viewport_size.x * 0.14, viewport_size.y * 0.14, 128.0, 96.0),
				Vector4(viewport_size.x * 0.40, viewport_size.y * 0.48, 96.0, 72.0),
				Vector4(viewport_size.x * 0.66, viewport_size.y * 0.74, 142.0, 108.0),
				Vector4(viewport_size.x * 0.88, viewport_size.y * 0.28, 88.0, 66.0),
			]
			for index: int in range(specs.size()):
				var spec: Vector4 = specs[index]
				var rx: float = fposmod(spec.x - _feature_offset, loop_w) - 180.0
				var tint: Color = Color(0.76, 0.68, 0.94, 0.34 if index % 2 == 0 else 0.24)
				draw_texture_rect(ASTEROID_BELT, Rect2(Vector2(rx, spec.y), Vector2(spec.z, spec.w)), false, tint)
		3:
			_draw_feature_pair(viewport_size, CHEDDAR_RING, Color(1.0, 0.68, 0.26, 0.30), loop_w)
		4:
			_draw_feature_pair(viewport_size, ICE_CRYSTALS, Color(0.45, 0.88, 1.0, 0.28), loop_w)
		5:
			_draw_feature_pair(viewport_size, CARAMEL_EMBERS, Color(1.0, 0.56, 0.22, 0.34), loop_w)
		6:
			_draw_feature_pair(viewport_size, ASTRAL_VORTEX, Color(0.78, 0.60, 1.0, 0.30), loop_w)


func _draw_feature_pair(viewport_size: Vector2, texture: Texture2D, tint: Color, loop_w: float) -> void:
	var x1: float = fposmod(viewport_size.x + 120.0 - _feature_offset * 0.70, loop_w) - 240.0
	var x2: float = fposmod(viewport_size.x * 0.45 - _feature_offset * 0.55, loop_w) - 240.0
	draw_texture_rect(texture, Rect2(Vector2(x1, viewport_size.y * 0.28), Vector2(240.0, 190.0)), false, tint)
	var back_tint: Color = tint
	back_tint.a *= 0.65
	draw_texture_rect(texture, Rect2(Vector2(x2, viewport_size.y * 0.62), Vector2(180.0, 142.0)), false, back_tint)


func _draw_dust_and_sparks(viewport_size: Vector2, theme: Dictionary) -> void:
	var dust_tint: Color = theme["dust_tint"] as Color
	if _difficulty_visual == GameState.Difficulty.HARD:
		dust_tint = Color(1.0, 0.58, 0.64, 0.26)
	elif _difficulty_visual == GameState.Difficulty.EASY:
		dust_tint = Color(0.54, 0.90, 0.78, 0.22)

	for index: int in range(60):
		var x: float = fposmod(float(index) * DUST_SPACING - _dust_offset, viewport_size.x)
		var base_y: float = fposmod(float(index) * 89.0 + 13.0, viewport_size.y)
		if _sector_theme == 5:
			# Rising warm forge ember sparks
			var ey: float = fposmod(base_y - _anim_elapsed * (26.0 + float(index % 3) * 12.0), viewport_size.y)
			var ember_col: Color = Color(1.0, 0.68, 0.26, 0.22 + float(index % 3) * 0.10)
			draw_circle(Vector2(x, ey), 1.3 + float(index % 2) * 0.6, ember_col)
		elif _difficulty_visual == GameState.Difficulty.HARD:
			draw_line(Vector2(x, base_y), Vector2(x + 6.0, base_y), dust_tint, 1.1, true)
		else:
			draw_circle(Vector2(x, base_y), 0.95 + float(index % 2) * 0.35, dust_tint)
