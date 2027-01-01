class_name UpgradeShop
extends CanvasLayer

enum ShopTab { UPGRADES, SPELLS }

const UPGRADE_ROW_SCENE: PackedScene = preload("res://scenes/ui/upgrade_row.tscn")
const SPELL_ROW_SCENE: PackedScene = preload("res://scenes/ui/spell_row.tscn")
const SPELL_ROW_PREFIX: String = "spell_"
const ACTIVE_TAB_BG: Color = Color("#2EC4B6")
const ACTIVE_TAB_HOVER: Color = Color("#3CD6C7")
const ACTIVE_TAB_TEXT: Color = Color("#0E131C")
const INACTIVE_TAB_BG: Color = Color("#1F2744")
const INACTIVE_TAB_HOVER: Color = Color("#293357")
const INACTIVE_TAB_BORDER: Color = Color("#3B4675")
const INACTIVE_TAB_TEXT: Color = Color("#CBD5E1")

var _menu_mode: bool = false
var _active_tab: ShopTab = ShopTab.UPGRADES

@onready var _panel: PanelContainer = $Backdrop/Panel
@onready var _panel_margin: MarginContainer = $Backdrop/Panel/Margin
@onready var _coins_label: Label = $Backdrop/Panel/Margin/Content/Header/CoinBox/Value
@onready var _upgrades_tab: Button = $Backdrop/Panel/Margin/Content/Tabs/UpgradesTab
@onready var _spells_tab: Button = $Backdrop/Panel/Margin/Content/Tabs/SpellsTab
@onready var _upgrades_scroll: TouchScrollContainer = $Backdrop/Panel/Margin/Content/Body/UpgradesScroll
@onready var _upgrades_list: VBoxContainer = $Backdrop/Panel/Margin/Content/Body/UpgradesScroll/UpgradesList
@onready var _spells_scroll: TouchScrollContainer = $Backdrop/Panel/Margin/Content/Body/SpellsScroll
@onready var _spells_list: VBoxContainer = $Backdrop/Panel/Margin/Content/Body/SpellsScroll/SpellsList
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
		AudioManager.bind_disabled_sfx(buy)
		_upgrades_list.add_child(row)

	for spell_data: SpellData in GameState.SPELL_DEFINITIONS:
		var spell_row: PanelContainer = SPELL_ROW_SCENE.instantiate() as PanelContainer
		spell_row.name = StringName(SPELL_ROW_PREFIX + spell_data.spell_id)
		var icon: TextureRect = spell_row.get_node("Content/Icon") as TextureRect
		var title: Label = spell_row.get_node("Content/Details/SpellName") as Label
		var description: Label = spell_row.get_node("Content/Details/Description") as Label
		var equip: Button = spell_row.get_node("Content/Equip") as Button
		var buy: Button = spell_row.get_node("Content/Buy") as Button
		icon.texture = spell_data.icon_texture
		title.text = spell_data.display_name
		description.text = spell_data.description
		equip.pressed.connect(_on_equip_spell_pressed.bind(spell_data))
		buy.pressed.connect(_on_buy_spell_pressed.bind(spell_data))
		AudioManager.bind_disabled_sfx(equip)
		AudioManager.bind_disabled_sfx(buy)
		_spells_list.add_child(spell_row)

	_upgrades_tab.pressed.connect(_on_tab_pressed.bind(ShopTab.UPGRADES))
	_spells_tab.pressed.connect(_on_tab_pressed.bind(ShopTab.SPELLS))
	EventBus.coins_changed.connect(_on_coins_changed)
	EventBus.spell_charges_changed.connect(_on_spell_charges_changed)
	EventBus.equipped_spells_changed.connect(_on_equipped_spells_changed)
	EventBus.debug_state_changed.connect(_on_debug_state_changed)
	_continue_button.pressed.connect(_on_continue_pressed)
	get_viewport().size_changed.connect(_apply_safe_area)
	_set_active_tab(ShopTab.UPGRADES)
	_upgrades_scroll.prepare_children_for_touch()
	_spells_scroll.prepare_children_for_touch()
	_apply_safe_area()


