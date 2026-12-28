extends Control

const MAIN_MENU_PATH: String = "res://scenes/ui/main_menu.tscn"
const MAP_START_X: float = 104.0
const MAP_MIN_STEP_X: float = 200.0
const MAP_CENTER_Y: float = 278.0
const MAP_CURVE_HEIGHT: float = 96.0
const PATH_CURVE_HEIGHT: float = 26.0
const MAP_MIN_HEIGHT: float = 540.0
const NODE_SIZE: Vector2 = Vector2(168.0, 126.0)
const BOSS_NODE_SIZE: Vector2 = Vector2(186.0, 144.0)
const TEAL: Color = Color("#2EC4B6")
const MUTED_SLATE: Color = Color("#334155")
const PANEL_FILL: Color = Color("#1A2038")
const BOSS_FILL: Color = Color("#261830")
const BOSS_CORAL: Color = Color("#FF5C77")
const SECTOR_TWO_ACCENT: Color = Color("#A78BFA")
const LOCK_ICON: Texture2D = preload("res://assets/sprites/ui/icon_lock.svg")
const BOSS_ICON: Texture2D = preload("res://assets/sprites/ui/icon_boss.svg")
const STAR_ICON: Texture2D = preload("res://assets/sprites/ui/icon_star.svg")

@onready var _map_canvas: Control = $MapScroll/MapCanvas
@onready var _coins_label: Label = $TopBar/Content/Coins
@onready var _back_button: Button = $TopBar/Content/Back
@onready var _shop_button: Button = $TopBar/Content/Shop
@onready var _upgrade_shop: UpgradeShop = $UpgradeShop


func _ready() -> void:
	_back_button.pressed.connect(_go_back)
	_shop_button.pressed.connect(_open_shop)
	EventBus.coins_changed.connect(_on_coins_changed)
	_on_coins_changed(GameState.coins)
	_build_level_map()


func _build_level_map() -> void:
	var level_count: int = GameState.LEVELS.size()
	var visible_width: float = maxf(get_viewport_rect().size.x - 64.0, 1216.0)
	var step_x: float = MAP_MIN_STEP_X
	if level_count > 1:
		var fit_step: float = (visible_width - MAP_START_X * 2.0) / float(level_count - 1)
		step_x = maxf(fit_step, MAP_MIN_STEP_X)
	var map_width: float = MAP_START_X * 2.0 + float(maxi(level_count - 1, 0)) * step_x
	_map_canvas.custom_minimum_size = Vector2(maxf(map_width, visible_width), MAP_MIN_HEIGHT)

	var centers: Array[Vector2] = []
	for index: int in range(level_count):
		var y_offset: float = -MAP_CURVE_HEIGHT if index % 2 == 0 else MAP_CURVE_HEIGHT
		var y: float = MAP_CENTER_Y + y_offset
		centers.append(Vector2(MAP_START_X + float(index) * step_x, y))

	_add_sector_headers(centers)

	for index: int in range(level_count - 1):
		var segment: Line2D = Line2D.new()
		segment.width = 5.0
		var unlocked_next: bool = GameState.is_level_unlocked(index + 1)
		var is_sector_two_link: bool = index >= 3
		segment.default_color = (SECTOR_TWO_ACCENT if is_sector_two_link else TEAL) if unlocked_next else MUTED_SLATE
		for step: int in range(17):
			var fraction: float = float(step) / 16.0
			var eased: float = fraction * fraction * (3.0 - 2.0 * fraction)
			var point_x: float = lerpf(centers[index].x, centers[index + 1].x, fraction)
			var point_y: float = lerpf(centers[index].y, centers[index + 1].y, eased)
			point_y += sin(fraction * PI) * PATH_CURVE_HEIGHT * (-1.0 if index % 2 == 0 else 1.0)
			segment.add_point(Vector2(point_x, point_y))
		_map_canvas.add_child(segment)

	for index: int in range(level_count):
		_add_level_node(index, centers[index])


func _add_sector_headers(centers: Array[Vector2]) -> void:
	if centers.size() >= 3:
		var s1_center_x: float = (centers[0].x + centers[2].x) * 0.5
		_add_sector_label("SECTOR 1  •  DAIRY SPACE", s1_center_x, TEAL)
	if centers.size() >= 6:
		var s2_center_x: float = (centers[3].x + centers[5].x) * 0.5
		_add_sector_label("SECTOR 2  •  THE MILKY BELT", s2_center_x, SECTOR_TWO_ACCENT)


func _add_sector_label(text: String, center_x: float, color: Color) -> void:
	var header: Label = Label.new()
	header.text = text
	header.custom_minimum_size = Vector2(360.0, 26.0)
	header.size = Vector2(360.0, 26.0)
	header.position = Vector2(center_x - 180.0, 20.0)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 16)
	header.add_theme_color_override("font_color", color)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_canvas.add_child(header)


