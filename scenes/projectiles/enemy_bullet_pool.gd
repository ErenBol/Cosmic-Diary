class_name EnemyBulletPool
extends Node2D

const BULLET_SCENE: PackedScene = preload("res://scenes/projectiles/enemy_bullet.tscn")
const CAPACITY: int = 60

var _available: Array[EnemyBullet] = []


func _ready() -> void:
	for _index: int in range(CAPACITY):
		var bullet: EnemyBullet = BULLET_SCENE.instantiate()
		bullet.deactivated.connect(_on_bullet_deactivated)
		add_child(bullet)
		_available.append(bullet)


func spawn_bullet(world_position: Vector2, velocity: Vector2) -> void:
	if _available.is_empty():
		return
	var bullet: EnemyBullet = _available.pop_back()
	bullet.activate(world_position, velocity)


func _on_bullet_deactivated(bullet: EnemyBullet) -> void:
	_available.append(bullet)
