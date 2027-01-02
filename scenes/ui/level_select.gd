extends Control

const MAIN_MENU_PATH: String = "res://scenes/ui/main_menu.tscn"
const TOP_BAR_HEIGHT: float = 68.0
const BOTTOM_DOCK_HEIGHT: float = 84.0
const MAP_START_X: float = 175.0
const MAP_STEP_X: float = 290.0
const MAP_CURVE_HEIGHT: float = 96.0
const PATH_CURVE_HEIGHT: float = 26.0
const PLANET_SIZE: float = 128.0
const BOSS_PLANET_SIZE: float = 160.0
const DRAG_THRESHOLD_PX: float = 14.0
const INERTIA_DECAY: float = 6.5
const WHEEL_SCROLL_STEP: float = 110.0

const BOLD_FONT: FontFile = preload("res://assets/fonts/ChakraPetch-Bold.ttf")
const TEAL: Color = Color("#2EC4B6")
const EASY_MINT: Color = Color("#4ADE80")
const EASY_SOFT_TEXT: Color = Color("#86EFAC")
const SECTOR_TWO_ACCENT: Color = Color("#A78BFA")
const MUTED_SLATE: Color = Color("#334155")
const BOSS_CORAL: Color = Color("#FF5C77")
const GOLD: Color = Color("#FFD166")
const CREAM: Color = Color("#FFF7E8")
const INK: Color = Color("#12162A")
const EASY_HINT_TEXT: String = "+1 HP  •  0.72x Enemy HP  •  Slower Hazards"
const HARD_HINT_TEXT: String = "1.45x Enemy HP  •  Faster Hazards  •  1.5x Score & Coins"
const LOCKED_PLANET_TINT: Color = Color(0.32, 0.36, 0.49, 0.72)
const UNEARNED_STAR_TINT: Color = Color(0.22, 0.26, 0.38, 0.60)

const LOCK_ICON: Texture2D = preload("res://assets/sprites/ui/icon_lock.svg")
const STAR_ICON: Texture2D = preload("res://assets/sprites/ui/icon_star.svg")
const PLANET_TEXTURES: Array[Texture2D] = [
	preload("res://assets/sprites/ui/planet_01.png"),
	preload("res://assets/sprites/ui/planet_02.png"),
	preload("res://assets/sprites/ui/planet_03.png"),
	preload("res://assets/sprites/ui/planet_04.png"),
	preload("res://assets/sprites/ui/planet_05.png"),
	preload("res://assets/sprites/ui/planet_06.png"),
]

var _planet_centers: Array[Vector2] = []
var _planet_hit_radii: Array[float] = []
var _map_width: float = 1280.0
var _scroll_x: float = 0.0
var _max_scroll_x: float = 0.0
var _scroll_velocity: float = 0.0
var _dragging: bool = false
var _drag_exceeded_threshold: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _last_drag_x: float = 0.0
var _initial_focus_done: bool = false
var _displayed_coins: int = 0
var _coin_tween: Tween
var _lock_popup_label: Label
var _lock_popup_tween: Tween

@onready var _background: ScrollingBackground = $ScrollingBackground
@onready var _top_bar: PanelContainer = $TopBar
@onready var _top_bar_accent: ColorRect = $TopBarAccent
@onready var _map_viewport: Control = $MapViewport
@onready var _map_canvas: Control = $MapViewport/MapCanvas
@onready var _bottom_dock: HBoxContainer = $BottomDock
@onready var _progress_pill: PanelContainer = $BottomDock/ProgressPill
@onready var _progress_label: Label = $BottomDock/ProgressPill/Label
@onready var _launch_next_button: Button = $BottomDock/LaunchNext
@onready var _hint_label: Label = $Hint
@onready var _coin_pill: PanelContainer = $TopBar/Content/CoinPill
@onready var _coins_label: Label = $TopBar/Content/CoinPill/CoinBox/Value
@onready var _back_button: Button = $TopBar/Content/Back
@onready var _difficulty_button: Button = $TopBar/Content/Difficulty
@onready var _endless_button: Button = $TopBar/Content/Endless
@onready var _medals_button: Button = $TopBar/Content/Medals
@onready var _ships_button: Button = $TopBar/Content/Ships
@onready var _shop_button: Button = $TopBar/Content/Shop
@onready var _upgrade_shop: UpgradeShop = $UpgradeShop
@onready var _hangar_overlay: HangarOverlay = $HangarOverlay


