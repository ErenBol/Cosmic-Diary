extends Node2D

const PICKUP_SCENE: PackedScene = preload("res://scenes/pickups/powerup_pickup.tscn")
const JACKPOT_PICKUP: PickupData = preload("res://resources/pickups/jackpot_chest.tres")
const DROP_CHANCE: float = 0.20
const SPELL_DROP_CHANCE: float = 0.06
const DROP_TABLE: Array[PickupData] = [
	preload("res://resources/pickups/hp_restore.tres"),
	preload("res://resources/pickups/crate_red_shotgun.tres"),
	preload("res://resources/pickups/crate_blue_lance.tres"),
	preload("res://resources/pickups/crate_green_twin.tres"),
	preload("res://resources/pickups/crate_white_homing.tres"),
	preload("res://resources/pickups/double_attack.tres"),
	preload("res://resources/pickups/time_slow.tres"),
]
const SPELL_DROP_TABLE: Array[PickupData] = [
	preload("res://resources/pickups/spell_nova_bomb.tres"),
	preload("res://resources/pickups/spell_emp_zap.tres"),
	preload("res://resources/pickups/spell_orbital_wingman.tres"),
	preload("res://resources/pickups/spell_mirror_aegis.tres"),
	preload("res://resources/pickups/spell_cream_vortex.tres"),
	preload("res://resources/pickups/spell_hyper_beam.tres"),
]

var _enemies_remaining: int
var _wave_guaranteed_drop: bool = false
var _last_elite_kill_frame: int = -1


func _ready() -> void:
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.wave_enemy_count.connect(_on_wave_enemy_count)
	EventBus.elite_killed.connect(_on_elite_killed)


func reset_all() -> void:
	_enemies_remaining = 0
	_wave_guaranteed_drop = false
	_last_elite_kill_frame = -1
	for child: Node in get_children():
		if child is PowerupPickup:
			child.queue_free()


func _on_wave_enemy_count(enemy_count: int, guaranteed_drop: bool) -> void:
	_enemies_remaining = enemy_count
	_wave_guaranteed_drop = guaranteed_drop


func _on_enemy_killed(enemy_data: EnemyData, world_position: Vector2) -> void:
	if enemy_data is BossData:
		return
	var is_final_enemy: bool = _enemies_remaining == 1
	_enemies_remaining = maxi(_enemies_remaining - 1, 0)
	if Engine.get_physics_frames() == _last_elite_kill_frame:
		return
	if is_final_enemy and _wave_guaranteed_drop:
		_spawn_pickup.call_deferred(world_position, _roll_standard_or_jackpot())
		return
	var roll: float = randf()
	if roll < SPELL_DROP_CHANCE:
		var spell_or_jackpot: PickupData = JACKPOT_PICKUP if GameState.roll_jackpot_pickup() else _roll_unlocked_spell_pickup()
		_spawn_pickup.call_deferred(world_position, spell_or_jackpot)
	elif roll < SPELL_DROP_CHANCE + DROP_CHANCE:
		_spawn_pickup.call_deferred(world_position, _roll_standard_or_jackpot())
	elif enemy_data.coin_value > 0:
		EventBus.coin_drop_requested.emit(world_position, enemy_data.coin_value)


func _on_elite_killed(world_position: Vector2) -> void:
	_last_elite_kill_frame = Engine.get_physics_frames()
	_spawn_pickup.call_deferred(world_position, _roll_standard_or_jackpot())


func _roll_standard_or_jackpot() -> PickupData:
	if GameState.roll_jackpot_pickup():
		return JACKPOT_PICKUP
	return _roll_from_table(DROP_TABLE)


func _roll_unlocked_spell_pickup() -> PickupData:
	var eligible: Array[PickupData] = []
	for data: PickupData in SPELL_DROP_TABLE:
		var spell_data: SpellData = GameState.get_spell_data(data.spell_id)
		if spell_data != null and GameState.is_spell_unlocked(spell_data):
			eligible.append(data)
	if eligible.is_empty():
		return SPELL_DROP_TABLE[0]
	return _roll_from_table(eligible)


func _spawn_pickup(world_position: Vector2, data: PickupData) -> void:
	var pickup: PowerupPickup = PICKUP_SCENE.instantiate()
	pickup.pickup_data = data
	pickup.position = to_local(world_position)
	add_child(pickup)


func _roll_from_table(table: Array[PickupData]) -> PickupData:
	var total_weight: float = 0.0
	for data: PickupData in table:
		total_weight += data.weight

	var remaining: float = randf() * total_weight
	for data: PickupData in table:
		remaining -= data.weight
		if remaining < 0.0:
			return data
	return table.back()
