class_name RunModManager
extends Node

const MOD_POOL: Array[RunModData] = [
	preload("res://resources/run_mods/ricochet_milk.tres"),
	preload("res://resources/run_mods/combo_overclock.tres"),
	preload("res://resources/run_mods/glass_cannon.tres"),
	preload("res://resources/run_mods/vampire_cream.tres"),
	preload("res://resources/run_mods/graze_shield.tres"),
	preload("res://resources/run_mods/second_wind.tres"),
	preload("res://resources/run_mods/mine_hijacker.tres"),
	preload("res://resources/run_mods/spell_recycler.tres"),
	preload("res://resources/run_mods/lucky_magnet.tres"),
]

var active_mods: Array[RunModData] = []
var active_mod_ids: Dictionary[String, bool] = {}
var active_synergy_id: String = ""
var _draft_open: bool = false


func _ready() -> void:
	add_to_group(&"run_mod_manager")
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.spell_cast.connect(_on_spell_cast)
	EventBus.run_mod_selected.connect(_on_run_mod_selected)


func has_mod(mod_id: String) -> bool:
	return active_mod_ids.has(mod_id)


func has_synergy(synergy_id: String) -> bool:
	return active_synergy_id == synergy_id


func is_draft_open() -> bool:
	return _draft_open


func get_active_mods() -> Array[RunModData]:
	return active_mods.duplicate()


func get_active_synergy_info() -> Dictionary:
	match active_synergy_id:
		"super_nova_rounds":
			return {
				"title": "SUPER NOVA ROUNDS",
				"description": "Every 5th shot fires a 2.2x piercing mega-bolt!",
				"color": Color("#FF5C77"),
			}
		"fortress_cream":
			return {
				"title": "FORTRESS CREAM",
				"description": "Instant Shield + heals trigger mini Time Slow!",
				"color": Color("#4ADE80"),
			}
		"jackpot_cascade":
			return {
				"title": "JACKPOT CASCADE",
				"description": "20% bonus coin burst on kills + 2x shrapnel!",
				"color": Color("#FFD166"),
			}
	return {}


func build_draft_options() -> Array[RunModData]:
	var available_by_tag: Dictionary[int, Array] = {
		RunModData.Tag.STRIKE: [],
		RunModData.Tag.GUARD: [],
		RunModData.Tag.CHAOS: [],
	}
	for mod_data: RunModData in MOD_POOL:
		if not has_mod(mod_data.id):
			(available_by_tag[mod_data.tag] as Array).append(mod_data)

	var options: Array[RunModData] = []
	if active_mods.size() == 1:
		var matching_tag: int = active_mods[0].tag
		var matching_options: Array = available_by_tag[matching_tag] as Array
		if matching_options.is_empty():
			return []
		matching_options.shuffle()
		options.append(matching_options[0] as RunModData)
		for tag: int in [RunModData.Tag.STRIKE, RunModData.Tag.GUARD, RunModData.Tag.CHAOS]:
			if tag == matching_tag:
				continue
			var tagged_options: Array = available_by_tag[tag] as Array
			if tagged_options.is_empty():
				return []
			tagged_options.shuffle()
			options.append(tagged_options[0] as RunModData)
	else:
		for tag: int in [RunModData.Tag.STRIKE, RunModData.Tag.GUARD, RunModData.Tag.CHAOS]:
			var tagged_options: Array = available_by_tag[tag] as Array
			if tagged_options.is_empty():
				continue
			tagged_options.shuffle()
			options.append(tagged_options[0] as RunModData)
	options.shuffle()
	return options


func request_draft() -> bool:
	var options: Array[RunModData] = build_draft_options()
	if options.size() != 3:
		return false
	_draft_open = true
	var matching_tag: int = -1 if active_mods.is_empty() else active_mods[0].tag
	EventBus.run_draft_requested.emit(options, matching_tag)
	return true


func select_mod(mod_data: RunModData) -> void:
	if mod_data == null or has_mod(mod_data.id):
		return
	active_mods.append(mod_data)
	active_mod_ids[mod_data.id] = true
	_draft_open = false
	EventBus.run_mod_selected.emit(mod_data)
	if active_mods.size() < 2 or not active_synergy_id.is_empty():
		return
	for candidate: RunModData in active_mods:
		if candidate != mod_data and candidate.tag == mod_data.tag:
			_unlock_synergy(mod_data.tag)
			return


func reset_for_run() -> void:
	active_mods.clear()
	active_mod_ids.clear()
	active_synergy_id = ""
	_draft_open = false


func _unlock_synergy(tag: int) -> void:
	match tag:
		RunModData.Tag.STRIKE:
			active_synergy_id = "super_nova_rounds"
			EventBus.run_synergy_unlocked.emit("super_nova_rounds", "SYNERGY: SUPER NOVA ROUNDS", "Every 5th shot fires a 2.2x piercing mega-bolt!", Color("#FF5C77"))
		RunModData.Tag.GUARD:
			active_synergy_id = "fortress_cream"
			EventBus.run_synergy_unlocked.emit("fortress_cream", "SYNERGY: FORTRESS CREAM", "Instant Shield + heals trigger mini Time Slow!", Color("#4ADE80"))
		RunModData.Tag.CHAOS:
			active_synergy_id = "jackpot_cascade"
			EventBus.run_synergy_unlocked.emit("jackpot_cascade", "SYNERGY: JACKPOT CASCADE", "20% bonus coin burst on kills + 2x shrapnel!", Color("#FFD166"))


func _on_enemy_killed(enemy_data: EnemyData, world_position: Vector2) -> void:
	if not has_synergy("jackpot_cascade") or enemy_data is BossData or randf() >= 0.20:
		return
	EventBus.coin_drop_requested.emit(world_position + Vector2(-10.0, -8.0), 1)
	EventBus.coin_drop_requested.emit(world_position + Vector2(10.0, 8.0), 1)


func _on_spell_cast(spell_id: String) -> void:
	if not has_mod("spell_recycler") or randf() >= 0.40:
		return
	if GameState.add_spell_charge(spell_id, 1):
		var player_node: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
		var callout_position: Vector2 = player_node.global_position if player_node != null else Vector2.ZERO
		EventBus.callout_requested.emit(callout_position, "REFUND!", Color("#FFD166"))


func _on_run_mod_selected(_mod_data: RunModData) -> void:
	_draft_open = false
