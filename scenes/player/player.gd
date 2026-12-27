extends Area2D

const BulletPool = preload("res://scenes/projectiles/bullet_pool.gd")
const WeaponResource = preload("res://resources/weapon_data.gd")
const WEAPON_UPGRADES: Array[WeaponData] = [
	preload("res://resources/weapons/twin_blaster.tres"),
	preload("res://resources/weapons/spread_blaster.tres"),
]
const RAIL_X: float = 140.0
const SCREEN_PADDING: float = 48.0
const MOVE_SPEED: float = 520.0
const INVULNERABILITY_SECONDS: float = 1.0
const BLINK_INTERVAL: float = 0.10
const BLINK_ALPHA: float = 0.25
const PARALLEL_SPACING: float = 12.0
const MAX_TIER_COIN_BONUS: int = 10
const SLOW_WORLD_SCALE: float = 0.35

@export var weapon: WeaponResource
@export var bullet_pool: BulletPool
@export var max_hp: int = 5

var current_hp: int
var _starting_weapon: WeaponData
var _weapon_tier: int = 1
var _has_shield: bool = false
var _double_attack_left: float = 0.0
var _damage_mult: float
var _fire_rate_mult: float
var _powerup_duration_mult: float
var _seconds_until_shot: float = 0.0
var _invulnerability_left: float = 0.0

@onready var _muzzle: Marker2D = $Muzzle
@onready var _magnet: Area2D = $PickupMagnet
@onready var _magnet_shape: CollisionShape2D = $PickupMagnet/CollisionShape2D


func _ready() -> void:
	_starting_weapon = weapon
	max_hp += GameState.get_max_hp_bonus()
	current_hp = max_hp
	_damage_mult = GameState.get_damage_mult()
	_fire_rate_mult = GameState.get_fire_rate_mult()
	_powerup_duration_mult = GameState.get_powerup_duration_mult()
	var magnet_circle: CircleShape2D = _magnet_shape.shape
	magnet_circle.radius += GameState.get_coin_magnet_bonus()
	area_entered.connect(_on_area_entered)
	_magnet.area_entered.connect(_on_magnet_entered)
	_move_to_y(get_viewport_rect().size.y * 0.5)
	EventBus.player_health_changed.emit(current_hp, max_hp)
	EventBus.weapon_tier_changed.emit(_weapon_tier)
	EventBus.shield_changed.emit(_has_shield)


func _unhandled_input(event: InputEvent) -> void:
	var drag: InputEventScreenDrag = event as InputEventScreenDrag
	if drag != null:
		_move_to_y(position.y + drag.relative.y)


func _physics_process(delta: float) -> void:
	_double_attack_left = maxf(_double_attack_left - delta, 0.0)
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
		var fire_rate: float = weapon.fire_rate * _fire_rate_mult
		if _double_attack_left > 0.0:
			fire_rate *= 2.0
		_seconds_until_shot = maxf(_seconds_until_shot + 1.0 / fire_rate, 0.0)


func _move_to_y(target_y: float) -> void:
	var bottom: float = get_viewport_rect().size.y - SCREEN_PADDING
	position = Vector2(RAIL_X, clampf(target_y, SCREEN_PADDING, bottom))


func _fire() -> void:
	var count: int = weapon.projectile_count
	var spread: float = deg_to_rad(weapon.spread_angle)
	for index: int in range(count):
		var origin: Vector2 = _muzzle.global_position
		var angle: float = 0.0
		if count > 1:
			if is_zero_approx(spread):
				origin.y += (float(index) - float(count - 1) * 0.5) * PARALLEL_SPACING
			else:
				angle = lerpf(-spread * 0.5, spread * 0.5, float(index) / float(count - 1))
		var velocity: Vector2 = Vector2.RIGHT.rotated(angle) * weapon.projectile_speed
		bullet_pool.spawn_bullet(origin, velocity, weapon.damage * _damage_mult)


func _check_enemy_contact() -> void:
	for area: Area2D in get_overlapping_areas():
		var damage: int = 0
		if area is BaseEnemy:
			var enemy: BaseEnemy = area
			damage = enemy.get_contact_damage()
		elif area is BossBeam:
			var beam: BossBeam = area
			if beam.is_active():
				damage = 1
		if damage > 0:
			_take_damage(damage)
			return


func _take_damage(damage: int) -> void:
	if current_hp <= 0 or _invulnerability_left > 0.0:
		return
	_invulnerability_left = INVULNERABILITY_SECONDS
	modulate.a = BLINK_ALPHA
	if _has_shield:
		_has_shield = false
		EventBus.shield_changed.emit(false)
		return
	current_hp = maxi(current_hp - damage, 0)
	EventBus.player_hit.emit(float(damage))
	EventBus.player_health_changed.emit(current_hp, max_hp)
	if current_hp == 0:
		weapon = _starting_weapon
		_weapon_tier = 1
		EventBus.weapon_tier_changed.emit(_weapon_tier)
		EventBus.player_died.emit()


func _on_area_entered(area: Area2D) -> void:
	if area is EnemyBullet:
		var bullet: EnemyBullet = area
		if bullet.deactivate():
			_take_damage(1)
	elif current_hp == 0:
		return
	elif area is Coin:
		var coin: Coin = area
		coin.collect()
	elif area is PowerupPickup:
		var pickup: PowerupPickup = area
		var data: PickupData = pickup.collect()
		if data != null:
			_apply_powerup(data)


func _on_magnet_entered(area: Area2D) -> void:
	if area is Coin:
		var coin: Coin = area
		coin.start_magnet(self)
	elif area is PowerupPickup:
		var pickup: PowerupPickup = area
		pickup.start_magnet(self)


func _apply_powerup(data: PickupData) -> void:
	match data.pickup_type:
		PickupData.PickupType.HP_RESTORE:
			if current_hp < max_hp:
				current_hp += 1
				EventBus.player_health_changed.emit(current_hp, max_hp)
			else:
				_has_shield = true
				EventBus.shield_changed.emit(true)
		PickupData.PickupType.WEAPON_UPGRADE:
			if _weapon_tier <= WEAPON_UPGRADES.size():
				weapon = WEAPON_UPGRADES[_weapon_tier - 1]
				_weapon_tier += 1
				EventBus.weapon_tier_changed.emit(_weapon_tier)
			else:
				GameState.add_coins(MAX_TIER_COIN_BONUS)
		PickupData.PickupType.DOUBLE_ATTACK:
			_double_attack_left = data.duration * _powerup_duration_mult
			EventBus.powerup_activated.emit(&"double_attack", _double_attack_left)
		PickupData.PickupType.TIME_SLOW:
			TimeManager.trigger_time_slow(SLOW_WORLD_SCALE, data.duration * _powerup_duration_mult)
