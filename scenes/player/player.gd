class_name Player
extends Area2D

const BulletPool = preload("res://scenes/projectiles/bullet_pool.gd")
const BASIC_BLASTER: WeaponData = preload("res://resources/weapons/basic_blaster.tres")
const RAIL_X: float = 140.0
const SCREEN_PADDING: float = 48.0
const MOVE_SPEED: float = 520.0
const HIT_FLASH_SECONDS: float = 0.15
const BLINK_ALPHA: float = 0.25
const REPEAT_CRATE_COIN_BONUS: int = 5
const FULL_SPELL_COIN_BONUS: int = 10
const SLOW_WORLD_SCALE: float = 0.35
const MAX_TILT_DEGREES: float = 10.0
const TILT_RESPONSE: float = 80.0
const RECOIL_DISTANCE: float = 3.0
const RECOIL_RECOVERY_SECONDS: float = 0.08

@export var bullet_pool: BulletPool
@export var max_hp: int = 5

var current_hp: int
var weapon: WeaponData = BASIC_BLASTER
var _weapon_remaining: float = 0.0
var _has_shield: bool = false
var _double_attack_left: float = 0.0
var _damage_mult: float
var _fire_rate_mult: float
var _powerup_duration_mult: float
var _seconds_until_shot: float = 0.0
var _hit_flash_left: float = 0.0
var _recoil_tween: Tween
var _level_clear_active: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _muzzle: Marker2D = $Muzzle
@onready var _magnet: Area2D = $PickupMagnet
@onready var _magnet_shape: CollisionShape2D = $PickupMagnet/CollisionShape2D


func _ready() -> void:
	add_to_group(&"player")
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
	_publish_weapon()
	EventBus.shield_changed.emit(_has_shield)


func _unhandled_input(event: InputEvent) -> void:
	if _level_clear_active:
		return
	var drag: InputEventScreenDrag = event as InputEventScreenDrag
	if drag != null:
		_move_to_y(position.y + drag.relative.y)


func _physics_process(delta: float) -> void:
	_double_attack_left = maxf(_double_attack_left - delta, 0.0)
	if _weapon_remaining > 0.0:
		_weapon_remaining = maxf(_weapon_remaining - delta, 0.0)
		if _weapon_remaining == 0.0:
			_equip_weapon(BASIC_BLASTER, 0.0)
	if _hit_flash_left > 0.0:
		_hit_flash_left = maxf(_hit_flash_left - delta, 0.0)
		if _hit_flash_left == 0.0:
			modulate.a = 1.0
	if current_hp == 0 or _level_clear_active:
		return

	var direction: float = Input.get_axis(&"move_up", &"move_down")
	var previous_y: float = position.y
	_move_to_y(position.y + direction * MOVE_SPEED * delta)
	var vertical_velocity: float = (position.y - previous_y) / delta if delta > 0.0 else 0.0
	var target_tilt: float = clampf(vertical_velocity / MOVE_SPEED * MAX_TILT_DEGREES, -MAX_TILT_DEGREES, MAX_TILT_DEGREES)
	_sprite.rotation_degrees = move_toward(_sprite.rotation_degrees, target_tilt, TILT_RESPONSE * delta)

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


func get_muzzle_global_position() -> Vector2:
	return _muzzle.global_position


func fly_out_for_level_clear(duration: float) -> void:
	_level_clear_active = true
	var destination: Vector2 = Vector2(get_viewport_rect().end.x + 120.0, position.y)
	var flyout: Tween = create_tween()
	flyout.tween_property(self, "position", destination, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await flyout.finished


func _fire() -> void:
	AudioManager.play_sfx("shoot", 0.08, -10.0)
	if _recoil_tween != null:
		_recoil_tween.kill()
	_sprite.position = Vector2(-RECOIL_DISTANCE, 0.0)
	_recoil_tween = create_tween()
	_recoil_tween.tween_property(_sprite, "position", Vector2.ZERO, RECOIL_RECOVERY_SECONDS)
	var count: int = weapon.projectile_count
	var spread: float = deg_to_rad(weapon.spread_angle)
	for index: int in range(count):
		var origin: Vector2 = _muzzle.global_position
		var angle: float = 0.0
		if count > 1:
			var fraction: float = float(index) / float(count - 1)
			origin.y += lerpf(-weapon.muzzle_vertical_offset, weapon.muzzle_vertical_offset, fraction)
			angle = lerpf(-spread * 0.5, spread * 0.5, fraction)
		var velocity: Vector2 = Vector2.RIGHT.rotated(angle) * weapon.projectile_speed
		bullet_pool.spawn_bullet(origin, velocity, weapon.damage * _damage_mult, weapon)


func _take_damage(damage: int) -> void:
	if current_hp <= 0 or damage <= 0 or _level_clear_active:
		return
	_hit_flash_left = HIT_FLASH_SECONDS
	modulate.a = BLINK_ALPHA
	if _has_shield:
		_has_shield = false
		EventBus.shield_changed.emit(false)
		return
	current_hp = maxi(current_hp - damage, 0)
	EventBus.player_hit.emit(float(damage))
	EventBus.player_health_changed.emit(current_hp, max_hp)
	if current_hp == 0:
		_equip_weapon(BASIC_BLASTER, 0.0)
		EventBus.player_died.emit()


func _on_area_entered(area: Area2D) -> void:
	if area is EnemyBullet:
		var bullet: EnemyBullet = area
		if bullet.deactivate():
			_take_damage(1)
	elif current_hp == 0:
		return
	elif area is BaseEnemy:
		var enemy: BaseEnemy = area
		_take_damage(enemy.get_contact_damage())
	elif area is BossBeam:
		var beam: BossBeam = area
		if beam.is_active():
			_take_damage(1)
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
		PickupData.PickupType.WEAPON_CRATE:
			if _weapon_remaining > 0.0 and weapon.id == data.weapon_data.id:
				GameState.add_coins(REPEAT_CRATE_COIN_BONUS)
			_equip_weapon(data.weapon_data, data.duration * _powerup_duration_mult)
		PickupData.PickupType.DOUBLE_ATTACK:
			_double_attack_left = data.duration * _powerup_duration_mult
			EventBus.powerup_activated.emit(&"double_attack", _double_attack_left)
		PickupData.PickupType.TIME_SLOW:
			TimeManager.trigger_time_slow(SLOW_WORLD_SCALE, data.duration * _powerup_duration_mult)
		PickupData.PickupType.SPELL_CHARGE:
			if GameState.add_spell_charge(data.spell_id, 1):
				AudioManager.play_sfx("powerup")
			else:
				GameState.add_coins(FULL_SPELL_COIN_BONUS)


func _equip_weapon(next_weapon: WeaponData, duration: float) -> void:
	if weapon != next_weapon:
		_seconds_until_shot = 0.0
	weapon = next_weapon
	_weapon_remaining = duration
	_publish_weapon()


func _publish_weapon() -> void:
	EventBus.weapon_changed.emit(weapon.display_name, weapon.accent_color, _weapon_remaining)
