class_name Player
extends Area2D

const BulletPool = preload("res://scenes/projectiles/bullet_pool.gd")
const BASIC_BLASTER: WeaponData = preload("res://resources/weapons/basic_blaster.tres")
const RAIL_X: float = 140.0
const TOP_SCREEN_PADDING: float = 68.0
const BOTTOM_SCREEN_PADDING: float = 48.0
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
const METEOR_INVULN_SECONDS: float = 0.65
const TARGET_SHIP_WIDTH: float = 88.0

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
var _active_touch_index: int = -1
var _last_physics_y: float = 0.0
var _meteor_invuln_left: float = 0.0
var _drag_agility_mult: float = 1.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _muzzle: Marker2D = $Muzzle
@onready var _magnet: Area2D = $PickupMagnet
@onready var _magnet_shape: CollisionShape2D = $PickupMagnet/CollisionShape2D


func _ready() -> void:
	add_to_group(&"player")
	var ship: ShipData = GameState.get_equipped_ship()
	if ship != null:
		_sprite.texture = ship.sprite_texture
		if _sprite.texture != null:
			_sprite.scale = Vector2.ONE * (TARGET_SHIP_WIDTH / _sprite.texture.get_size().x)
	max_hp = maxi(max_hp + GameState.get_max_hp_bonus() + (ship.max_hp_mod if ship != null else 0), 2)
	_damage_mult = GameState.get_damage_mult() * (ship.damage_mult if ship != null else 1.0)
	_fire_rate_mult = GameState.get_fire_rate_mult() * (ship.fire_rate_mult if ship != null else 1.0)
	_drag_agility_mult = ship.drag_agility_mult if ship != null else 1.0
	var magnet_circle: CircleShape2D = _magnet_shape.shape
	magnet_circle.radius += GameState.get_coin_magnet_bonus() + (ship.magnet_bonus if ship != null else 0.0)
	if ship != null:
		_has_shield = ship.starts_with_shield
		if not ship.starting_free_spell_id.is_empty():
			GameState.add_spell_charge(ship.starting_free_spell_id, 1)
	current_hp = max_hp
	_powerup_duration_mult = GameState.get_powerup_duration_mult()
	area_entered.connect(_on_area_entered)
	_magnet.area_entered.connect(_on_magnet_entered)
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	var safe: Vector4 = UISafeArea.get_margins(get_viewport())
	var viewport_size: Vector2 = get_viewport_rect().size
	_move_to(Vector2(maxf(RAIL_X, safe.x + 100.0), viewport_size.y * 0.5))
	_last_physics_y = position.y
	EventBus.player_health_changed.emit(current_hp, max_hp)
	_publish_weapon()
	EventBus.shield_changed.emit(_has_shield)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_active_touch_index = -1


func _unhandled_input(event: InputEvent) -> void:
	if _level_clear_active or current_hp == 0:
		return
	var touch: InputEventScreenTouch = event as InputEventScreenTouch
	if touch != null:
		if touch.pressed:
			if _active_touch_index == -1:
				_active_touch_index = touch.index
		elif touch.index == _active_touch_index:
			_active_touch_index = -1
		return
	var drag: InputEventScreenDrag = event as InputEventScreenDrag
	if drag != null and drag.index == _active_touch_index:
		_move_to(position + drag.relative * GameState.get_drag_sensitivity() * _drag_agility_mult)


func _physics_process(delta: float) -> void:
	_meteor_invuln_left = maxf(_meteor_invuln_left - delta, 0.0)
	if _meteor_invuln_left > 0.0:
		modulate.a = 0.55 if int(_meteor_invuln_left * 12.0) % 2 == 0 else 1.0
	elif _hit_flash_left <= 0.0:
		modulate.a = 1.0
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

	var move_input: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if move_input != Vector2.ZERO:
		_move_to(position + move_input * MOVE_SPEED * _drag_agility_mult * delta)
	var vertical_velocity: float = (position.y - _last_physics_y) / delta if delta > 0.0 else 0.0
	_last_physics_y = position.y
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


func _move_to(target_pos: Vector2) -> void:
	var safe: Vector4 = UISafeArea.get_margins(get_viewport())
	var viewport_size: Vector2 = get_viewport_rect().size
	var min_x: float = safe.x + 40.0
	var max_x: float = maxf(min_x, minf(viewport_size.x - safe.z - 90.0, viewport_size.x * 0.78))
	var min_y: float = safe.y + TOP_SCREEN_PADDING
	var max_y: float = maxf(min_y, viewport_size.y - safe.w - BOTTOM_SCREEN_PADDING)
	position = Vector2(clampf(target_pos.x, min_x, max_x), clampf(target_pos.y, min_y, max_y))


func _on_viewport_size_changed() -> void:
	_move_to(position)


func get_muzzle_global_position() -> Vector2:
	return _muzzle.global_position


func fly_out_for_level_clear(duration: float) -> void:
	_level_clear_active = true
	_active_touch_index = -1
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
		_active_touch_index = -1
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
	elif area is Meteor:
		var meteor: Meteor = area as Meteor
		if _meteor_invuln_left <= 0.0 and not _level_clear_active and current_hp > 0:
			_meteor_invuln_left = METEOR_INVULN_SECONDS
			_take_damage(1)
			meteor.shatter_on_player_contact()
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
				EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "+1 HP", Color("#4ADE80"))
			else:
				_has_shield = true
				EventBus.shield_changed.emit(true)
				EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "SHIELD!", Color("#4ADE80"))
		PickupData.PickupType.WEAPON_CRATE:
			if _weapon_remaining > 0.0 and weapon.id == data.weapon_data.id:
				GameState.add_coins(REPEAT_CRATE_COIN_BONUS)
				EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "+5 COINS", Color("#FFD166"))
			_equip_weapon(data.weapon_data, data.duration * _powerup_duration_mult)
		PickupData.PickupType.DOUBLE_ATTACK:
			_double_attack_left = data.duration * _powerup_duration_mult
			EventBus.powerup_activated.emit(&"double_attack", _double_attack_left)
		PickupData.PickupType.TIME_SLOW:
			TimeManager.trigger_time_slow(SLOW_WORLD_SCALE, data.duration * _powerup_duration_mult)
		PickupData.PickupType.SPELL_CHARGE:
			if GameState.add_spell_charge(data.spell_id, 1):
				AudioManager.play_sfx("powerup")
				var spell_label: String = "NOVA +1"
				match data.spell_id:
					"emp_zap":
						spell_label = "EMP +1"
					"orbital_wingman":
						spell_label = "WINGMAN +1"
				var spell_data: SpellData = GameState.get_spell_data(data.spell_id)
				var callout_color: Color = spell_data.accent_color if spell_data != null else data.color
				EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), spell_label, callout_color)
			else:
				GameState.add_coins(FULL_SPELL_COIN_BONUS)
				EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "+10 COINS", Color("#FFD166"))


func _equip_weapon(next_weapon: WeaponData, duration: float) -> void:
	if weapon != next_weapon:
		_seconds_until_shot = 0.0
	weapon = next_weapon
	_weapon_remaining = duration
	_publish_weapon()


func _publish_weapon() -> void:
	EventBus.weapon_changed.emit(weapon.display_name, weapon.accent_color, _weapon_remaining)
