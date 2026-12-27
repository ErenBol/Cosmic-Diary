extends Node2D

const COIN_SCENE: PackedScene = preload("res://scenes/pickups/coin.tscn")
const BOSS_COIN_COUNT: int = 12
const BOSS_BURST_RADIUS: float = 50.0
const CAPACITY: int = 40 + BOSS_COIN_COUNT

var _available: Array[Coin] = []


func _ready() -> void:
	for _index: int in range(CAPACITY):
		var coin: Coin = COIN_SCENE.instantiate()
		coin.recycled.connect(_on_coin_recycled)
		add_child(coin)
		_available.append(coin)
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.boss_defeated.connect(_on_boss_defeated)


func _on_enemy_killed(enemy_data: EnemyData, world_position: Vector2) -> void:
	if _available.size() <= BOSS_COIN_COUNT or enemy_data.coin_value <= 0:
		return
	_spawn_coin(world_position, enemy_data.coin_value)


func _on_boss_defeated(world_position: Vector2) -> void:
	for index: int in range(BOSS_COIN_COUNT):
		var angle: float = TAU * float(index) / float(BOSS_COIN_COUNT)
		var offset: Vector2 = Vector2.from_angle(angle) * BOSS_BURST_RADIUS
		_spawn_coin(world_position + offset, 1)


func _spawn_coin(world_position: Vector2, value: int) -> void:
	var coin: Coin = _available.pop_back()
	coin.activate(world_position, value)


func _on_coin_recycled(coin: Coin) -> void:
	_available.append(coin)
