class_name EndlessCheckpointOverlay
extends CanvasLayer

@onready var _panel: PanelContainer = $Backdrop/Panel
@onready var _panel_margin: MarginContainer = $Backdrop/Panel/Margin
@onready var _title_label: Label = $Backdrop/Panel/Margin/Content/Title
@onready var _pot_card: PanelContainer = $Backdrop/Panel/Margin/Content/PotCard
@onready var _pot_value_label: Label = $Backdrop/Panel/Margin/Content/PotCard/Row/Value
@onready var _pot_detail_label: Label = $Backdrop/Panel/Margin/Content/PotDetail
@onready var _bank_button: Button = $Backdrop/Panel/Margin/Content/Buttons/BankButton
@onready var _push_button: Button = $Backdrop/Panel/Margin/Content/Buttons/PushButton


func _ready() -> void:
	UIStyle.style_display_label(_title_label, 34, UIStyle.CREAM, 8)
	var pot_vial: SpaceDairyStyleBox = UIStyle.make_counter_pill(UIStyle.TEAL)
	pot_vial.content_margin_left = 20.0
	pot_vial.content_margin_right = 20.0
	pot_vial.content_margin_top = 8.0
	pot_vial.content_margin_bottom = 9.0
	_pot_card.add_theme_stylebox_override("panel", pot_vial)
	_pot_value_label.add_theme_font_override("font", UIStyle.BOLD_FONT)
	UIStyle.style_emerald(_bank_button)
	UIStyle.style_primary(_push_button)
	_bank_button.pressed.connect(_on_bank_pressed)
	_push_button.pressed.connect(_on_push_pressed)
	EventBus.endless_checkpoint_reached.connect(_on_checkpoint_reached)
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


func _apply_safe_area() -> void:
	var viewport: Viewport = get_viewport()
	var safe: Vector4 = UISafeArea.get_margins(viewport)
	var viewport_height: float = viewport.get_visible_rect().size.y
	var half_height: float = minf(232.0, maxf((viewport_height - safe.y - safe.w) * 0.5 - 16.0, 185.0))
	var y_shift: float = (safe.y - safe.w) * 0.5
	_panel.offset_left = safe.x
	_panel.offset_right = -safe.z
	_panel.offset_top = -half_height + y_shift
	_panel.offset_bottom = half_height + y_shift
	UISafeArea.apply_to_margin_container(_panel_margin, Vector4(28.0, 34.0, 28.0, 22.0), viewport)


func _on_checkpoint_reached(sector: int, unbanked_coins: int, current_mult: float, next_mult: float) -> void:
	var banked_now: int = int(roundf(float(unbanked_coins) * current_mult))
	_title_label.text = "SECTOR %d CLEARED!" % sector
	_pot_value_label.text = "+%d" % banked_now
	_pot_detail_label.text = "%d x %.1f  •  Next sector: x%.1f" % [unbanked_coins, current_mult, next_mult]
	_bank_button.text = "BANK  +%d" % banked_now
	_push_button.text = "CONTINUE  (x%.1f)" % next_mult
	show()


func _on_bank_pressed() -> void:
	AudioManager.play_sfx("powerup", 0.05)
	hide()
	EventBus.endless_decision_made.emit(true)


func _on_push_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	hide()
	EventBus.endless_decision_made.emit(false)