func _ready() -> void:
	AudioManager.play_bgm("menu", 0.5)
	UIStyle.style_quiet(_back_button)
	UIStyle.style_secondary(_ships_button)
	UIStyle.style_secondary(_shop_button)
	UIStyle.style_primary(_launch_next_button)
	_coin_pill.add_theme_stylebox_override("panel", UIStyle.make_counter_pill(UIStyle.TEAL))
	_progress_pill.add_theme_stylebox_override("panel", UIStyle.make_counter_pill(UIStyle.SLATE_BORDER))
	_back_button.pressed.connect(_go_back)
	_difficulty_button.pressed.connect(_on_difficulty_pressed)
	_endless_button.pressed.connect(_on_endless_pressed)
	_medals_button.pressed.connect(_open_medals)
	_ships_button.pressed.connect(_open_ships)
	_shop_button.pressed.connect(_open_shop)
	_launch_next_button.pressed.connect(_on_launch_next_pressed)
	_map_viewport.gui_input.connect(_on_map_gui_input)
	EventBus.coins_changed.connect(_on_coins_changed)
	EventBus.achievement_claimed.connect(_on_achievement_claimed)
	EventBus.ship_equipped.connect(_on_ship_equipped)
	EventBus.debug_state_changed.connect(_on_debug_state_changed)
	_displayed_coins = GameState.coins
	_coins_label.text = str(_displayed_coins)
	_refresh_medals_badge()
	_refresh_endless_button()
	_refresh_bottom_dock()
	_refresh_difficulty_button(false)
	get_viewport().size_changed.connect(_on_viewport_resized)
	_apply_safe_area()
	_build_level_map()
	_update_scroll_bounds(true)


func _process(delta: float) -> void:
	if _dragging or absf(_scroll_velocity) <= 4.0:
		return
	_scroll_x += _scroll_velocity * delta
	if _scroll_x < 0.0 or _scroll_x > _max_scroll_x:
		_scroll_x = clampf(_scroll_x, 0.0, _max_scroll_x)
		_scroll_velocity = 0.0
	else:
		_scroll_velocity *= exp(-INERTIA_DECAY * delta)
	_apply_scroll_position()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _hangar_overlay.visible:
			_hangar_overlay.close_overlay()
		elif _upgrade_shop.visible:
			_upgrade_shop.close_overlay()
		else:
			_go_back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		if _hangar_overlay.visible:
			_hangar_overlay.close_overlay()
			get_viewport().set_input_as_handled()
		elif _upgrade_shop.visible:
			_upgrade_shop.close_overlay()
			get_viewport().set_input_as_handled()


func _on_viewport_resized() -> void:
	_apply_safe_area()
	_build_level_map()
	_update_scroll_bounds(false)


func _apply_safe_area() -> void:
	var safe: Vector4 = UISafeArea.get_margins(get_viewport())
	_top_bar.offset_left = 18.0 + safe.x
	_top_bar.offset_top = 8.0 + safe.y
	_top_bar.offset_right = -18.0 - safe.z
	_top_bar.offset_bottom = TOP_BAR_HEIGHT + 4.0 + safe.y

	_bottom_dock.offset_top = -BOTTOM_DOCK_HEIGHT - safe.w
	_bottom_dock.offset_bottom = -16.0 - safe.w

	var bottom_pad: float = BOTTOM_DOCK_HEIGHT + (24.0 if _hint_label.visible else 4.0)
	_map_viewport.offset_left = safe.x
	_map_viewport.offset_right = -safe.z
	_map_viewport.offset_top = TOP_BAR_HEIGHT + 6.0 + safe.y
	_map_viewport.offset_bottom = -bottom_pad - safe.w

	_hint_label.offset_top = -(BOTTOM_DOCK_HEIGHT + 24.0) - safe.w
	_hint_label.offset_bottom = -(BOTTOM_DOCK_HEIGHT + 2.0) - safe.w


func _get_frontier_level_index() -> int:
	return clampi(GameState.highest_unlocked_level, 0, GameState.LEVELS.size() - 1)


func _refresh_bottom_dock() -> void:
	var cleared_count: int = GameState.completed_levels.size()
	var total_count: int = GameState.LEVELS.size()
	_progress_label.text = "%d / %d CLEARED" % [cleared_count, total_count]
	var frontier_idx: int = _get_frontier_level_index()
	var frontier_data: LevelData = GameState.LEVELS[frontier_idx]
	var title: String = frontier_data.display_name if not frontier_data.display_name.is_empty() else "SECTOR %02d" % (frontier_idx + 1)
	var verb: String = "REPLAY" if GameState.is_level_completed(frontier_idx) else "PLAY"
	_launch_next_button.text = "%s LVL %02d  •  %s" % [verb, frontier_idx + 1, title]


