class_name HangarOverlay
extends CanvasLayer

enum HangarTab { SHIPS, MEDALS }

const BOLD_FONT: FontFile = preload("res://assets/fonts/ChakraPetch-Bold.ttf")
const MEDAL_BOSS_ICON: Texture2D = preload("res://assets/sprites/ui/medal_boss.svg")
const MEDAL_STAR_ICON: Texture2D = preload("res://assets/sprites/ui/medal_star.svg")
const MEDAL_COMBAT_ICON: Texture2D = preload("res://assets/sprites/ui/medal_combat.svg")
const MEDAL_HAZARD_ICON: Texture2D = preload("res://assets/sprites/ui/medal_hazard.svg")
const MEDAL_SPELL_ICON: Texture2D = preload("res://assets/sprites/ui/medal_spell.svg")
const COIN_ICON: Texture2D = preload("res://assets/sprites/pickups/coin.svg")
const CARD_BG: Color = Color(0.098, 0.125, 0.224, 0.96)
const CARD_LOCKED_BG: Color = Color(0.068, 0.086, 0.160, 0.88)
const CARD_CLAIMABLE_BG: Color = Color(0.184, 0.153, 0.082, 0.96)
const CARD_CLAIMED_BG: Color = Color(0.078, 0.165, 0.192, 0.94)
const CARD_BORDER: Color = Color("#12162A")
const CLAIMABLE_BORDER: Color = Color("#FFD166")
const CLAIMED_BORDER: Color = Color("#2EC4B6")
const PROGRESS_TRACK: Color = Color(0.055, 0.071, 0.133, 1.0)
const PROGRESS_FILL: Color = Color("#2EC4B6")

var _active_tab: HangarTab = HangarTab.SHIPS
var _displayed_coins: int = 0
var _coin_tween: Tween

@onready var _backdrop: ColorRect = $Backdrop
@onready var _panel: PanelContainer = $Backdrop/Panel
@onready var _panel_margin: MarginContainer = $Backdrop/Panel/Margin
@onready var _stars_label: Label = $Backdrop/Panel/Margin/Content/Header/Stars
@onready var _coin_box: HBoxContainer = $Backdrop/Panel/Margin/Content/Header/CoinBox
@onready var _coins_label: Label = $Backdrop/Panel/Margin/Content/Header/CoinBox/Value
@onready var _ships_tab: Button = $Backdrop/Panel/Margin/Content/Tabs/ShipsTab
@onready var _medals_tab: Button = $Backdrop/Panel/Margin/Content/Tabs/MedalsTab
@onready var _ships_scroll: TouchScrollContainer = $Backdrop/Panel/Margin/Content/Body/ShipsScroll
@onready var _ships_grid: GridContainer = $Backdrop/Panel/Margin/Content/Body/ShipsScroll/ShipsGrid
@onready var _medals_scroll: TouchScrollContainer = $Backdrop/Panel/Margin/Content/Body/MedalsScroll
@onready var _medals_list: GridContainer = $Backdrop/Panel/Margin/Content/Body/MedalsScroll/MedalsList
@onready var _close_button: Button = $Backdrop/Panel/Margin/Content/Footer/Close


func _ready() -> void:
	UIStyle.style_quiet(_close_button, 12)
	_ships_tab.pressed.connect(_on_tab_pressed.bind(HangarTab.SHIPS))
	_medals_tab.pressed.connect(_on_tab_pressed.bind(HangarTab.MEDALS))
	_close_button.pressed.connect(close_overlay)
	EventBus.coins_changed.connect(_on_state_updated)
	EventBus.ship_equipped.connect(_on_string_state_updated)
	EventBus.achievement_claimed.connect(_on_string_state_updated)
	EventBus.debug_state_changed.connect(_on_debug_state_changed)
	get_viewport().size_changed.connect(_apply_safe_area)
	_displayed_coins = GameState.coins
	_apply_safe_area()


