extends Control

const MAIN_MENU_PATH: String = "res://scenes/ui/main_menu.tscn"
const MAP_START_X: float = 170.0
const MAP_STEP_X: float = 430.0
const MAP_CENTER_Y: float = 270.0
const MAP_CURVE_HEIGHT: float = 95.0
const PATH_CURVE_HEIGHT: float = 18.0
const MAP_MIN_HEIGHT: float = 540.0
const NODE_SIZE: Vector2 = Vector2(190.0, 142.0)
const BOSS_NODE_SIZE: Vector2 = Vector2(218.0, 166.0)
const TEAL: Color = Color("#2EC4B6")
const MUTED_SLATE: Color = Color("#334155")
const PANEL_FILL: Color = Color("#1A2038")
const BOSS_CORAL: Color = Color("#FF5C77")
const TOP_BAR_HEIGHT: float = 68.0
const LOCK_ICON: Texture2D = preload("res://assets/sprites/ui/icon_lock.svg")
const BOSS_ICON: Texture2D = preload("res://assets/sprites/ui/icon_boss.svg")
const STAR_ICON: Texture2D = preload("res://assets/sprites/ui/icon_star.svg")

@onready var _top_bar: PanelContainer = $TopBar
@onready var _map_scroll: ScrollContainer = $MapScroll
@onready var _map_canvas: Control = $MapScroll/MapCanvas
@onready var _hint_label: Label = $Hint
@onready var _coins_label: Label = $TopBar/Content/Coins
@onready var _back_button: Button = $TopBar/Content/Back
@onready var _shop_button: Button = $TopBar/Content/Shop
@onready var _upgrade_shop: UpgradeShop = $UpgradeShop


func _ready() -> void:
	_back_button.pressed.connect(_go_back)
	_shop_button.pressed.connect(_open_shop)
	EventBus.coins_changed.connect(_on_coins_changed)
	_on_coins_changed(GameState.coins)
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()
	_build_level_map()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _upgrade_shop.visible:
			_upgrade_shop.close_overlay()
		else:
			_go_back()


func _apply_safe_area() -> void:
	var safe: Vector4 = UISafeArea.get_margins(get_viewport())
	_top_bar.offset_left = safe.x
	_top_bar.offset_top = safe.y
	_top_bar.offset_right = -safe.z
	_top_bar.offset_bottom = TOP_BAR_HEIGHT + safe.y

	_map_scroll.offset_left = 32.0 + safe.x
	_map_scroll.offset_right = -32.0 - safe.z
	_map_scroll.offset_top = -636.0 + safe.y
	_map_scroll.offset_bottom = -28.0 - safe.w

	_hint_label.offset_top = -34.0 - safe.w
	_hint_label.offset_bottom = -8.0 - safe.w


func _build_level_map() -> void:
	var level_count: int = GameState.LEVELS.size()
	var map_width: float = MAP_START_X * 2.0 + float(maxi(level_count - 1, 0)) * MAP_STEP_X
	_map_canvas.custom_minimum_size = Vector2(maxf(map_width, get_viewport_rect().size.x), MAP_MIN_HEIGHT)
	var centers: Array[Vector2] = []
	for index: int in range(level_count):
		var y: float = MAP_CENTER_Y + sin(float(index) * 1.55) * MAP_CURVE_HEIGHT
		centers.append(Vector2(MAP_START_X + float(index) * MAP_STEP_X, y))

	for index: int in range(level_count - 1):
		var segment: Line2D = Line2D.new()
		segment.width = 5.0
		segment.default_color = TEAL if GameState.is_level_unlocked(index + 1) else MUTED_SLATE
		for step: int in range(13):
			var fraction: float = float(step) / 12.0
			var point: Vector2 = centers[index].lerp(centers[index + 1], fraction)
			point.y += sin(fraction * PI) * PATH_CURVE_HEIGHT * (1.0 if index % 2 == 0 else -1.0)
			segment.add_point(point)
		_map_canvas.add_child(segment)

	for index: int in range(level_count):
		_add_level_node(index, centers[index])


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

	var content: VBoxContainer = VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.add_theme_constant_override("separation", 2)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(content)

	var icon: TextureRect = TextureRect.new()
	icon.custom_minimum_size = Vector2(48.0, 48.0) if boss else Vector2(42.0, 42.0)
	icon.texture = LOCK_ICON if not unlocked else BOSS_ICON if boss else STAR_ICON if cleared else null
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(icon)

	var number_label: Label = Label.new()
	number_label.text = "LEVEL %02d" % (index + 1)
	number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number_label.add_theme_font_size_override("font_size", 18)
	number_label.add_theme_color_override("font_color", Color("#F8FAFC") if unlocked else Color("#94A3B8"))
	number_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(number_label)

	var title_label: Label = Label.new()
	title_label.text = level_data.display_name if not level_data.display_name.is_empty() else "SECTOR %02d" % (index + 1)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_font_size_override("font_size", 15)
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
		boss_tag.add_theme_font_size_override("font_size", 17)
		boss_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		boss_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_map_canvas.add_child(boss_tag)

	if cleared and boss:
		var star_badge: TextureRect = TextureRect.new()
		star_badge.texture = STAR_ICON
		star_badge.custom_minimum_size = Vector2(30.0, 30.0)
		star_badge.size = Vector2(30.0, 30.0)
		star_badge.position = button.position + Vector2(node_size.x - 37.0, 7.0)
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
