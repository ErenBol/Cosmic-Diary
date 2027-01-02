class_name ScrollingBackground
extends Node2D

const FAR_STAR_LOOP: float = 1280.0
const DUST_SPACING: float = 43.0

const SECTOR_THEMES: Array[Dictionary] = [
	{
		"sky_top": Color("#090E20"),
		"sky_mid": Color("#111A36"),
		"sky_bot": Color("#13283F"),
		"band": Color(0.24, 0.78, 0.80, 0.11),
		"band_sub": Color(0.95, 0.92, 0.82, 0.06),
		"star_tint": Color(0.84, 0.93, 1.0, 0.78),
		"dust_tint": Color(0.55, 0.86, 0.92, 0.22),
	},
	{
		"sky_top": Color("#0E0A1D"),
		"sky_mid": Color("#1A1233"),
		"sky_bot": Color("#241740"),
		"band": Color(0.62, 0.45, 0.96, 0.11),
		"band_sub": Color(0.88, 0.74, 1.0, 0.06),
		"star_tint": Color(0.90, 0.84, 1.0, 0.78),
		"dust_tint": Color(0.76, 0.64, 0.98, 0.22),
	},
	{
		"sky_top": Color("#160D19"),
		"sky_mid": Color("#261524"),
		"sky_bot": Color("#361E1E"),
		"band": Color(0.98, 0.62, 0.20, 0.11),
		"band_sub": Color(1.0, 0.84, 0.42, 0.06),
		"star_tint": Color(1.0, 0.91, 0.76, 0.80),
		"dust_tint": Color(1.0, 0.74, 0.36, 0.24),
	},
	{
		"sky_top": Color("#06101E"),
		"sky_mid": Color("#0C2036"),
		"sky_bot": Color("#0F2E44"),
		"band": Color(0.22, 0.90, 0.78, 0.12),
		"band_sub": Color(0.45, 0.82, 1.0, 0.07),
		"star_tint": Color(0.80, 0.96, 1.0, 0.82),
		"dust_tint": Color(0.56, 0.92, 1.0, 0.24),
	},
	{
		"sky_top": Color("#160A09"),
		"sky_mid": Color("#28130F"),
		"sky_bot": Color("#3D1B12"),
		"band": Color(0.98, 0.42, 0.16, 0.12),
		"band_sub": Color(1.0, 0.70, 0.28, 0.07),
		"star_tint": Color(1.0, 0.84, 0.70, 0.80),
		"dust_tint": Color(1.0, 0.56, 0.24, 0.26),
	},
	{
		"sky_top": Color("#0A061C"),
		"sky_mid": Color("#170F35"),
		"sky_bot": Color("#251548"),
		"band": Color(0.74, 0.48, 1.0, 0.13),
		"band_sub": Color(1.0, 0.84, 0.45, 0.07),
		"star_tint": Color(0.96, 0.88, 1.0, 0.84),
		"dust_tint": Color(0.98, 0.82, 0.46, 0.26),
	},
	{
		"sky_top": Color("#061816"), "sky_mid": Color("#0D2B24"), "sky_bot": Color("#123C2F"),
		"band": Color(0.12, 0.78, 0.49, 0.13), "band_sub": Color(0.66, 1.0, 0.75, 0.07),
		"star_tint": Color(0.70, 1.0, 0.82, 0.84), "dust_tint": Color(0.30, 0.90, 0.57, 0.25),
	},
	{
		"sky_top": Color("#120616"), "sky_mid": Color("#200B24"), "sky_bot": Color("#2E1028"),
		"band": Color(0.96, 0.24, 0.37, 0.14), "band_sub": Color(1.0, 0.72, 0.28, 0.08),
		"star_tint": Color(1.0, 0.78, 0.70, 0.84), "dust_tint": Color(1.0, 0.38, 0.33, 0.26),
	},
]

var _far_offset: float = 0.0
var _mid_offset: float = 0.0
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
	_sector_theme = _get_sector_theme()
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
	_dust_offset = fposmod(_dust_offset + 76.0 * step_delta, DUST_SPACING)
	queue_redraw()


func _draw() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var theme: Dictionary = SECTOR_THEMES[clampi(_sector_theme - 1, 0, SECTOR_THEMES.size() - 1)]
	_draw_sky_gradient(viewport_size, theme)
	_draw_cosmic_band(viewport_size, theme)
	_draw_starfield(viewport_size, theme)
	_draw_dust_and_sparks(viewport_size, theme)


