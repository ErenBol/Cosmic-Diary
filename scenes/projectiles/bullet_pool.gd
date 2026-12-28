extends Node2D

const PlayerBullet = preload("res://scenes/projectiles/player_bullet.gd")
const BULLET_SCENE: PackedScene = preload("res://scenes/projectiles/player_bullet.tscn")
const CAPACITY: int = 192

var _available: Array[PlayerBullet] = []


func _ready() -> void:
	for _index: int in range(CAPACITY):
		var bullet: PlayerBullet = BULLET_SCENE.instantiate() as PlayerBullet
		bullet.deactivated.connect(_on_bullet_deactivated.bind(bullet))
		add_child(bullet)
		_available.append(bullet)


func spawn_bullet(pos: Vector2, velocity: Vector2, damage: float, weapon: WeaponData = null) -> void:
	if _available.is_empty():
		return

	var bullet: PlayerBullet = _available.pop_back() as PlayerBullet
	bullet.activate(pos, velocity, damage, weapon)


func _on_bullet_deactivated(bullet: PlayerBullet) -> void:
	_available.append(bullet)
