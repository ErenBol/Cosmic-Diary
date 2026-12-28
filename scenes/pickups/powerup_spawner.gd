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

var _last_kill_position: Vector2
var _has_kill_this_wave: bool
var _last_kill_dropped: bool


func _ready() -> void:
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.wave_cleared.connect(_on_wave_cleared)


func _on_enemy_killed(_enemy_data: EnemyData, world_position: Vector2) -> void:
	_last_kill_position = world_position
	_has_kill_this_wave = true
	_last_kill_dropped = randf() < DROP_CHANCE
	if _last_kill_dropped:
		_spawn_pickup.call_deferred(world_position)


func _on_wave_cleared(_wave_number: int) -> void:
	if _has_kill_this_wave and not _last_kill_dropped:
		_spawn_pickup.call_deferred(_last_kill_position)
	_has_kill_this_wave = false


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
