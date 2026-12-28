extends Node2D

const PICKUP_SCENE: PackedScene = preload("res://scenes/pickups/powerup_pickup.tscn")
const DROP_CHANCE: float = 0.20
const DROP_TABLE: Array[PickupData] = [
	preload("res://resources/pickups/hp_restore.tres"),
	preload("res://resources/pickups/crate_red_shotgun.tres"),
	preload("res://resources/pickups/crate_blue_lance.tres"),
	preload("res://resources/pickups/crate_green_twin.tres"),
	preload("res://resources/pickups/crate_white_homing.tres"),
	preload("res://resources/pickups/double_attack.tres"),
	preload("res://resources/pickups/time_slow.tres"),
]

var _enemies_remaining: int


func _ready() -> void:
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.wave_enemy_count.connect(_on_wave_enemy_count)


func _on_wave_enemy_count(enemy_count: int) -> void:
	_enemies_remaining = enemy_count


func _on_enemy_killed(enemy_data: EnemyData, world_position: Vector2) -> void:
	if enemy_data is BossData:
		return
	var is_final_enemy: bool = _enemies_remaining == 1
	_enemies_remaining = maxi(_enemies_remaining - 1, 0)
	if is_final_enemy or randf() < DROP_CHANCE:
		_spawn_pickup.call_deferred(world_position)
	elif enemy_data.coin_value > 0:
		EventBus.coin_drop_requested.emit(world_position, enemy_data.coin_value)


func _spawn_pickup(world_position: Vector2) -> void:
	var pickup: PowerupPickup = PICKUP_SCENE.instantiate()
	pickup.pickup_data = _roll_pickup()
	pickup.position = to_local(world_position)
	add_child(pickup)


func _roll_pickup() -> PickupData:
	var total_weight: float = 0.0
	for data: PickupData in DROP_TABLE:
		total_weight += data.weight

	var remaining: float = randf() * total_weight
	for data: PickupData in DROP_TABLE:
		remaining -= data.weight
		if remaining < 0.0:
			return data
	return DROP_TABLE.back()