func open(initial_tab: HangarTab = HangarTab.SHIPS) -> void:
	var target_tab: HangarTab = initial_tab
	if initial_tab == HangarTab.SHIPS and GameState.get_unclaimed_achievement_count() > 0:
		target_tab = HangarTab.MEDALS
	_set_active_tab(target_tab)
	_ships_scroll.reset_scroll()
	_medals_scroll.reset_scroll()
	_displayed_coins = GameState.coins
	_coins_label.text = str(_displayed_coins)
	_refresh_all()
	show()


func _on_debug_state_changed() -> void:
	if visible:
		_displayed_coins = GameState.coins
		_coins_label.text = str(_displayed_coins)
		_refresh_all()


func close_overlay() -> void:
	if not visible:
		return
	AudioManager.play_sfx("ui_click")
	hide()


func _apply_safe_area() -> void:
	var viewport: Viewport = get_viewport()
	var safe: Vector4 = UISafeArea.get_margins(viewport)
	var viewport_height: float = viewport.get_visible_rect().size.y
	var half_height: float = minf(332.0, maxf((viewport_height - safe.y - safe.w) * 0.5 - 10.0, 220.0))
	var y_shift: float = (safe.y - safe.w) * 0.5
	_panel.offset_left = safe.x
	_panel.offset_right = -safe.z
	_panel.offset_top = -half_height + y_shift
	_panel.offset_bottom = half_height + y_shift
	UISafeArea.apply_to_margin_container(_panel_margin, Vector4(24.0, 16.0, 24.0, 16.0), viewport)


func _on_tab_pressed(tab: HangarTab) -> void:
	if _active_tab == tab:
		return
	AudioManager.play_sfx("ui_click")
	_set_active_tab(tab)


func _set_active_tab(tab: HangarTab) -> void:
	_active_tab = tab
	_ships_scroll.visible = tab == HangarTab.SHIPS
	_medals_scroll.visible = tab == HangarTab.MEDALS
	UIStyle.style_tab(_ships_tab, tab == HangarTab.SHIPS, UIStyle.TEAL)
	UIStyle.style_tab(_medals_tab, tab == HangarTab.MEDALS, UIStyle.GOLD)


func _on_state_updated(new_coins: int) -> void:
	if visible:
		_animate_coins_to(new_coins)
		_refresh_all()


func _on_string_state_updated(_value: String) -> void:
	if visible:
		_refresh_all()


