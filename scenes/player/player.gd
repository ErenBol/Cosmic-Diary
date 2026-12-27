extends Area2D

const BulletPool = preload("res://scenes/projectiles/bullet_pool.gd")
const WeaponResource = preload("res://resources/weapon_data.gd")
const RAIL_X: float = 140.0
const SCREEN_PADDING: float = 48.0
const MOVE_SPEED: float = 520.0
const INVULNERABILITY_SECONDS: float = 1.0
const BLINK_INTERVAL: float = 0.10
const BLINK_ALPHA: float = 0.25

@export var weapon: WeaponResource
@export var bullet_pool: BulletPool
@export var max_hp: int = 5

var current_hp: int
var _seconds_until_shot: float = 0.0
var _invulnerability_left: float = 0.0

@onready var _muzzle: Marker2D = $Muzzle
@onready var _magnet: Area2D = $PickupMagnet


func _ready() -> void:
	current_hp = max_hp
	area_entered.connect(_on_area_entered)
	_magnet.area_entered.connect(_on_magnet_entered)
	_move_to_y(get_viewport_rect().size.y * 0.5)
	EventBus.player_health_changed.emit(current_hp, max_hp)


func _unhandled_input(event: InputEvent) -> void:
	var drag: InputEventScreenDrag = event as InputEventScreenDrag
	if drag != null:
		_move_to_y(position.y + drag.relative.y)


func _physics_process(delta: float) -> void:
	if _invulnerability_left > 0.0:
		_invulnerability_left = maxf(_invulnerability_left - delta, 0.0)
		var blink_step: int = floori(_invulnerability_left / BLINK_INTERVAL)
		modulate.a = BLINK_ALPHA if blink_step % 2 == 1 else 1.0
	if _invulnerability_left == 0.0:
		_check_enemy_contact()
	if current_hp == 0:
		return

	var direction: float = Input.get_axis(&"move_up", &"move_down")
	_move_to_y(position.y + direction * MOVE_SPEED * delta)

	if weapon == null or bullet_pool == null or weapon.fire_rate <= 0.0:
		return

	_seconds_until_shot -= delta
	if _seconds_until_shot <= 0.0:
		_fire()
		_seconds_until_shot = maxf(_seconds_until_shot + 1.0 / weapon.fire_rate, 0.0)


func _move_to_y(target_y: float) -> void:
	var bottom: float = get_viewport_rect().size.y - SCREEN_PADDING
	position = Vector2(RAIL_X, clampf(target_y, SCREEN_PADDING, bottom))


func _fire() -> void:
	var count: int = weapon.projectile_count
	var spread: float = deg_to_rad(weapon.spread_angle)
	for index: int in range(count):
		var angle: float = 0.0
		if count > 1:
			angle = lerpf(-spread * 0.5, spread * 0.5, float(index) / float(count - 1))
		var velocity: Vector2 = Vector2.RIGHT.rotated(angle) * weapon.projectile_speed
		bullet_pool.spawn_bullet(_muzzle.global_position, velocity, weapon.damage)


func _check_enemy_contact() -> void:
	for area: Area2D in get_overlapping_areas():
		if area is BaseEnemy:
			var enemy: BaseEnemy = area
			var damage: int = enemy.get_contact_damage()
			if damage > 0:
				_take_damage(damage)
				return


func _take_damage(damage: int) -> void:
	if current_hp <= 0 or _invulnerability_left > 0.0:
		return
	current_hp = maxi(current_hp - damage, 0)
	_invulnerability_left = INVULNERABILITY_SECONDS
	modulate.a = BLINK_ALPHA
	EventBus.player_hit.emit(float(damage))
	EventBus.player_health_changed.emit(current_hp, max_hp)
	if current_hp == 0:
		EventBus.player_died.emit()


func _on_area_entered(area: Area2D) -> void:
	if area is Coin:
		var coin: Coin = area
		coin.collect()
	elif area is EnemyBullet:
		var bullet: EnemyBullet = area
		if bullet.deactivate():
			_take_damage(1)


func _on_magnet_entered(area: Area2D) -> void:
	if area is Coin:
		var coin: Coin = area
		coin.start_magnet(self)
