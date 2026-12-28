class_name UpgradeShop
extends CanvasLayer

const UPGRADE_ROW_SCENE: PackedScene = preload("res://scenes/ui/upgrade_row.tscn")
const SPELL_ROW_SCENE: PackedScene = preload("res://scenes/ui/spell_row.tscn")
const SPELL_ROW_PREFIX: String = "spell_"

var _menu_mode: bool = false

@onready var _panel: PanelContainer = $Backdrop/Panel
@onready var _panel_margin: MarginContainer = $Backdrop/Panel/Margin
@onready var _coins_label: Label = $Backdrop/Panel/Margin/Content/Header/Coins
@onready var _rows: VBoxContainer = $Backdrop/Panel/Margin/Content/Scroll/Upgrades
@onready var _purchase_error: Label = $Backdrop/Panel/Margin/Content/Footer/PurchaseError
@onready var _continue_button: Button = $Backdrop/Panel/Margin/Content/Footer/Continue


func _ready() -> void:
	for data: UpgradeData in GameState.UPGRADE_DEFINITIONS:
		var row: PanelContainer = UPGRADE_ROW_SCENE.instantiate() as PanelContainer
		row.name = StringName(data.id)
		var title: Label = row.get_node("Content/Details/UpgradeName") as Label
		var description: Label = row.get_node("Content/Details/Description") as Label
		var buy: Button = row.get_node("Content/Buy") as Button
		title.text = data.display_name
		description.text = data.description
		buy.pressed.connect(_on_buy_pressed.bind(data))
		_rows.add_child(row)

	var spells_spacer: Control = Control.new()
	spells_spacer.custom_minimum_size = Vector2(0, 6)
	_rows.add_child(spells_spacer)

	var spells_header: Label = Label.new()
	spells_header.text = "SPELLS (CONSUMABLES)"
	spells_header.add_theme_font_size_override("font_size", 18)
	spells_header.add_theme_color_override("font_color", Color("#94A3B8"))
	_rows.add_child(spells_header)

	for spell_data: SpellData in GameState.SPELL_DEFINITIONS:
		var spell_row: PanelContainer = SPELL_ROW_SCENE.instantiate() as PanelContainer
		spell_row.name = StringName(SPELL_ROW_PREFIX + spell_data.spell_id)
		var icon: TextureRect = spell_row.get_node("Content/Icon") as TextureRect
		var title: Label = spell_row.get_node("Content/Details/SpellName") as Label
		var description: Label = spell_row.get_node("Content/Details/Description") as Label
		var buy: Button = spell_row.get_node("Content/Buy") as Button
		icon.texture = spell_data.icon_texture
		title.text = spell_data.display_name
		description.text = spell_data.description
		buy.pressed.connect(_on_buy_spell_pressed.bind(spell_data))
		_rows.add_child(spell_row)

	EventBus.coins_changed.connect(_on_coins_changed)
	EventBus.spell_charges_changed.connect(_on_spell_charges_changed)
	_continue_button.pressed.connect(_on_continue_pressed)
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


func _apply_safe_area() -> void:
	var viewport: Viewport = get_viewport()
	var safe: Vector4 = UISafeArea.get_margins(viewport)
	var viewport_height: float = viewport.get_visible_rect().size.y
	var half_height: float = minf(324.0, maxf((viewport_height - safe.y - safe.w) * 0.5 - 12.0, 180.0))
	var y_shift: float = (safe.y - safe.w) * 0.5
	_panel.offset_left = safe.x
	_panel.offset_right = -safe.z
	_panel.offset_top = -half_height + y_shift
	_panel.offset_bottom = half_height + y_shift
	UISafeArea.apply_to_margin_container(_panel_margin, Vector4(28.0, 20.0, 28.0, 20.0), viewport)


func close_overlay() -> void:
	AudioManager.play_sfx("ui_click")
	hide()
	_menu_mode = false


func open(won: bool, victory: bool) -> void:
	_menu_mode = false
	if victory:
		_continue_button.text = "Replay"
	elif won:
		_continue_button.text = "Next Level"
	else:
		_continue_button.text = "Retry Level"
	_refresh(GameState.coins)
	_purchase_error.hide()
	show()


func open_menu() -> void:
	_menu_mode = true
	_continue_button.text = "Back"
	_refresh(GameState.coins)
	_purchase_error.hide()
	show()


func _on_coins_changed(total: int) -> void:
	if visible:
		_refresh(total)


func _on_spell_charges_changed(_spell_id: String, _count: int) -> void:
	if visible:
		_refresh(GameState.coins)


func _refresh(total: int) -> void:
	_coins_label.text = "COINS  %d" % total
	for data: UpgradeData in GameState.UPGRADE_DEFINITIONS:
		var row: PanelContainer = _rows.get_node(NodePath(data.id)) as PanelContainer
		var level_label: Label = row.get_node("Content/Level") as Label
		var cost_label: Label = row.get_node("Content/Cost") as Label
		var buy: Button = row.get_node("Content/Buy") as Button
		var current_level: int = GameState.get_upgrade_level(data.id)
		var maxed: bool = current_level >= data.max_level
		var cost: int = GameState.get_upgrade_cost(data)
		level_label.text = "Lv. %d / %d" % [current_level, data.max_level]
		cost_label.text = "MAXED" if maxed else "%d coins" % cost
		buy.disabled = maxed or total < cost

	for spell_data: SpellData in GameState.SPELL_DEFINITIONS:
		var spell_row: PanelContainer = _rows.get_node(NodePath(SPELL_ROW_PREFIX + spell_data.spell_id)) as PanelContainer
		var stock_label: Label = spell_row.get_node("Content/Stock") as Label
		var cost_label: Label = spell_row.get_node("Content/Cost") as Label
		var buy: Button = spell_row.get_node("Content/Buy") as Button
		var stock: int = GameState.get_spell_charges(spell_data.spell_id)
		var full: bool = stock >= spell_data.max_charges
		stock_label.text = "%d / %d" % [stock, spell_data.max_charges]
		cost_label.text = "FULL" if full else "%d coins" % spell_data.shop_cost
		buy.disabled = full or total < spell_data.shop_cost


func _on_buy_pressed(data: UpgradeData) -> void:
	var purchased: bool = GameState.purchase_upgrade(data)
	AudioManager.play_sfx("ui_click")
	_purchase_error.text = "Could not buy this upgrade."
	_purchase_error.visible = not purchased


func _on_buy_spell_pressed(data: SpellData) -> void:
	var purchased: bool = GameState.buy_spell(data)
	AudioManager.play_sfx("ui_click")
	_purchase_error.text = "Could not buy this spell."
	_purchase_error.visible = not purchased


func _on_continue_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	if _menu_mode:
		hide()
		_menu_mode = false
		return
	EventBus.next_run_requested.emit()