func _animate_coins_to(target_coins: int) -> void:
	if _coin_tween != null and _coin_tween.is_running():
		_coin_tween.kill()
	if target_coins == _displayed_coins:
		_coins_label.text = str(target_coins)
		return
	var start_val: int = _displayed_coins
	_coin_tween = create_tween()
	_coin_tween.tween_method(func(val: int) -> void:
		_displayed_coins = val
		_coins_label.text = str(val)
	, start_val, target_coins, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	UIStyle.pop_control(_coin_box, 1.18, 0.24)


func _refresh_all() -> void:
	_stars_label.text = "★ %d / %d" % [GameState.get_total_stars(), GameState.get_max_total_stars()]
	var unclaimed: int = GameState.get_unclaimed_achievement_count()
	_medals_tab.text = "MEDALS (%d)" % unclaimed if unclaimed > 0 else "MEDALS"
	_rebuild_ships()
	_rebuild_medals()
	_ships_scroll.prepare_children_for_touch()
	_medals_scroll.prepare_children_for_touch()


func _rebuild_ships() -> void:
	for child: Node in _ships_grid.get_children():
		child.queue_free()
	var equipped_id: String = GameState.get_equipped_ship().ship_id
	for ship: ShipData in GameState.SHIP_DEFINITIONS:
		var unlocked: bool = GameState.is_ship_unlocked(ship.ship_id)
		var equipped: bool = ship.ship_id == equipped_id
		var gate_met: bool = GameState.is_ship_gate_met(ship)
		var free_by_stars: bool = GameState.can_unlock_ship_by_stars(ship)

		var card: PanelContainer = PanelContainer.new()
		card.custom_minimum_size = Vector2(0.0, 210.0)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var card_bg: Color = CARD_BG if unlocked or gate_met else CARD_LOCKED_BG
		var card_border: Color = ship.accent_color if equipped else (CLAIMABLE_BORDER if (not unlocked and free_by_stars) else CARD_BORDER)
		card.add_theme_stylebox_override("panel", UIStyle.make_card_box(card_bg, card_border, 3 if equipped or (not unlocked and free_by_stars) else 2, 14))
		_ships_grid.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		card.add_child(row)

		var preview: TextureRect = TextureRect.new()
		preview.custom_minimum_size = Vector2(104.0, 104.0)
		preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		preview.texture = ship.sprite_texture
		preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		preview.modulate = Color.WHITE if unlocked else Color(0.45, 0.50, 0.64, 0.78)
		row.add_child(preview)

		var info: VBoxContainer = VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 4)
		row.add_child(info)

		var name_label: Label = Label.new()
		name_label.text = ship.display_name.to_upper()
		name_label.add_theme_font_override("font", BOLD_FONT)
		name_label.add_theme_font_size_override("font_size", 19)
		name_label.add_theme_color_override("font_color", ship.accent_color if equipped else Color("#FFF7E8"))
		info.add_child(name_label)

		var stats_box: VBoxContainer = VBoxContainer.new()
		stats_box.add_theme_constant_override("separation", 4)
		stats_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var hull_ratio: float = clampf(float(5 + ship.max_hp_mod) / 7.0, 0.20, 1.0)
		var power_ratio: float = clampf((ship.damage_mult - 0.80) / 0.40, 0.20, 1.0)
		var rate_ratio: float = clampf((ship.fire_rate_mult - 0.80) / 0.42, 0.20, 1.0)
		var speed_ratio: float = clampf((ship.drag_agility_mult - 0.85) / 0.35, 0.20, 1.0)
		stats_box.add_child(_make_stat_bar("HULL", hull_ratio, Color("#4ADE80")))
		stats_box.add_child(_make_stat_bar("POWER", power_ratio, Color("#FF5C77")))
		stats_box.add_child(_make_stat_bar("FIRE", rate_ratio, Color("#FFD166")))
		stats_box.add_child(_make_stat_bar("SPEED", speed_ratio, Color("#38BDF8")))
		info.add_child(stats_box)

		var perks: Array[String] = _get_ship_perk_tags(ship)
		if not perks.is_empty():
			var perk_row: HBoxContainer = HBoxContainer.new()
			perk_row.add_theme_constant_override("separation", 6)
			for tag_text: String in perks:
				perk_row.add_child(_make_perk_chip(tag_text, ship.accent_color))
			info.add_child(perk_row)

		var req_label: Label = Label.new()
		req_label.add_theme_font_size_override("font_size", 13)
		if equipped:
			req_label.text = "ACTIVE"
			req_label.add_theme_color_override("font_color", ship.accent_color)
		elif unlocked:
			req_label.text = "UNLOCKED"
			req_label.add_theme_color_override("font_color", Color("#94A3B8"))
		elif not gate_met:
			req_label.text = "Clear Level %d" % ship.required_level_clear
			req_label.add_theme_color_override("font_color", Color("#94A3B8"))
		elif free_by_stars:
			req_label.text = "FREE UNLOCK"
			req_label.add_theme_color_override("font_color", CLAIMABLE_BORDER)
		else:
			req_label.text = "FREE at %d ★" % ship.unlock_stars
			req_label.add_theme_color_override("font_color", Color("#FFD166"))
		info.add_child(req_label)

		var action: Button = Button.new()
		action.custom_minimum_size = Vector2(0, 44)
		action.focus_mode = Control.FOCUS_NONE
		if equipped:
			action.text = "EQUIPPED"
			UIStyle.style_quiet(action, 10)
			action.disabled = true
		elif unlocked:
			action.text = "EQUIP"
			UIStyle.style_secondary(action, 10)
			action.pressed.connect(_on_equip_ship_pressed.bind(ship.ship_id))
		elif not gate_met:
			action.text = "CLEAR LVL %d" % ship.required_level_clear
			UIStyle.style_quiet(action, 10)
			action.disabled = true
		elif free_by_stars:
			action.text = "CLAIM FREE ★"
			UIStyle.style_primary(action, 10)
			action.pressed.connect(_on_unlock_ship_pressed.bind(ship))
		else:
			action.icon = COIN_ICON
			action.expand_icon = true
			action.text = "%d" % ship.unlock_cost
			UIStyle.style_secondary(action, 10)
			action.disabled = GameState.coins < ship.unlock_cost
			action.pressed.connect(_on_unlock_ship_pressed.bind(ship))
		AudioManager.bind_disabled_sfx(action)
		info.add_child(action)