func _apply_safe_area() -> void:
	var viewport: Viewport = get_viewport()
	var safe: Vector4 = UISafeArea.get_margins(viewport)
	var viewport_height: float = viewport.get_visible_rect().size.y
	var half_height: float = minf(330.0, maxf((viewport_height - safe.y - safe.w) * 0.5 - 10.0, 220.0))
	var y_shift: float = (safe.y - safe.w) * 0.5
	_panel.offset_left = safe.x
	_panel.offset_right = -safe.z
	_panel.offset_top = -half_height + y_shift
	_panel.offset_bottom = half_height + y_shift
	UISafeArea.apply_to_margin_container(_panel_margin, Vector4(26.0, 16.0, 26.0, 16.0), viewport)


func close_overlay() -> void:
	AudioManager.play_sfx("ui_click")
	hide()
	_menu_mode = false


func open(won: bool, sector_end: bool) -> void:
	_menu_mode = false
	if sector_end:
		_continue_button.text = "Replay Level"
	elif won:
		_continue_button.text = "Next Level"
	else:
		_continue_button.text = "Retry Level"
	_set_active_tab(ShopTab.UPGRADES)
	_upgrades_scroll.reset_scroll()
	_spells_scroll.reset_scroll()
	_refresh(GameState.coins)
	_purchase_error.hide()
	show()


func open_menu() -> void:
	_menu_mode = true
	_continue_button.text = "Back"
	_set_active_tab(ShopTab.UPGRADES)
	_upgrades_scroll.reset_scroll()
	_spells_scroll.reset_scroll()
	_refresh(GameState.coins)
	_purchase_error.hide()
	show()


func _on_tab_pressed(tab: ShopTab) -> void:
	if _active_tab == tab:
		return
	AudioManager.play_sfx("ui_click")
	_set_active_tab(tab)
	_purchase_error.hide()


func _set_active_tab(tab: ShopTab) -> void:
	_active_tab = tab
	_upgrades_scroll.visible = tab == ShopTab.UPGRADES
	_spells_scroll.visible = tab == ShopTab.SPELLS
	_style_tab_button(_upgrades_tab, tab == ShopTab.UPGRADES)
	_style_tab_button(_spells_tab, tab == ShopTab.SPELLS)


func _style_tab_button(button: Button, is_active: bool) -> void:
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.set_corner_radius_all(10)
	normal.bg_color = ACTIVE_TAB_BG if is_active else INACTIVE_TAB_BG
	if not is_active:
		normal.set_border_width_all(2)
		normal.border_color = INACTIVE_TAB_BORDER

	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	hover.bg_color = ACTIVE_TAB_HOVER if is_active else INACTIVE_TAB_HOVER

	var pressed: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	pressed.bg_color = ACTIVE_TAB_BG if is_active else INACTIVE_TAB_HOVER

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	var text_color: Color = ACTIVE_TAB_TEXT if is_active else INACTIVE_TAB_TEXT
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)


func _on_coins_changed(total: int) -> void:
	if visible:
		_refresh(total)


func _on_spell_charges_changed(_spell_id: String, _count: int) -> void:
	if visible:
		_refresh(GameState.coins)


func _on_equipped_spells_changed(_equipped: Array[String]) -> void:
	if visible:
		_refresh(GameState.coins)


func _on_debug_state_changed() -> void:
	if visible:
		_refresh(GameState.coins)


