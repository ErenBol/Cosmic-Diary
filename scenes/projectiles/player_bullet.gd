extends Area2D

signal deactivated()

const BASIC_WEAPON: WeaponData = preload("res://resources/weapons/basic_blaster.tres")
const HOMING_LIFETIME: float = 3.0

var damage: float = 0.0
var _velocity: Vector2 = Vector2.ZERO
var _exit_margin: float
var _pierces_left: int
var _bounces_left: int = 0
var _hit_enemies: Dictionary[int, bool] = {}
var _homing_turn_rate: float
var _homing_time_left: float

@onready var _collision_shape: CollisionShape2D = $CollisionShape2D
@onready var _rectangle: RectangleShape2D = _collision_shape.shape
@onready var _screen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D
@onready var _visual: Sprite2D = $Sprite2D


func _ready() -> void:
	set_physics_process(false)
	_screen_notifier.screen_exited.connect(_recycle_if_offscreen)
	area_entered.connect(_on_area_entered)


func activate(
	pos: Vector2,
	velocity: Vector2,
	bullet_damage: float,
	weapon: WeaponData = null,
	bounces: int = 0,
	extra_pierce: int = 0,
	tint_override: Color = Color.WHITE,
) -> void:
	global_position = pos
	global_rotation = velocity.angle()
	_velocity = velocity
	damage = bullet_damage
	var profile: WeaponData = weapon if weapon != null else BASIC_WEAPON
	_pierces_left = profile.pierce_count + extra_pierce
	_bounces_left = bounces
	_hit_enemies.clear()
	_homing_turn_rate = profile.homing_turn_rate
	_homing_time_left = HOMING_LIFETIME
	var size: Vector2 = profile.projectile_size
	_visual.texture = profile.projectile_texture
	_exit_margin = size.length() * 0.5
	_visual.self_modulate = tint_override
	var texture_size: Vector2 = _visual.texture.get_size()
	_visual.scale = size / texture_size
	_rectangle.set_deferred("size", size)
	_screen_notifier.rect = Rect2(-size * 0.5, size)
	_collision_shape.set_deferred("disabled", false)
	show()
	set_physics_process(true)


func deactivate() -> void:
	if not is_physics_processing():
		return
	set_physics_process(false)
	_collision_shape.set_deferred("disabled", true)
	hide()
	deactivated.emit()


func _physics_process(delta: float) -> void:
	if _homing_turn_rate > 0.0:
		_homing_time_left -= delta
		if _homing_time_left <= 0.0:
			deactivate()
			return
		_steer_toward_nearest_enemy(delta)
	global_position += _velocity * delta
	_bounce_at_viewport_edges()
	_recycle_if_offscreen()


func _bounce_at_viewport_edges() -> void:
	if _bounces_left <= 0:
		return
	var viewport: Rect2 = get_viewport_rect()
	var top: float = viewport.position.y + 56.0
	var bottom: float = viewport.end.y - 12.0
	if global_position.y <= top and _velocity.y < 0.0:
		global_position.y = top
		_velocity.y = -_velocity.y
	elif global_position.y >= bottom and _velocity.y > 0.0:
		global_position.y = bottom
		_velocity.y = -_velocity.y
	else:
		return
	global_rotation = _velocity.angle()
	_bounces_left -= 1


func _recycle_if_offscreen() -> void:
	if not get_viewport_rect().grow(_exit_margin).has_point(global_position):
		deactivate()


func _steer_toward_nearest_enemy(delta: float) -> void:
	var closest: BaseEnemy
	var closest_distance: float = INF
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		if node is not BaseEnemy or node.is_queued_for_deletion() or not node.is_physics_processing():
			continue
		var enemy: BaseEnemy = node
		var distance: float = global_position.distance_squared_to(enemy.global_position)
		if distance < closest_distance:
			closest = enemy
			closest_distance = distance
	if closest != null:
		var heading: float = global_position.angle_to_point(closest.global_position)
		global_rotation = rotate_toward(global_rotation, heading, _homing_turn_rate * delta)
		_velocity = Vector2.from_angle(global_rotation) * _velocity.length()


func _on_area_entered(area: Area2D) -> void:
	if not is_physics_processing() or area.is_queued_for_deletion():
		return
	var target_id: int = area.get_instance_id()
	if _hit_enemies.has(target_id):
		return
	if area is BaseEnemy:
		var enemy: BaseEnemy = area as BaseEnemy
		_hit_enemies[target_id] = true
		enemy.take_damage(damage)
	elif area is MilkMine:
		var mine: MilkMine = area as MilkMine
		_hit_enemies[target_id] = true
		mine.take_damage(damage)
	elif area is Meteor:
		var meteor: Meteor = area as Meteor
		_hit_enemies[target_id] = true
		meteor.take_damage(damage)
	else:
		return
	if _pierces_left > 0:
		_pierces_left -= 1
	else:
		deactivate()