func _rebuild_medals() -> void:
	for child: Node in _medals_list.get_children():
		child.queue_free()

	var ordered: Array[AchievementData] = []
	for data: AchievementData in GameState.ACHIEVEMENT_DEFINITIONS:
		if GameState.is_achievement_unlocked(data.id) and not GameState.is_achievement_claimed(data.id):
			ordered.append(data)
	for data: AchievementData in GameState.ACHIEVEMENT_DEFINITIONS:
		if not GameState.is_achievement_unlocked(data.id):
			ordered.append(data)
	for data: AchievementData in GameState.ACHIEVEMENT_DEFINITIONS:
		if GameState.is_achievement_claimed(data.id):
			ordered.append(data)

	for data: AchievementData in ordered:
		var unlocked: bool = GameState.is_achievement_unlocked(data.id)
		var claimed: bool = GameState.is_achievement_claimed(data.id)
		var claimable: bool = unlocked and not claimed
		var progress: int = GameState.get_achievement_progress(data)

		var card: PanelContainer = PanelContainer.new()
		card.custom_minimum_size = Vector2(0, 128)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bg: Color = CARD_CLAIMABLE_BG if claimable else (CARD_CLAIMED_BG if claimed else CARD_LOCKED_BG)
		var border: Color = CLAIMABLE_BORDER if claimable else (CLAIMED_BORDER if claimed else CARD_BORDER)
		card.add_theme_stylebox_override("panel", UIStyle.make_card_box(bg, border, 3 if claimable else 2, 14))
		_medals_list.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var badge_wrap: CenterContainer = CenterContainer.new()
		badge_wrap.custom_minimum_size = Vector2(68.0, 68.0)
		badge_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(badge_wrap)

		var icon: TextureRect = TextureRect.new()
		icon.custom_minimum_size = Vector2(64.0, 64.0)
		icon.texture = _get_medal_icon(data)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.modulate = Color.WHITE if unlocked else Color(0.32, 0.36, 0.48, 0.55)
		badge_wrap.add_child(icon)

		var col: VBoxContainer = VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		col.add_theme_constant_override("separation", 5)
		row.add_child(col)

		var title_label: Label = Label.new()
		title_label.text = data.display_name.to_upper()
		title_label.add_theme_font_override("font", BOLD_FONT)
		title_label.add_theme_font_size_override("font_size", 16)
		title_label.add_theme_color_override("font_color", CLAIMABLE_BORDER if claimable else (Color("#FFF7E8") if claimed else Color("#CBD5E1")))
		col.add_child(title_label)

		var desc_label: Label = Label.new()
		desc_label.text = data.description
		desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_label.add_theme_font_size_override("font_size", 13)
		desc_label.add_theme_color_override("font_color", Color("#CBD5E1") if claimable else Color("#94A3B8"))
		col.add_child(desc_label)

		if not unlocked:
			var prog_row: HBoxContainer = HBoxContainer.new()
			prog_row.add_theme_constant_override("separation", 8)
			var bar: ProgressBar = ProgressBar.new()
			bar.custom_minimum_size = Vector2(0, 8)
			bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bar.max_value = float(maxi(data.target_value, 1))
			bar.value = float(progress)
			bar.show_percentage = false
			var track: StyleBoxFlat = StyleBoxFlat.new()
			track.bg_color = PROGRESS_TRACK
			track.set_corner_radius_all(4)
			var fill: StyleBoxFlat = StyleBoxFlat.new()
			fill.bg_color = PROGRESS_FILL
			fill.set_corner_radius_all(4)
			bar.add_theme_stylebox_override("background", track)
			bar.add_theme_stylebox_override("fill", fill)
			prog_row.add_child(bar)

			var prog_text: Label = Label.new()
			prog_text.text = "%d/%d" % [progress, data.target_value]
			prog_text.add_theme_font_override("font", BOLD_FONT)
			prog_text.add_theme_font_size_override("font_size", 12)
			prog_text.add_theme_color_override("font_color", Color("#94A3B8"))
			prog_row.add_child(prog_text)
			col.add_child(prog_row)

		var footer_row: HBoxContainer = HBoxContainer.new()
		footer_row.add_theme_constant_override("separation", 8)
		col.add_child(footer_row)

		if data.reward_coins > 0:
			var reward_pill: HBoxContainer = HBoxContainer.new()
			reward_pill.add_theme_constant_override("separation", 4)
			reward_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var coin_icon: TextureRect = TextureRect.new()
			coin_icon.custom_minimum_size = Vector2(16.0, 16.0)
			coin_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			coin_icon.texture = COIN_ICON
			coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			reward_pill.add_child(coin_icon)
			var coin_text: Label = Label.new()
			coin_text.text = "+%d" % data.reward_coins
			coin_text.add_theme_font_override("font", BOLD_FONT)
			coin_text.add_theme_font_size_override("font_size", 14)
			coin_text.add_theme_color_override("font_color", CLAIMABLE_BORDER if not claimed else Color("#7B8AA4"))
			reward_pill.add_child(coin_text)
			footer_row.add_child(reward_pill)

		var spell_reward: String = _format_spell_reward(data)
		if not spell_reward.is_empty():
			var spell_label: Label = Label.new()
			spell_label.text = spell_reward
			spell_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			spell_label.add_theme_font_override("font", BOLD_FONT)
			spell_label.add_theme_font_size_override("font_size", 12)
			spell_label.add_theme_color_override("font_color", Color("#93C5FD") if not claimed else Color("#64748B"))
			footer_row.add_child(spell_label)

		var spacer: Control = Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		footer_row.add_child(spacer)

		if claimable:
			var claim_btn: Button = Button.new()
			claim_btn.custom_minimum_size = Vector2(96.0, 38.0)
			claim_btn.focus_mode = Control.FOCUS_NONE
			claim_btn.text = "CLAIM"
			UIStyle.style_primary(claim_btn, 10)
			claim_btn.pressed.connect(_on_claim_medal_pressed.bind(data, claim_btn))
			footer_row.add_child(claim_btn)
		elif claimed:
			footer_row.add_child(_make_perk_chip("✓ COLLECTED", Color("#4ADE80")))


