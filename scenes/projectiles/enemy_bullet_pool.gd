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
	EventBus.boss_defeated.connect(_on_boss_defeated)


func spawn_bullet(world_position: Vector2, velocity: Vector2, custom_texture: Texture2D = null) -> void:
	if _available.is_empty():
		return
	var bullet: EnemyBullet = _available.pop_back()
	bullet.activate(world_position, velocity, custom_texture)


func _on_bullet_deactivated(bullet: EnemyBullet) -> void:
	_available.append(bullet)


func _on_boss_defeated(_world_position: Vector2) -> void:
	reset_all()


func reset_all() -> void:
	for child: Node in get_children():
		if child is EnemyBullet:
			var bullet: EnemyBullet = child as EnemyBullet
			bullet.deactivate()


func erase_bullets_in_radius(center: Vector2, radius: float) -> void:
	var radius_squared: float = radius * radius
	for child: Node in get_children():
		if child is EnemyBullet:
			var bullet: EnemyBullet = child as EnemyBullet
			if bullet.is_physics_processing() and bullet.global_position.distance_squared_to(center) <= radius_squared:
				bullet.deactivate()