func _refresh(total: int) -> void:
	_coins_label.text = str(total)
	for data: UpgradeData in GameState.UPGRADE_DEFINITIONS:
		var row: PanelContainer = _upgrades_list.get_node(NodePath(data.id)) as PanelContainer
		var level_label: Label = row.get_node("Content/Level") as Label
		var cost_icon: TextureRect = row.get_node("Content/CostBox/Icon") as TextureRect
		var cost_label: Label = row.get_node("Content/CostBox/Cost") as Label
		var buy: Button = row.get_node("Content/Buy") as Button
		var unlocked: bool = GameState.is_upgrade_unlocked(data)
		if not unlocked:
			row.modulate = Color(0.74, 0.78, 0.88, 0.85)
			level_label.text = "LOCKED"
			cost_icon.visible = false
			cost_label.text = "Clear L%d" % data.required_level_clear
			buy.disabled = true
			continue
		row.modulate = Color.WHITE
		var current_level: int = GameState.get_upgrade_level(data.id)
		var maxed: bool = current_level >= data.max_level
		var cost: int = GameState.get_upgrade_cost(data)
		level_label.text = "Lv. %d / %d" % [current_level, data.max_level]
		cost_icon.visible = not maxed
		cost_label.text = "MAXED" if maxed else str(cost)
		buy.disabled = maxed or total < cost

	for spell_data: SpellData in GameState.SPELL_DEFINITIONS:
		var spell_row: PanelContainer = _spells_list.get_node(NodePath(SPELL_ROW_PREFIX + spell_data.spell_id)) as PanelContainer
		var stock_label: Label = spell_row.get_node("Content/Stock") as Label
		var cost_icon: TextureRect = spell_row.get_node("Content/CostBox/Icon") as TextureRect
		var cost_label: Label = spell_row.get_node("Content/CostBox/Cost") as Label
		var equip: Button = spell_row.get_node("Content/Equip") as Button
		var buy: Button = spell_row.get_node("Content/Buy") as Button
		var unlocked: bool = GameState.is_spell_unlocked(spell_data)
		if not unlocked:
			spell_row.modulate = Color(0.74, 0.78, 0.88, 0.85)
			stock_label.text = "LOCKED"
			cost_icon.visible = false
			cost_label.text = "Clear L%d" % spell_data.required_level_clear
			equip.text = "LOCKED"
			equip.disabled = true
			_style_equip_button(equip, false)
			buy.disabled = true
			continue
		spell_row.modulate = Color.WHITE
		var max_cap: int = GameState.get_effective_spell_max_charges(spell_data)
		var stock: int = GameState.get_spell_charges(spell_data.spell_id)
		var full: bool = stock >= max_cap
		var slot_idx: int = GameState.get_spell_slot_index(spell_data.spell_id)
		stock_label.text = "%d / %d" % [stock, max_cap]
		cost_icon.visible = not full
		cost_label.text = "FULL" if full else str(spell_data.shop_cost)
		equip.disabled = false
		equip.text = "SLOT %d" % (slot_idx + 1) if slot_idx >= 0 else "Equip"
		_style_equip_button(equip, slot_idx >= 0)
		buy.disabled = full or total < spell_data.shop_cost


func _style_equip_button(button: Button, is_equipped: bool) -> void:
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.set_corner_radius_all(8)
	normal.bg_color = ACTIVE_TAB_BG if is_equipped else INACTIVE_TAB_BG
	normal.set_border_width_all(1 if is_equipped else 2)
	normal.border_color = ACTIVE_TAB_HOVER if is_equipped else INACTIVE_TAB_BORDER
	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	hover.bg_color = ACTIVE_TAB_HOVER if is_equipped else INACTIVE_TAB_HOVER
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	var text_color: Color = ACTIVE_TAB_TEXT if is_equipped else INACTIVE_TAB_TEXT
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)


func _on_equip_spell_pressed(data: SpellData) -> void:
	var changed: bool = GameState.toggle_equip_spell(data.spell_id)
	AudioManager.play_sfx("ui_click" if changed else "ui_denied", 0.04)
	_purchase_error.hide()


func _on_buy_pressed(data: UpgradeData) -> void:
	var purchased: bool = GameState.purchase_upgrade(data)
	AudioManager.play_sfx("ui_click" if purchased else "ui_denied", 0.04)
	_purchase_error.text = "Could not buy this upgrade."
	_purchase_error.visible = not purchased


func _on_buy_spell_pressed(data: SpellData) -> void:
	var purchased: bool = GameState.buy_spell(data)
	AudioManager.play_sfx("ui_click" if purchased else "ui_denied", 0.04)
	_purchase_error.text = "Could not buy this spell."
	_purchase_error.visible = not purchased


func _on_continue_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	var was_menu_mode: bool = _menu_mode
	hide()
	_menu_mode = false
	if was_menu_mode:
		return
	EventBus.next_run_requested.emit()