func _on_launch_next_pressed() -> void:
	_on_level_pressed(_get_frontier_level_index())


func _build_level_map() -> void:
	for child: Node in _map_canvas.get_children():
		child.queue_free()
	_planet_centers.clear()
	_planet_hit_radii.clear()

	var level_count: int = GameState.LEVELS.size()
	var viewport_size: Vector2 = get_viewport_rect().size
	var safe: Vector4 = UISafeArea.get_margins(get_viewport())
	var view_width: float = maxf(viewport_size.x - safe.x - safe.z, 640.0)
	var view_height: float = maxf(viewport_size.y - TOP_BAR_HEIGHT - BOTTOM_DOCK_HEIGHT - 24.0 - safe.y - safe.w, 380.0)

	_map_width = maxf(MAP_START_X * 2.0 + float(maxi(level_count - 1, 0)) * MAP_STEP_X, view_width)
	_map_canvas.custom_minimum_size = Vector2(_map_width, view_height)
	_map_canvas.size = Vector2(_map_width, view_height)

	var center_y: float = view_height * 0.46
	var curve_amp: float = minf(MAP_CURVE_HEIGHT, view_height * 0.21)
	for index: int in range(level_count):
		var y_offset: float = -curve_amp if index % 2 == 0 else curve_amp
		var x: float = MAP_START_X + float(index) * MAP_STEP_X
		_planet_centers.append(Vector2(x, center_y + y_offset))

	_add_sector_headers()
	_add_orbit_segments()

	var frontier_idx: int = _get_frontier_level_index()
	for index: int in range(level_count):
		_add_planet_node(index, _planet_centers[index], index == frontier_idx)


func _add_sector_headers() -> void:
	var difficulty: GameState.Difficulty = GameState.get_difficulty()
	var total: int = mini(_planet_centers.size(), GameState.LEVELS.size())
	var index: int = 0
	while index < total:
		var first_data: LevelData = GameState.LEVELS[index]
		var sector_num: int = first_data.sector_theme if first_data.sector_theme > 0 else ((index / 3) + 1)
		var sector_end: int = index
		while sector_end + 1 < total:
			var next_data: LevelData = GameState.LEVELS[sector_end + 1]
			var next_sector: int = next_data.sector_theme if next_data.sector_theme > 0 else (((sector_end + 1) / 3) + 1)
			if next_sector != sector_num:
				break
			sector_end += 1
		var center_x: float = (_planet_centers[index].x + _planet_centers[sector_end].x) * 0.5
		var title: String = first_data.sector_title if not first_data.sector_title.is_empty() else "SECTOR %d" % sector_num
		var color: Color = first_data.sector_accent
		if difficulty == GameState.Difficulty.HARD:
			color = BOSS_CORAL if sector_num % 2 == 1 else CREAM
		elif difficulty == GameState.Difficulty.EASY:
			color = EASY_MINT if sector_num % 2 == 1 else TEAL
		_add_sector_label("SECTOR %d  •  %s" % [sector_num, title.to_upper()], center_x, color)
		index = sector_end + 1


func _add_sector_label(text: String, center_x: float, color: Color) -> void:
	var pill: PanelContainer = PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style: SpaceDairyStyleBox = UIStyle.make_counter_pill(Color(color.r, color.g, color.b, 0.72))
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 4.0
	pill.add_theme_stylebox_override("panel", style)
	var header: Label = Label.new()
	header.text = text
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_override("font", BOLD_FONT)
	header.add_theme_font_size_override("font_size", 14)
	header.add_theme_color_override("font_color", color)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(header)
	pill.custom_minimum_size = Vector2(310.0, 30.0)
	pill.size = Vector2(310.0, 30.0)
	pill.position = Vector2(center_x - 155.0, 8.0)
	_map_canvas.add_child(pill)