func _add_level_node(index: int, center: Vector2) -> void:
	var level_data: LevelData = GameState.LEVELS[index]
	var unlocked: bool = GameState.is_level_unlocked(index)
	var cleared: bool = GameState.is_level_completed(index)
	var boss: bool = GameState.is_boss_level(index)
	var node_size: Vector2 = BOSS_NODE_SIZE if boss else NODE_SIZE
	var button: Button = Button.new()
	button.position = center - node_size * 0.5
	button.custom_minimum_size = node_size
	button.size = node_size
	button.pivot_offset = node_size * 0.5
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = not unlocked
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_ARROW
	button.pressed.connect(_on_level_pressed.bind(index))
	button.add_theme_stylebox_override("normal", _make_node_style(unlocked, boss, false))
	button.add_theme_stylebox_override("hover", _make_node_style(unlocked, boss, true))
	button.add_theme_stylebox_override("pressed", _make_node_style(unlocked, boss, true))
	button.add_theme_stylebox_override("disabled", _make_node_style(false, boss, false))
	_map_canvas.add_child(button)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(margin)

	var content: VBoxContainer = VBoxContainer.new()
	content.add_theme_constant_override("separation", 2)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(content)

	var icon: TextureRect = TextureRect.new()
	icon.custom_minimum_size = Vector2(42.0, 42.0) if boss else Vector2(36.0, 36.0)
	icon.texture = LOCK_ICON if not unlocked else BOSS_ICON if boss else STAR_ICON if cleared else null
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(icon)

	var number_label: Label = Label.new()
	number_label.text = "LEVEL %02d" % (index + 1)
	number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number_label.add_theme_font_size_override("font_size", 16)
	number_label.add_theme_color_override("font_color", Color("#F8FAFC") if unlocked else Color("#94A3B8"))
	number_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(number_label)

	var title_label: Label = Label.new()
	title_label.text = level_data.display_name if not level_data.display_name.is_empty() else "SECTOR %02d" % (index + 1)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_font_size_override("font_size", 13)
	title_label.add_theme_color_override("font_color", Color("#CBD5E1") if unlocked else Color("#64748B"))
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(title_label)

	if boss:
		var boss_tag: Label = Label.new()
		boss_tag.text = "BOSS"
		boss_tag.position = Vector2(center.x - 45.0, center.y + node_size.y * 0.5 + 5.0)
		boss_tag.custom_minimum_size = Vector2(90.0, 24.0)
		boss_tag.size = Vector2(90.0, 24.0)
		boss_tag.add_theme_color_override("font_color", BOSS_CORAL)
		boss_tag.add_theme_font_size_override("font_size", 16)
		boss_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		boss_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_map_canvas.add_child(boss_tag)

	if cleared and boss:
		var star_badge: TextureRect = TextureRect.new()
		star_badge.texture = STAR_ICON
		star_badge.custom_minimum_size = Vector2(28.0, 28.0)
		star_badge.size = Vector2(28.0, 28.0)
		star_badge.position = button.position + Vector2(node_size.x - 34.0, 6.0)
		star_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_map_canvas.add_child(star_badge)
	elif unlocked and not cleared:
		var pulse: Tween = create_tween().set_loops()
		pulse.tween_property(button, "scale", Vector2(1.025, 1.025), 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		pulse.tween_property(button, "scale", Vector2.ONE, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _make_node_style(unlocked: bool, boss: bool, highlighted: bool) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	if boss:
		style.bg_color = BOSS_FILL if unlocked else Color("#1D1626")
	else:
		style.bg_color = PANEL_FILL if unlocked else Color("#171C2C")
	style.set_corner_radius_all(16)
	style.set_border_width_all(3 if boss else 2)
	style.border_color = BOSS_CORAL if boss else TEAL if unlocked else MUTED_SLATE
	if highlighted and unlocked:
		style.border_color = Color("#67E8DC") if not boss else Color("#FF8A9D")
	return style


func _on_level_pressed(index: int) -> void:
	AudioManager.play_sfx("ui_click")
	GameState.start_level(index)


func _on_coins_changed(total: int) -> void:
	_coins_label.text = "COINS  %d" % total


func _go_back() -> void:
	AudioManager.play_sfx("ui_click")
	var result: Error = get_tree().change_scene_to_file(MAIN_MENU_PATH)
	if result != OK:
		push_error("Could not return to the main menu (%s)." % error_string(result))


func _open_shop() -> void:
	AudioManager.play_sfx("ui_click")
	_upgrade_shop.open_menu()