func _get_medal_icon(data: AchievementData) -> Texture2D:
	match data.metric:
		AchievementData.MetricType.BOSS_ONE_DEFEATED, AchievementData.MetricType.BOSS_TWO_DEFEATED, AchievementData.MetricType.BOSS_THREE_DEFEATED, AchievementData.MetricType.BOSS_FOUR_DEFEATED, AchievementData.MetricType.BOSS_FIVE_DEFEATED, AchievementData.MetricType.BOSS_SIX_DEFEATED:
			return MEDAL_BOSS_ICON
		AchievementData.MetricType.TOTAL_STARS:
			return MEDAL_STAR_ICON
		AchievementData.MetricType.METEORS_DESTROYED, AchievementData.MetricType.MINES_DESTROYED:
			return MEDAL_HAZARD_ICON
		AchievementData.MetricType.SPELLS_CAST:
			return MEDAL_SPELL_ICON
		_:
			return MEDAL_COMBAT_ICON


func _make_stat_bar(label_text: String, fill_ratio: float, bar_color: Color) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var label: Label = Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(52.0, 0.0)
	label.add_theme_font_override("font", BOLD_FONT)
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color("#94A3B8"))
	row.add_child(label)

	var bar: ProgressBar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(0.0, 8.0)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.max_value = 1.0
	bar.value = clampf(fill_ratio, 0.05, 1.0)
	bar.show_percentage = false
	var track: StyleBoxFlat = StyleBoxFlat.new()
	track.bg_color = PROGRESS_TRACK
	track.set_corner_radius_all(4)
	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = bar_color
	fill.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", track)
	bar.add_theme_stylebox_override("fill", fill)
	row.add_child(bar)

	return row