func _add_orbit_segments() -> void:
	var count: int = _planet_centers.size()
	for index: int in range(count - 1):
		var cleared_prev: bool = GameState.is_level_completed(index)
		var unlocked_next: bool = GameState.is_level_unlocked(index + 1)
		var base_color: Color = TEAL if unlocked_next else MUTED_SLATE
		var points: PackedVector2Array = PackedVector2Array()
		var steps: int = 24
		for step: int in range(steps + 1):
			var fraction: float = float(step) / float(steps)
			var eased: float = fraction * fraction * (3.0 - 2.0 * fraction)
			var px: float = lerpf(_planet_centers[index].x, _planet_centers[index + 1].x, fraction)
			var py: float = lerpf(_planet_centers[index].y, _planet_centers[index + 1].y, eased)
			py += sin(fraction * PI) * PATH_CURVE_HEIGHT * (-1.0 if index % 2 == 0 else 1.0)
			points.append(Vector2(px, py))

		if cleared_prev:
			var glow: Line2D = Line2D.new()
			glow.width = 13.0
			glow.default_color = Color(TEAL.r, TEAL.g, TEAL.b, 0.24)
			glow.antialiased = true
			glow.points = points
			_map_canvas.add_child(glow)

			var solid: Line2D = Line2D.new()
			solid.width = 4.5
			solid.default_color = Color(CREAM.r, CREAM.g, CREAM.b, 0.90)
			solid.begin_cap_mode = Line2D.LINE_CAP_ROUND
			solid.end_cap_mode = Line2D.LINE_CAP_ROUND
			solid.antialiased = true
			solid.points = points
			_map_canvas.add_child(solid)
		else:
			for seg: int in range(0, steps, 2):
				var dash: Line2D = Line2D.new()
				dash.width = 4.0 if unlocked_next else 3.0
				var dash_color: Color = base_color
				dash_color.a = 0.88 if unlocked_next else 0.42
				dash.default_color = dash_color
				dash.begin_cap_mode = Line2D.LINE_CAP_ROUND
				dash.end_cap_mode = Line2D.LINE_CAP_ROUND
				dash.antialiased = true
				dash.add_point(points[seg])
				dash.add_point(points[mini(seg + 1, steps)])
				_map_canvas.add_child(dash)


func _add_planet_node(index: int, center: Vector2, is_frontier: bool) -> void:
	var level_data: LevelData = GameState.LEVELS[index]
	var unlocked: bool = GameState.is_level_unlocked(index)
	var cleared: bool = GameState.is_level_completed(index)
	var boss: bool = GameState.is_boss_level(index)
	var planet_dim: float = BOSS_PLANET_SIZE if boss else PLANET_SIZE
	var planet_size: Vector2 = Vector2(planet_dim, planet_dim)
	_planet_hit_radii.append(planet_dim * 0.56)

	var holder: Control = Control.new()
	holder.position = center - planet_size * 0.5
	holder.size = planet_size
	holder.pivot_offset = planet_size * 0.5
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_canvas.add_child(holder)

	if is_frontier:
		var beacon: Panel = Panel.new()
		var pad: float = 12.0
		beacon.position = Vector2(-pad, -pad)
		beacon.size = planet_size + Vector2(pad * 2.0, pad * 2.0)
		beacon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bstyle: StyleBoxFlat = StyleBoxFlat.new()
		bstyle.set_corner_radius_all(int(beacon.size.x * 0.5))
		bstyle.bg_color = Color(TEAL.r, TEAL.g, TEAL.b, 0.10)
		bstyle.set_border_width_all(4)
		bstyle.border_color = CREAM
		beacon.add_theme_stylebox_override("panel", bstyle)
		holder.add_child(beacon)

	var planet: TextureRect = TextureRect.new()
	planet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	planet.texture = level_data.planet_texture if level_data.planet_texture != null else PLANET_TEXTURES[index % PLANET_TEXTURES.size()]
	planet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	planet.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	planet.modulate = Color.WHITE if unlocked else LOCKED_PLANET_TINT
	planet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(planet)

	if not unlocked:
		var lock_badge: TextureRect = TextureRect.new()
		lock_badge.texture = LOCK_ICON
		lock_badge.size = Vector2(40.0, 40.0)
		lock_badge.position = (planet_size - lock_badge.size) * 0.5
		lock_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(lock_badge)

	if is_frontier:
		var pulse: Tween = holder.create_tween().set_loops()
		pulse.tween_property(holder, "scale", Vector2(1.055, 1.055), 0.78).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		pulse.tween_property(holder, "scale", Vector2.ONE, 0.78).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_add_player_ship_beacon(center, planet_dim)

	var caption: VBoxContainer = VBoxContainer.new()
	caption.position = Vector2(center.x - 112.0, center.y + planet_dim * 0.5 + 8.0)
	caption.custom_minimum_size = Vector2(224.0, 72.0)
	caption.size = Vector2(224.0, 72.0)
	caption.add_theme_constant_override("separation", 3)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_canvas.add_child(caption)

	if unlocked:
		var earned_stars: int = GameState.get_level_stars(index)
		var star_row: HBoxContainer = HBoxContainer.new()
		star_row.alignment = BoxContainer.ALIGNMENT_CENTER
		star_row.add_theme_constant_override("separation", 4)
		star_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for star_idx: int in range(3):
			var star_icon: TextureRect = TextureRect.new()
			star_icon.texture = STAR_ICON
			star_icon.custom_minimum_size = Vector2(22.0, 22.0)
			star_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			star_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			star_icon.modulate = Color.WHITE if star_idx < earned_stars else UNEARNED_STAR_TINT
			star_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			star_row.add_child(star_icon)
		caption.add_child(star_row)

	var header_label: Label = Label.new()
	header_label.text = ("LVL %02d  •  BOSS" % (index + 1)) if boss else ("LVL %02d" % (index + 1))
	header_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_label.add_theme_font_override("font", BOLD_FONT)
	header_label.add_theme_font_size_override("font_size", 16)
	var header_color: Color = BOSS_CORAL if boss else (CREAM if unlocked else Color("#7B8AA4"))
	if not unlocked and boss:
		header_color = Color(0.76, 0.42, 0.48, 0.85)
	header_label.add_theme_color_override("font_color", header_color)
	header_label.add_theme_color_override("font_outline_color", INK)
	header_label.add_theme_constant_override("outline_size", 5)
	header_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_child(header_label)

	var title_label: Label = Label.new()
	title_label.text = level_data.display_name if not level_data.display_name.is_empty() else "SECTOR %02d" % (index + 1)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 13)
	title_label.add_theme_color_override("font_color", Color("#CBD5E1") if unlocked else Color("#64748B"))
	title_label.add_theme_color_override("font_outline_color", INK)
	title_label.add_theme_constant_override("outline_size", 4)
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_child(title_label)


