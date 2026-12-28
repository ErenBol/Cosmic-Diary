class_name UpgradeShop
extends CanvasLayer

const UPGRADE_ROW_SCENE: PackedScene = preload("res://scenes/ui/upgrade_row.tscn")

var _menu_mode: bool = false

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
	EventBus.coins_changed.connect(_on_coins_changed)
	_continue_button.pressed.connect(_on_continue_pressed)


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


func _on_buy_pressed(data: UpgradeData) -> void:
	var purchased: bool = GameState.purchase_upgrade(data)
	AudioManager.play_sfx("ui_click")
	_purchase_error.visible = not purchased


func _on_continue_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	if _menu_mode:
		hide()
		_menu_mode = false
		return
	EventBus.next_run_requested.emit()
