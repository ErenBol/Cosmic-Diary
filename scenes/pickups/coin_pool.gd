class_name CoinPool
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
	EventBus.coin_drop_requested.connect(_on_coin_drop_requested)
	EventBus.boss_defeated.connect(_on_boss_defeated)


func _on_coin_drop_requested(world_position: Vector2, value: int) -> void:
	if _available.size() <= BOSS_COIN_COUNT or value <= 0:
		return
	_spawn_coin(world_position, _get_effective_coin_value(value))


func vacuum_active_coins(target: Node2D, speed_multiplier: float) -> void:
	for node: Node in get_children():
		if node is Coin:
			var coin: Coin = node as Coin
			if coin.is_active():
				coin.start_magnet(target, speed_multiplier)


func has_active_coins() -> bool:
	for node: Node in get_children():
		if node is Coin:
			var coin: Coin = node as Coin
			if coin.is_active():
				return true
	return false


func reset_all() -> void:
	for child: Node in get_children():
		if child is Coin:
			var coin: Coin = child as Coin
			if coin.is_active():
				coin.call("_recycle")


func _on_boss_defeated(world_position: Vector2) -> void:
	for index: int in range(BOSS_COIN_COUNT):
		var angle: float = TAU * float(index) / float(BOSS_COIN_COUNT)
		var offset: Vector2 = Vector2.from_angle(angle) * BOSS_BURST_RADIUS
		_spawn_coin(world_position + offset, _get_effective_coin_value(1))


func _get_effective_coin_value(value: int) -> int:
	if not GameState.is_hard_mode():
		return value
	var effective_value: int = floori(float(value) * 1.5)
	if value % 2 == 1 and randf() < 0.5:
		effective_value += 1
	return effective_value


func _spawn_coin(world_position: Vector2, value: int) -> void:
	var coin: Coin = _available.pop_back()
	coin.activate(world_position, value)


func _on_coin_recycled(coin: Coin) -> void:
	_available.append(coin)