func _add_player_ship_beacon(planet_center: Vector2, planet_dim: float) -> void:
	var ship_data: ShipData = GameState.get_equipped_ship()
	var beacon_root: Control = Control.new()
	beacon_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base_pos: Vector2 = planet_center + Vector2(-planet_dim * 0.5 - 42.0, -28.0)
	beacon_root.position = base_pos
	beacon_root.size = Vector2(64.0, 52.0)
	_map_canvas.add_child(beacon_root)

	var tag_panel: PanelContainer = PanelContainer.new()
	tag_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_panel.position = Vector2(2.0, -18.0)
	var tag_style: StyleBoxFlat = StyleBoxFlat.new()
	tag_style.bg_color = TEAL
	tag_style.border_color = INK
	tag_style.set_border_width_all(2)
	tag_style.set_corner_radius_all(6)
	tag_style.content_margin_left = 6.0
	tag_style.content_margin_right = 6.0
	tag_style.content_margin_top = 1.0
	tag_style.content_margin_bottom = 1.0
	tag_panel.add_theme_stylebox_override("panel", tag_style)
	var tag_label: Label = Label.new()
	tag_label.text = "NEXT ▶"
	tag_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_label.add_theme_font_override("font", BOLD_FONT)
	tag_label.add_theme_font_size_override("font_size", 10)
	tag_label.add_theme_color_override("font_color", INK)
	tag_panel.add_child(tag_label)
	beacon_root.add_child(tag_panel)

	if ship_data != null and ship_data.sprite_texture != null:
		var ship_icon: TextureRect = TextureRect.new()
		ship_icon.texture = ship_data.sprite_texture
		ship_icon.position = Vector2(4.0, 4.0)
		ship_icon.size = Vector2(50.0, 36.0)
		ship_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ship_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ship_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		beacon_root.add_child(ship_icon)

	var bob: Tween = beacon_root.create_tween().set_loops()
	bob.tween_property(beacon_root, "position:y", base_pos.y - 6.0, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(beacon_root, "position:y", base_pos.y + 4.0, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _update_scroll_bounds(center_active_level: bool) -> void:
	var viewport_width: float = maxf(_map_viewport.size.x, get_viewport_rect().size.x)
	_max_scroll_x = maxf(_map_width - viewport_width, 0.0)
	if center_active_level and not _initial_focus_done and not _planet_centers.is_empty():
		_initial_focus_done = true
		var focus_index: int = _get_frontier_level_index()
		_scroll_x = _planet_centers[focus_index].x - viewport_width * 0.5
	_scroll_x = clampf(_scroll_x, 0.0, _max_scroll_x)
	_apply_scroll_position()


func _apply_scroll_position() -> void:
	_map_canvas.position = Vector2(-_scroll_x, 0.0)


func _on_map_gui_input(event: InputEvent) -> void:
	var mouse_button: InputEventMouseButton = event as InputEventMouseButton
	if mouse_button != null:
		if mouse_button.button_index == MOUSE_BUTTON_LEFT:
			if mouse_button.pressed:
				_dragging = true
				_drag_exceeded_threshold = false
				_press_pos = mouse_button.position
				_last_drag_x = mouse_button.position.x
				_scroll_velocity = 0.0
			elif _dragging:
				_dragging = false
				if not _drag_exceeded_threshold:
					_try_tap_planet(_press_pos)
		elif mouse_button.pressed and (mouse_button.button_index == MOUSE_BUTTON_WHEEL_RIGHT or mouse_button.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			_scroll_x = clampf(_scroll_x + WHEEL_SCROLL_STEP, 0.0, _max_scroll_x)
			_scroll_velocity = 0.0
			_apply_scroll_position()
		elif mouse_button.pressed and (mouse_button.button_index == MOUSE_BUTTON_WHEEL_LEFT or mouse_button.button_index == MOUSE_BUTTON_WHEEL_UP):
			_scroll_x = clampf(_scroll_x - WHEEL_SCROLL_STEP, 0.0, _max_scroll_x)
			_scroll_velocity = 0.0
			_apply_scroll_position()
		return

	var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
	if mouse_motion != null and _dragging:
		var delta_x: float = mouse_motion.position.x - _last_drag_x
		_last_drag_x = mouse_motion.position.x
		if not _drag_exceeded_threshold and mouse_motion.position.distance_to(_press_pos) >= DRAG_THRESHOLD_PX:
			_drag_exceeded_threshold = true
		if _drag_exceeded_threshold:
			_scroll_x = clampf(_scroll_x - delta_x, 0.0, _max_scroll_x)
			var frame_dt: float = maxf(get_process_delta_time(), 0.008)
			_scroll_velocity = lerpf(_scroll_velocity, -delta_x / frame_dt, 0.45)
			_apply_scroll_position()


func _try_tap_planet(viewport_local_pos: Vector2) -> void:
	var canvas_pos: Vector2 = Vector2(viewport_local_pos.x + _scroll_x, viewport_local_pos.y)
	for index: int in range(_planet_centers.size()):
		if canvas_pos.distance_to(_planet_centers[index]) <= _planet_hit_radii[index]:
			if GameState.is_level_unlocked(index):
				_on_level_pressed(index)
			else:
				AudioManager.play_sfx("ui_denied", 0.04, -3.0)
				var anchor: Vector2 = _map_viewport.get_global_rect().position + viewport_local_pos + Vector2(0.0, -34.0)
				_show_lock_popup("Clear Level %02d to unlock" % index, anchor)
			return


func _on_level_pressed(index: int) -> void:
	AudioManager.play_sfx("ui_click")
	GameState.start_level(index)


func _on_coins_changed(total: int) -> void:
	if _coin_tween != null and _coin_tween.is_running():
		_coin_tween.kill()
	_coin_tween = UIStyle.animate_counter(self, _displayed_coins, total, func(val: int) -> void:
		_displayed_coins = val
		_coins_label.text = str(val)
	, _coin_pill)


func _go_back() -> void:
	AudioManager.play_sfx("ui_click")
	var result: Error = get_tree().change_scene_to_file(MAIN_MENU_PATH)
	if result != OK:
		push_error("Could not return to the main menu (%s)." % error_string(result))


func _open_shop() -> void:
	AudioManager.play_sfx("ui_click")
	_upgrade_shop.open_menu()


func _open_ships() -> void:
	AudioManager.play_sfx("ui_click")
	_hangar_overlay.open(HangarOverlay.HangarTab.SHIPS)


func _open_medals() -> void:
	AudioManager.play_sfx("ui_click")
	_hangar_overlay.open(HangarOverlay.HangarTab.MEDALS)


func _on_achievement_claimed(_achievement_id: String) -> void:
	_refresh_medals_badge()


func _on_ship_equipped(_ship_id: String) -> void:
	_build_level_map()


func _on_debug_state_changed() -> void:
	_displayed_coins = GameState.coins
	_coins_label.text = str(_displayed_coins)
	_refresh_bottom_dock()
	_build_level_map()
	if GameState.highest_unlocked_level == 0:
		_initial_focus_done = false
		_update_scroll_bounds(true)
	else:
		_update_scroll_bounds(false)
	_refresh_medals_badge()
	_refresh_endless_button()


func _on_endless_pressed() -> void:
	if not GameState.is_endless_unlocked():
		AudioManager.play_sfx("ui_denied", 0.04, -3.0)
		var btn_rect: Rect2 = _endless_button.get_global_rect()
		_show_lock_popup("Clear Level 3 to unlock Endless", Vector2(btn_rect.get_center().x, btn_rect.end.y + 18.0))
		return
	AudioManager.play_sfx("ui_click")
	GameState.start_endless_mode()


func _show_lock_popup(message: String, anchor_global: Vector2) -> void:
	if _lock_popup_tween != null and _lock_popup_tween.is_running():
		_lock_popup_tween.kill()
	if is_instance_valid(_lock_popup_label):
		_lock_popup_label.queue_free()

	var popup: Label = Label.new()
	popup.text = message
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.add_theme_font_override("font", BOLD_FONT)
	popup.add_theme_font_size_override("font_size", 17)
	popup.add_theme_color_override("font_color", CREAM)
	popup.add_theme_color_override("font_outline_color", INK)
	popup.add_theme_constant_override("outline_size", 6)
	popup.add_theme_color_override("font_shadow_color", Color(0.02, 0.03, 0.08, 0.80))
	popup.add_theme_constant_override("shadow_offset_y", 3)
	add_child(popup)

	var est_width: float = maxf(popup.get_minimum_size().x, 260.0)
	var viewport_size: Vector2 = get_viewport_rect().size
	var pos_x: float = clampf(anchor_global.x - est_width * 0.5, 20.0, viewport_size.x - est_width - 20.0)
	var pos_y: float = clampf(anchor_global.y, TOP_BAR_HEIGHT + 8.0, viewport_size.y - 60.0)
	popup.position = Vector2(pos_x, pos_y)
	popup.modulate.a = 0.0
	_lock_popup_label = popup

	_lock_popup_tween = create_tween()
	_lock_popup_tween.tween_property(popup, "modulate:a", 1.0, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_lock_popup_tween.tween_interval(1.0)
	_lock_popup_tween.tween_property(popup, "position:y", pos_y - 30.0, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_lock_popup_tween.parallel().tween_property(popup, "modulate:a", 0.0, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_lock_popup_tween.tween_callback(func() -> void:
		if is_instance_valid(popup):
			popup.queue_free()
	)


func _refresh_endless_button() -> void:
	var unlocked: bool = GameState.is_endless_unlocked()
	_endless_button.text = "Endless" if unlocked else "Endless 🔒"
	_endless_button.tooltip_text = (
		"Best: Wave %d" % GameState.endless_best_wave
		if unlocked and GameState.endless_best_wave > 0
		else ("Risk your bounty pot across endless sectors!" if unlocked else "Clear Level 3 to unlock Endless Mode")
	)
	var border_color: Color = SECTOR_TWO_ACCENT if unlocked else MUTED_SLATE
	var bg_normal: Color = Color(0.16, 0.11, 0.28, 0.94) if unlocked else Color(0.09, 0.11, 0.18, 0.72)
	var bg_hover: Color = Color(0.22, 0.15, 0.36, 0.98) if unlocked else bg_normal
	_endless_button.add_theme_font_override("font", BOLD_FONT)
	_endless_button.add_theme_stylebox_override("normal", _make_switch_style(bg_normal, border_color, false))
	_endless_button.add_theme_stylebox_override("hover", _make_switch_style(bg_hover, border_color.lightened(0.15), false))
	_endless_button.add_theme_stylebox_override("pressed", _make_switch_style(bg_normal.darkened(0.15), border_color, true))
	var text_color: Color = Color("#DDD6FE") if unlocked else Color("#64748B")
	_endless_button.add_theme_color_override("font_color", text_color)
	_endless_button.add_theme_color_override("font_hover_color", text_color)
	_endless_button.add_theme_color_override("font_pressed_color", text_color)
	UIStyle.attach_juicy(_endless_button)


func _refresh_medals_badge() -> void:
	var unclaimed: int = GameState.get_unclaimed_achievement_count()
	_medals_button.text = "Medals (%d)" % unclaimed if unclaimed > 0 else "Medals"
	if unclaimed > 0:
		_style_claimable_plate(_medals_button)
	else:
		UIStyle.style_secondary(_medals_button)


func _style_claimable_plate(button: Button) -> void:
	var normal: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
	normal.kind = SpaceDairyStyleBox.Kind.BTN_SECONDARY
	normal.fill_color = UIStyle.GOLD
	normal.lip_color = UIStyle.GOLD_LIP
	normal.border_color = UIStyle.INK
	normal.content_margin_left = 18.0
	normal.content_margin_right = 18.0
	normal.content_margin_top = 6.0
	normal.content_margin_bottom = 9.0
	var hover: SpaceDairyStyleBox = normal.duplicate() as SpaceDairyStyleBox
	hover.fill_color = UIStyle.GOLD_HOVER
	var pressed: SpaceDairyStyleBox = normal.duplicate() as SpaceDairyStyleBox
	pressed.fill_color = UIStyle.GOLD_LIP.lightened(0.20)
	pressed.is_pressed = true
	pressed.content_margin_top = 9.0
	pressed.content_margin_bottom = 6.0
	button.add_theme_font_override("font", BOLD_FONT)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", UIStyle.INK)
	button.add_theme_color_override("font_hover_color", UIStyle.INK)
	button.add_theme_color_override("font_pressed_color", UIStyle.INK)
	UIStyle.attach_juicy(button)


func _on_difficulty_pressed() -> void:
	var next_diff: GameState.Difficulty = GameState.cycle_difficulty()
	AudioManager.play_sfx("powerup" if next_diff == GameState.Difficulty.HARD else "ui_click", 0.05)
	_refresh_difficulty_button(true)


func _refresh_difficulty_button(rebuild_map: bool = false) -> void:
	var difficulty: GameState.Difficulty = GameState.get_difficulty()
	var border_color: Color = UIStyle.SLATE_BORDER
	var bg_normal: Color = UIStyle.SLATE_BG
	var bg_hover: Color = UIStyle.SLATE_HOVER
	var text_color: Color = Color("#D8E2F0")
	match difficulty:
		GameState.Difficulty.EASY:
			_difficulty_button.text = "EASY"
			border_color = EASY_MINT
			bg_normal = Color(0.08, 0.25, 0.20, 0.94)
			bg_hover = Color(0.11, 0.32, 0.26, 0.98)
			text_color = EASY_SOFT_TEXT
			_hint_label.text = EASY_HINT_TEXT
			_hint_label.add_theme_color_override("font_color", EASY_SOFT_TEXT)
			_hint_label.show()
		GameState.Difficulty.HARD:
			_difficulty_button.text = "HARD"
			border_color = BOSS_CORAL
			bg_normal = Color(0.32, 0.11, 0.18, 0.94)
			bg_hover = Color(0.40, 0.14, 0.22, 0.98)
			text_color = Color("#FDA4AF")
			_hint_label.text = HARD_HINT_TEXT
			_hint_label.add_theme_color_override("font_color", Color("#FDA4AF"))
			_hint_label.show()
		_:
			_difficulty_button.text = "NORMAL"
			_hint_label.hide()
	_difficulty_button.add_theme_font_override("font", BOLD_FONT)
	_difficulty_button.add_theme_stylebox_override("normal", _make_switch_style(bg_normal, border_color, false))
	_difficulty_button.add_theme_stylebox_override("hover", _make_switch_style(bg_hover, border_color.lightened(0.15), false))
	_difficulty_button.add_theme_stylebox_override("pressed", _make_switch_style(bg_normal.darkened(0.15), border_color, true))
	_difficulty_button.add_theme_color_override("font_color", text_color)
	_difficulty_button.add_theme_color_override("font_hover_color", text_color)
	_difficulty_button.add_theme_color_override("font_pressed_color", text_color)
	UIStyle.attach_juicy(_difficulty_button)
	_background.set_difficulty_visual(difficulty)
	_apply_safe_area()
	if rebuild_map:
		_build_level_map()
		_update_scroll_bounds(false)


func _make_switch_style(bg_color: Color, border_color: Color, pressed: bool) -> SpaceDairyStyleBox:
	var style: SpaceDairyStyleBox = SpaceDairyStyleBox.new()
	style.kind = SpaceDairyStyleBox.Kind.BTN_QUIET
	style.fill_color = bg_color
	style.border_color = border_color
	style.is_pressed = pressed
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 6.0 if pressed else 5.0
	style.content_margin_bottom = 5.0 if pressed else 6.0
	return style
