extends Node2D

const COIN_SCENE: PackedScene = preload("res://scenes/pickups/coin.tscn")
const CAPACITY: int = 40

var _available: Array[Coin] = []


func _ready() -> void:
	for _index: int in range(CAPACITY):
		var coin: Coin = COIN_SCENE.instantiate()
		coin.recycled.connect(_on_coin_recycled)
		add_child(coin)
		_available.append(coin)
	EventBus.enemy_killed.connect(_on_enemy_killed)


func _on_enemy_killed(enemy_data: EnemyData, world_position: Vector2) -> void:
	if _available.is_empty() or enemy_data.coin_value <= 0:
		return
	var coin: Coin = _available.pop_back()
	coin.activate(world_position, enemy_data.coin_value)


func _on_coin_recycled(coin: Coin) -> void:
	_available.append(coin)
