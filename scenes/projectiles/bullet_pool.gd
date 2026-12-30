extends Node2D

const PlayerBullet = preload("res://scenes/projectiles/player_bullet.gd")
const BULLET_SCENE: PackedScene = preload("res://scenes/projectiles/player_bullet.tscn")
const CAPACITY: int = 192

var _available: Array[PlayerBullet] = []


func _ready() -> void:
	add_to_group(&"bullet_pool")
	for _index: int in range(CAPACITY):
		var bullet: PlayerBullet = BULLET_SCENE.instantiate() as PlayerBullet
		bullet.deactivated.connect(_on_bullet_deactivated.bind(bullet))
		add_child(bullet)
		_available.append(bullet)


func spawn_bullet(
	pos: Vector2,
	velocity: Vector2,
	damage: float,
	weapon: WeaponData = null,
	bounces: int = 0,
	extra_pierce: int = 0,
	tint_override: Color = Color.WHITE,
) -> void:
	if _available.is_empty():
		return

	var bullet: PlayerBullet = _available.pop_back() as PlayerBullet
	bullet.activate(pos, velocity, damage, weapon, bounces, extra_pierce, tint_override)


func reset_all() -> void:
	for child: Node in get_children():
		if child is PlayerBullet:
			var bullet: PlayerBullet = child as PlayerBullet
			bullet.deactivate()


func _on_bullet_deactivated(bullet: PlayerBullet) -> void:
	_available.append(bullet)