func _get_ship_perk_tags(ship: ShipData) -> Array[String]:
	var tags: Array[String] = []
	if ship.starts_with_shield:
		tags.append("START SHIELD")
	if ship.energy_gain_mult > 1.05:
		tags.append("+%d%% ENERGY" % int(roundf((ship.energy_gain_mult - 1.0) * 100.0)))
	if ship.crit_chance_bonus > 0.01:
		tags.append("+%d%% CRIT" % int(roundf(ship.crit_chance_bonus * 100.0)))
	if ship.spell_cooldown_mult < 0.99:
		tags.append("-%d%% SPELL CD" % int(roundf((1.0 - ship.spell_cooldown_mult) * 100.0)))
	if not ship.starting_free_spell_id.is_empty():
		var spell_label: String = "NOVA"
		if ship.starting_free_spell_id == "mirror_aegis":
			spell_label = "AEGIS"
		tags.append("FREE %s" % spell_label)
	if ship.magnet_bonus > 0.0 and tags.size() < 2:
		tags.append("+%d MAGNET" % int(roundf(ship.magnet_bonus)))
	if ship.score_mult > 1.01 and tags.size() < 2:
		tags.append("+%d%% SCORE" % int(roundf((ship.score_mult - 1.0) * 100.0)))
	if tags.size() > 2:
		tags = tags.slice(0, 2)
	return tags


func _make_perk_chip(text_value: String, tint: Color) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(tint.r, tint.g, tint.b, 0.16)
	style.border_color = Color(tint.r, tint.g, tint.b, 0.72)
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 2.0
	style.content_margin_bottom = 2.0
	panel.add_theme_stylebox_override("panel", style)
	var label: Label = Label.new()
	label.text = text_value
	label.add_theme_font_override("font", BOLD_FONT)
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", tint)
	panel.add_child(label)
	return panel


func _format_spell_reward(data: AchievementData) -> String:
	if data.reward_spell_id.is_empty() or data.reward_spell_count <= 0:
		return ""
	var spell_name: String = "Spell"
	match data.reward_spell_id:
		"nova_bomb":
			spell_name = "Nova"
		"emp_zap":
			spell_name = "EMP"
		"orbital_wingman":
			spell_name = "Wingman"
		"mirror_aegis":
			spell_name = "Aegis"
		"cream_vortex":
			spell_name = "Vortex"
		"hyper_beam":
			spell_name = "Beam"
	return "+%d %s" % [data.reward_spell_count, spell_name]


func _on_equip_ship_pressed(ship_id: String) -> void:
	if GameState.equip_ship(ship_id):
		AudioManager.play_sfx("ui_click")


func _on_unlock_ship_pressed(ship: ShipData) -> void:
	if GameState.unlock_ship(ship):
		AudioManager.play_sfx("powerup")
	else:
		AudioManager.play_sfx("ui_denied", 0.04, -3.0)


func _on_claim_medal_pressed(data: AchievementData, source_btn: Button) -> void:
	var origin: Vector2 = source_btn.global_position + source_btn.size * 0.5 if is_instance_valid(source_btn) else _panel.global_position + _panel.size * 0.5
	var target: Vector2 = _coin_box.global_position + _coin_box.size * 0.5
	if GameState.claim_achievement(data):
		AudioManager.play_sfx("powerup")
		UIStyle.spawn_flying_coins(_backdrop, origin, target, 6, func() -> void:
			AudioManager.play_sfx("coin", 0.06, -2.0)
			UIStyle.pop_control(_coin_box, 1.24, 0.22)
		)
	else:
		AudioManager.play_sfx("ui_click")