func _get_sector_theme() -> int:
	if GameState.endless_mode_active:
		return ((GameState.endless_sector - 1) % 8) + 1
	var level_data: LevelData = GameState.get_level_data()
	if level_data != null and level_data.sector_theme > 0:
		return clampi(level_data.sector_theme, 1, 8)
	return clampi(floori(float(GameState.current_level_index) / 3.0) + 1, 1, 8)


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
	var sub_col: Color = theme["band_sub"] as Color
	if _difficulty_visual == GameState.Difficulty.HARD:
		band_col = Color(1.0, 0.34, 0.48, 0.11)
	elif _difficulty_visual == GameState.Difficulty.EASY:
		band_col = Color(0.28, 0.88, 0.72, 0.11)

	if _sector_theme == 4:
		for curtain: int in range(3):
			var base_y: float = viewport_size.y * (0.20 + float(curtain) * 0.25)
			var pts: PackedVector2Array = PackedVector2Array()
			var cols: PackedColorArray = PackedColorArray()
			var segments: int = 10
			for step: int in range(segments + 1):
				var t: float = float(step) / float(segments)
				var x: float = t * viewport_size.x
				var wave: float = sin(t * TAU * 1.3 + _anim_elapsed * 0.55 + float(curtain) * 1.7) * 26.0
				pts.append(Vector2(x, base_y + wave - 38.0))
				cols.append(Color(band_col.r, band_col.g, band_col.b, 0.0))
			for step: int in range(segments, -1, -1):
				var t: float = float(step) / float(segments)
				var x: float = t * viewport_size.x
				var wave: float = sin(t * TAU * 1.3 + _anim_elapsed * 0.55 + float(curtain) * 1.7) * 26.0
				pts.append(Vector2(x, base_y + wave + 38.0))
				cols.append(band_col)
			draw_polygon(pts, cols)
		return

	# Wide, soft atmospheric Milky Way / rift ribbon across the deep sky
	var clear_edge: Color = Color(band_col.r, band_col.g, band_col.b, 0.0)
	var drift: float = sin(_anim_elapsed * 0.22) * 16.0
	var y_left: float = viewport_size.y * 0.62 + drift
	var y_right: float = viewport_size.y * 0.26 - drift
	var half_w: float = viewport_size.y * 0.22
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
	# Soft warm inner core shimmer
	var core_half: float = half_w * 0.36
	var sub_clear: Color = Color(sub_col.r, sub_col.g, sub_col.b, 0.0)
	draw_polygon(
		PackedVector2Array([
			Vector2(0.0, y_left - core_half),
			Vector2(viewport_size.x, y_right - core_half),
			Vector2(viewport_size.x, y_right),
			Vector2(0.0, y_left),
		]),
		PackedColorArray([sub_clear, sub_clear, sub_col, sub_col]),
	)
	draw_polygon(
		PackedVector2Array([
			Vector2(0.0, y_left),
			Vector2(viewport_size.x, y_right),
			Vector2(viewport_size.x, y_right + core_half),
			Vector2(0.0, y_left + core_half),
		]),
		PackedColorArray([sub_col, sub_col, sub_clear, sub_clear]),
	)


func _draw_starfield(viewport_size: Vector2, theme: Dictionary) -> void:
	var star_tint: Color = theme["star_tint"] as Color
	var width: float = maxf(viewport_size.x, FAR_STAR_LOOP)

	# Far dim pinpoint stars
	for index: int in range(44):
		var x: float = fposmod(float(index) * 97.0 + 19.0 - _far_offset, width)
		var y: float = fposmod(float(index) * 139.0 + 23.0, viewport_size.y)
		var col: Color = star_tint
		col.a = 0.22 + float(index % 4) * 0.08
		draw_circle(Vector2(x, y), 1.0, col)

	# Mid twinkling stars
	for index: int in range(32):
		var x: float = fposmod(float(index) * 113.0 + 47.0 - _mid_offset, width)
		var y: float = fposmod(float(index) * 173.0 + 41.0, viewport_size.y)
		var twinkle: float = 0.55 + 0.45 * sin(_anim_elapsed * (1.8 + float(index % 4) * 0.45) + float(index) * 1.7)
		if _difficulty_visual == GameState.Difficulty.HARD:
			var streak_col: Color = Color(1.0, 0.78, 0.74, 0.32 + twinkle * 0.26)
			draw_line(Vector2(x, y), Vector2(x + 11.0 + float(index % 3) * 5.0, y), streak_col, 1.3, true)
		else:
			var col: Color = Color(0.76, 0.96, 0.88, 0.30 + twinkle * 0.42) if _difficulty_visual == GameState.Difficulty.EASY else Color(star_tint.r, star_tint.g, star_tint.b, 0.28 + twinkle * 0.46)
			draw_circle(Vector2(x, y), 1.3 + float(index % 2) * 0.4, col)

	# Delicate 4-point star sparkles
	for index: int in range(10):
		var x: float = fposmod(float(index) * 199.0 + 83.0 - _mid_offset * 1.15, width)
		var y: float = fposmod(float(index) * 211.0 + 67.0, viewport_size.y)
		var glint: float = 0.5 + 0.5 * sin(_anim_elapsed * 2.2 + float(index) * 2.3)
		var arm: float = 3.0 + glint * 3.0
		var gcol: Color = Color(1.0, 0.98, 0.94, 0.32 + glint * 0.38)
		draw_line(Vector2(x - arm, y), Vector2(x + arm, y), gcol, 1.1, true)
		draw_line(Vector2(x, y - arm), Vector2(x, y + arm), gcol, 1.1, true)
		draw_circle(Vector2(x, y), 1.4, gcol)


func _draw_dust_and_sparks(viewport_size: Vector2, theme: Dictionary) -> void:
	var dust_tint: Color = theme["dust_tint"] as Color
	if _difficulty_visual == GameState.Difficulty.HARD:
		dust_tint = Color(1.0, 0.58, 0.64, 0.24)
	elif _difficulty_visual == GameState.Difficulty.EASY:
		dust_tint = Color(0.54, 0.90, 0.78, 0.20)

	for index: int in range(52):
		var x: float = fposmod(float(index) * DUST_SPACING - _dust_offset, viewport_size.x)
		var base_y: float = fposmod(float(index) * 89.0 + 13.0, viewport_size.y)
		if _sector_theme == 5:
			var ey: float = fposmod(base_y - _anim_elapsed * (24.0 + float(index % 3) * 10.0), viewport_size.y)
			var ember_col: Color = Color(1.0, 0.68, 0.26, 0.20 + float(index % 3) * 0.08)
			draw_circle(Vector2(x, ey), 1.15 + float(index % 2) * 0.45, ember_col)
		elif _difficulty_visual == GameState.Difficulty.HARD:
			draw_line(Vector2(x, base_y), Vector2(x + 5.0, base_y), dust_tint, 1.0, true)
		else:
			draw_circle(Vector2(x, base_y), 0.9 + float(index % 2) * 0.3, dust_tint)
