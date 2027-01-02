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
const SHIELD_DURATION: float = 12.0
const SHIELD_WARNING_SECONDS: float = 2.5
const TARGET_SHIP_WIDTH: float = 116.0
const GRAZE_SHIELD_INTERVAL: int = 6
const VAMPIRE_KILL_INTERVAL: int = 8
const BONUS_COIN_INTERVAL: int = 4
const ENERGY_MAX: float = 100.0
const ENERGY_PER_KILL: float = 6.5
const ENERGY_PER_ELITE: float = 16.0
const ENERGY_PER_GRAZE: float = 4.5
const ENERGY_PER_BOSS_HIT: float = 1.0
const OVERDRIVE_DURATION: float = 6.0
const OVERDRIVE_WARNING_SECONDS: float = 2.0
const REPAIR_BULLET_CLEAR_RADIUS: float = 220.0
const JACKPOT_COIN_BONUS: int = 25

@export var bullet_pool: BulletPool
@export var run_mod_manager: RunModManager
@export var enemy_bullet_pool: EnemyBulletPool
@export var score_tracker: ScoreTracker
@export var max_hp: int = 5

var current_hp: int
var weapon: WeaponData = BASIC_BLASTER
var _weapon_remaining: float = 0.0
var _has_shield: bool = false
var _shield_remaining: float = 0.0
var _double_attack_left: float = 0.0
var _damage_mult: float
var _fire_rate_mult: float
var _powerup_duration_mult: float
var _seconds_until_shot: float = 0.0
var _hit_flash_left: float = 0.0
var _recoil_tween: Tween
var _flyout_tween: Tween
var _level_clear_active: bool = false
var _active_touch_index: int = -1
var _last_physics_y: float = 0.0
var _meteor_invuln_left: float = 0.0
var _drag_agility_mult: float = 1.0
var _base_max_hp: int = 5
var _damage_invuln_left: float = 0.0
var _base_magnet_radius: float = 0.0
var _graze_count: int = 0
var _vampire_kills: int = 0
var _shot_counter: int = 0
var _coin_pickup_count: int = 0
var _last_damage_frame: int = -1
var _active_halo_hazards: Dictionary[String, bool] = {}
var _grazed_keys: Dictionary[String, bool] = {}
var _grazed_key_order: Array[String] = []
var _graze_halo: Area2D
var _energy: float = 0.0
var _overdrive_remaining: float = 0.0
var _last_boss_hp: float = -1.0
var _overdrive_visual_elapsed: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _muzzle: Marker2D = $Muzzle
@onready var _magnet: Area2D = $PickupMagnet
@onready var _magnet_shape: CollisionShape2D = $PickupMagnet/CollisionShape2D
@onready var _shield_bubble: ShieldBubble = get_node_or_null("ShieldBubble") as ShieldBubble


func _ready() -> void:
	_base_max_hp = max_hp
	add_to_group(&"player")
	_graze_halo = get_node_or_null("GrazeHalo") as Area2D
	if _graze_halo != null:
		_graze_halo.area_entered.connect(_on_graze_halo_entered)
		_graze_halo.area_exited.connect(_on_graze_halo_exited)
	if run_mod_manager == null:
		run_mod_manager = get_tree().get_first_node_in_group(&"run_mod_manager") as RunModManager
	if enemy_bullet_pool == null:
		enemy_bullet_pool = get_tree().get_first_node_in_group(&"enemy_bullet_pool") as EnemyBulletPool
	if score_tracker == null:
		score_tracker = get_tree().get_first_node_in_group(&"score_tracker") as ScoreTracker
	var ship: ShipData = GameState.get_equipped_ship()
	if ship != null:
		_sprite.texture = ship.sprite_texture
		if _sprite.texture != null:
			_sprite.scale = Vector2.ONE * (TARGET_SHIP_WIDTH / _sprite.texture.get_size().x)
	var easy_hp_bonus: int = 1 if GameState.is_easy_mode() else 0
	max_hp = maxi(max_hp + GameState.get_max_hp_bonus() + (ship.max_hp_mod if ship != null else 0) + easy_hp_bonus, 2)
	_damage_mult = GameState.get_damage_mult() * (ship.damage_mult if ship != null else 1.0)
	_fire_rate_mult = GameState.get_fire_rate_mult() * (ship.fire_rate_mult if ship != null else 1.0)
	_drag_agility_mult = ship.drag_agility_mult if ship != null else 1.0
	var magnet_circle: CircleShape2D = _magnet_shape.shape
	_base_magnet_radius = magnet_circle.radius
	magnet_circle.radius += GameState.get_coin_magnet_bonus() + (ship.magnet_bonus if ship != null else 0.0)
	current_hp = max_hp
	_powerup_duration_mult = GameState.get_powerup_duration_mult()
	if ship != null:
		if not ship.starting_free_spell_id.is_empty():
			GameState.add_spell_charge(ship.starting_free_spell_id, 1)
	area_entered.connect(_on_area_entered)
	_magnet.area_entered.connect(_on_magnet_entered)
	EventBus.run_mod_selected.connect(_on_run_mod_selected)
	EventBus.run_synergy_unlocked.connect(_on_run_synergy_unlocked)
	EventBus.enemy_killed.connect(_on_enemy_killed_energy_and_vampire)
	EventBus.elite_killed.connect(_on_elite_killed_energy)
	EventBus.boss_hp_changed.connect(_on_boss_hp_changed_energy)
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	var safe: Vector4 = UISafeArea.get_margins(get_viewport())
	var viewport_size: Vector2 = get_viewport_rect().size
	_move_to(Vector2(maxf(RAIL_X, safe.x + 100.0), viewport_size.y * 0.5))
	_last_physics_y = position.y
	EventBus.player_health_changed.emit(current_hp, max_hp)
	EventBus.energy_changed.emit(_energy, ENERGY_MAX)
	_publish_weapon()
	if ship != null and ship.starts_with_shield:
		_grant_shield(true)
	else:
		_clear_shield(true)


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
	_damage_invuln_left = maxf(_damage_invuln_left - delta, 0.0)
	if _meteor_invuln_left > 0.0:
		modulate.a = 0.55 if int(_meteor_invuln_left * 12.0) % 2 == 0 else 1.0
	elif _hit_flash_left <= 0.0:
		modulate.a = 1.0
	_double_attack_left = maxf(_double_attack_left - delta, 0.0)
	if _overdrive_remaining > 0.0 and not _level_clear_active:
		_overdrive_remaining = maxf(_overdrive_remaining - delta, 0.0)
		_overdrive_visual_elapsed += delta
		var warn: bool = _overdrive_remaining <= OVERDRIVE_WARNING_SECONDS
		if warn:
			var flicker: bool = int(_overdrive_visual_elapsed * 14.0) % 2 == 0
			_sprite.self_modulate = Color(1.3, 0.72, 0.68, 1.0) if flicker else Color(1.25, 1.08, 0.58, 1.0)
		else:
			_sprite.self_modulate = Color(1.28, 1.12, 0.62, 1.0)
		queue_redraw()
		if _overdrive_remaining <= 0.0:
			_sprite.self_modulate = Color.WHITE
			queue_redraw()
			EventBus.overdrive_ended.emit()
			EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "SUPER END", Color("#94A3B8"))
	if _has_shield and not _level_clear_active:
		_shield_remaining = maxf(_shield_remaining - delta, 0.0)
		if _shield_bubble != null:
			_shield_bubble.set_warning(_shield_remaining > 0.0 and _shield_remaining <= SHIELD_WARNING_SECONDS)
		if _shield_remaining <= 0.0:
			_clear_shield(false)
			EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "SHIELD FADED", Color("#94A3B8"))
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
		if _has_mod("combo_overclock") and score_tracker != null and score_tracker.get_multiplier() >= 3:
			fire_rate *= 1.28
		if _double_attack_left > 0.0:
			fire_rate *= 2.0
		if _overdrive_remaining > 0.0:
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
	if _flyout_tween != null and _flyout_tween.is_running():
		_flyout_tween.kill()
	var destination: Vector2 = Vector2(get_viewport_rect().end.x + 120.0, position.y)
	_flyout_tween = create_tween()
	_flyout_tween.tween_property(self, "position", destination, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await _flyout_tween.finished


func _fire() -> void:
	AudioManager.play_sfx("shoot", 0.08, -10.0)
	if _recoil_tween != null:
		_recoil_tween.kill()
	_sprite.position = Vector2(-RECOIL_DISTANCE, 0.0)
	_recoil_tween = create_tween()
	_recoil_tween.tween_property(_sprite, "position", Vector2.ZERO, RECOIL_RECOVERY_SECONDS)
	var count: int = weapon.projectile_count
	_shot_counter += 1
	var bounces: int = 1 if _has_mod("ricochet_milk") else 0
	var overclock_active: bool = _has_mod("combo_overclock") and score_tracker != null and score_tracker.get_multiplier() >= 3
	var overdrive_active: bool = _overdrive_remaining > 0.0
	var crit_chance: float = GameState.get_crit_chance()
	var is_crit: bool = crit_chance > 0.0 and randf() < crit_chance
	var damage: float = weapon.damage * _damage_mult * (1.40 if _has_mod("glass_cannon") else 1.0) * (GameState.get_overdrive_damage_mult() if overdrive_active else 1.0) * (2.0 if is_crit else 1.0)
	var spread: float = deg_to_rad(weapon.spread_angle)
	var bullet_tint: Color = Color("#FFD166") if (overdrive_active or is_crit) else (Color("#FFE082") if overclock_active else Color.WHITE)
	for index: int in range(count):
		var origin: Vector2 = _muzzle.global_position
		var angle: float = 0.0
		if count > 1:
			var fraction: float = float(index) / float(count - 1)
			origin.y += lerpf(-weapon.muzzle_vertical_offset, weapon.muzzle_vertical_offset, fraction)
			angle = lerpf(-spread * 0.5, spread * 0.5, fraction)
		var velocity: Vector2 = Vector2.RIGHT.rotated(angle) * weapon.projectile_speed
		bullet_pool.spawn_bullet(origin, velocity, damage, weapon, bounces, 0, bullet_tint)
	if _has_synergy("super_nova_rounds") and _shot_counter % 5 == 0:
		bullet_pool.spawn_bullet(_muzzle.global_position, Vector2.RIGHT * weapon.projectile_speed, damage * 2.2, weapon, bounces, 2, Color("#FFD166"))


func _take_damage(damage: int) -> void:
	if GameState.is_pc_debug_enabled() and GameState.debug_god_mode:
		return
	if current_hp <= 0 or damage <= 0 or _level_clear_active or _damage_invuln_left > 0.0 or _overdrive_remaining > 0.0:
		return
	_last_damage_frame = Engine.get_physics_frames()
	_hit_flash_left = HIT_FLASH_SECONDS
	modulate.a = BLINK_ALPHA
	if _has_shield:
		_has_shield = false
		_shield_remaining = 0.0
		if _shield_bubble != null:
			_shield_bubble.pop_shield()
		EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "SHIELD POP!", Color("#4ADE80"))
		EventBus.shield_changed.emit(false)
		EventBus.powerup_activated.emit(&"shield", 0.0)
		return
	var hull_damage: int = 2 if _has_mod("glass_cannon") else damage
	current_hp = maxi(current_hp - hull_damage, 0)
	EventBus.player_hit.emit(float(hull_damage))
	EventBus.player_health_changed.emit(current_hp, max_hp)
	if current_hp > 0 and _has_mod("second_wind"):
		_erase_enemy_bullets(180.0)
		_damage_invuln_left = 1.2
		EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "BARRIER!", Color("#4ADE80"))
	if current_hp == 0:
		_active_touch_index = -1
		_equip_weapon(BASIC_BLASTER, 0.0)
		EventBus.player_died.emit()


func _on_area_entered(area: Area2D) -> void:
	if area is EnemyBullet:
		_cancel_halo_hazard(area)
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
		_cancel_halo_hazard(area)
		var meteor: Meteor = area as Meteor
		if _meteor_invuln_left <= 0.0 and not _level_clear_active and current_hp > 0:
			_meteor_invuln_left = METEOR_INVULN_SECONDS
			_take_damage(1)
			meteor.shatter_on_player_contact()
	elif area is MilkMine:
		_cancel_halo_hazard(area)
		_take_damage(1)
	elif area is Coin:
		var coin: Coin = area
		coin.collect()
		_coin_pickup_count += 1
		if _has_mod("lucky_magnet") and _coin_pickup_count % BONUS_COIN_INTERVAL == 0:
			GameState.add_coins(1)
			EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "+2", Color("#FFD166"))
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
				_grant_shield(false)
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
					"mirror_aegis":
						spell_label = "AEGIS +1"
					"cream_vortex":
						spell_label = "VORTEX +1"
					"hyper_beam":
						spell_label = "BEAM +1"
				var spell_data: SpellData = GameState.get_spell_data(data.spell_id)
				var callout_color: Color = spell_data.accent_color if spell_data != null else data.color
				EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), spell_label, callout_color)
			else:
				GameState.add_coins(FULL_SPELL_COIN_BONUS)
				EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "+10 COINS", Color("#FFD166"))
		PickupData.PickupType.JACKPOT_CHEST:
			GameState.add_coins(JACKPOT_COIN_BONUS)
			_grant_shield(false)
			var bonus_text: String = _grant_random_jackpot_spell()
			TimeManager.trigger_time_slow(0.55, 0.55)
			AudioManager.play_sfx("powerup", 0.04)
			EventBus.jackpot_collected.emit(global_position, JACKPOT_COIN_BONUS, bonus_text)
			EventBus.callout_requested.emit(global_position + Vector2(0.0, -40.0), "JACKPOT! +%d" % JACKPOT_COIN_BONUS, Color("#FFD166"))
			if not bonus_text.is_empty():
				EventBus.callout_requested.emit(global_position + Vector2(0.0, -64.0), bonus_text, Color("#4ADE80"))


func _equip_weapon(next_weapon: WeaponData, duration: float) -> void:
	if weapon != next_weapon:
		_seconds_until_shot = 0.0
	weapon = next_weapon
	_weapon_remaining = duration
	_publish_weapon()


func _publish_weapon() -> void:
	EventBus.weapon_changed.emit(weapon.display_name, weapon.accent_color, _weapon_remaining)


func reset_for_run(grant_starting_spell: bool = false) -> void:
	var ship: ShipData = GameState.get_equipped_ship()
	_sprite.texture = ship.sprite_texture if ship != null else null
	if _sprite.texture != null:
		_sprite.scale = Vector2.ONE * (TARGET_SHIP_WIDTH / _sprite.texture.get_size().x)
	var easy_hp_bonus: int = 1 if GameState.is_easy_mode() else 0
	max_hp = maxi(_base_max_hp + GameState.get_max_hp_bonus() + (ship.max_hp_mod if ship != null else 0) + easy_hp_bonus, 2)
	_damage_mult = GameState.get_damage_mult() * (ship.damage_mult if ship != null else 1.0)
	_fire_rate_mult = GameState.get_fire_rate_mult() * (ship.fire_rate_mult if ship != null else 1.0)
	_drag_agility_mult = ship.drag_agility_mult if ship != null else 1.0
	_powerup_duration_mult = GameState.get_powerup_duration_mult()
	var magnet_circle: CircleShape2D = _magnet_shape.shape
	magnet_circle.radius = _base_magnet_radius + GameState.get_coin_magnet_bonus() + (ship.magnet_bonus if ship != null else 0.0)
	if grant_starting_spell and ship != null and not ship.starting_free_spell_id.is_empty():
		GameState.add_spell_charge(ship.starting_free_spell_id, 1)
	current_hp = max_hp
	weapon = BASIC_BLASTER
	_weapon_remaining = 0.0
	_double_attack_left = 0.0
	_hit_flash_left = 0.0
	_meteor_invuln_left = 0.0
	_damage_invuln_left = 0.0
	_level_clear_active = false
	_active_touch_index = -1
	_graze_count = 0
	_vampire_kills = 0
	_shot_counter = 0
	_coin_pickup_count = 0
	_last_damage_frame = -1
	_energy = 0.0
	_overdrive_remaining = 0.0
	_last_boss_hp = -1.0
	_overdrive_visual_elapsed = 0.0
	_active_halo_hazards.clear()
	_grazed_keys.clear()
	_grazed_key_order.clear()
	if _recoil_tween != null and _recoil_tween.is_running():
		_recoil_tween.kill()
	if _flyout_tween != null and _flyout_tween.is_running():
		_flyout_tween.kill()
	_sprite.rotation_degrees = 0.0
	_sprite.position = Vector2.ZERO
	_sprite.self_modulate = Color.WHITE
	modulate.a = 1.0
	queue_redraw()
	_seconds_until_shot = 0.0
	_move_to(Vector2(maxf(RAIL_X, UISafeArea.get_margins(get_viewport()).x + 100.0), get_viewport_rect().size.y * 0.5))
	_last_physics_y = position.y
	EventBus.player_health_changed.emit(current_hp, max_hp)
	EventBus.energy_changed.emit(_energy, ENERGY_MAX)
	if ship != null and ship.starts_with_shield:
		_grant_shield(true)
	else:
		_clear_shield(true)
	_publish_weapon()


func _has_mod(mod_id: String) -> bool:
	return run_mod_manager != null and run_mod_manager.has_mod(mod_id)


func _has_synergy(synergy_id: String) -> bool:
	return run_mod_manager != null and run_mod_manager.has_synergy(synergy_id)


func _get_hazard_key(area: Area2D) -> String:
	if area is EnemyBullet:
		var bullet: EnemyBullet = area as EnemyBullet
		return "%d:%d" % [bullet.get_instance_id(), bullet.activation_id]
	if area is Meteor or area is MilkMine:
		return str(area.get_instance_id())
	return ""


func _mark_hazard_resolved(key: String) -> void:
	_active_halo_hazards.erase(key)
	if _grazed_keys.has(key):
		return
	_grazed_keys[key] = true
	_grazed_key_order.append(key)
	while _grazed_key_order.size() > 128:
		var oldest: String = _grazed_key_order.pop_front()
		_grazed_keys.erase(oldest)


func _cancel_halo_hazard(area: Area2D) -> void:
	var key: String = _get_hazard_key(area)
	if not key.is_empty():
		_mark_hazard_resolved(key)


func _on_graze_halo_entered(area: Area2D) -> void:
	if current_hp <= 0 or _level_clear_active:
		return
	var key: String = _get_hazard_key(area)
	if key.is_empty() or _grazed_keys.has(key):
		return
	_active_halo_hazards[key] = true


func _on_graze_halo_exited(area: Area2D) -> void:
	var key: String = _get_hazard_key(area)
	if key.is_empty() or not _active_halo_hazards.has(key):
		return
	_mark_hazard_resolved(key)
	if current_hp <= 0 or _level_clear_active or Engine.get_physics_frames() == _last_damage_frame:
		return
	if not is_instance_valid(area) or area.is_queued_for_deletion() or not area.is_physics_processing():
		return
	_graze_count += 1
	_add_energy(ENERGY_PER_GRAZE)
	EventBus.player_grazed.emit(global_position, _graze_count)
	EventBus.callout_requested.emit(global_position + Vector2(0.0, -30.0), "GRAZE!", Color("#60A5FA"))
	if _has_mod("graze_shield") and _graze_count % GRAZE_SHIELD_INTERVAL == 0:
		_graze_shield_zap()


func _on_enemy_killed_energy_and_vampire(enemy_data: EnemyData, _world_position: Vector2) -> void:
	if enemy_data is BossData:
		_last_boss_hp = -1.0
	else:
		_add_energy(ENERGY_PER_KILL)
	if not _has_mod("vampire_cream"):
		return
	_vampire_kills += 1
	if _vampire_kills % VAMPIRE_KILL_INTERVAL != 0:
		return
	if current_hp < max_hp:
		current_hp += 1
		EventBus.player_health_changed.emit(current_hp, max_hp)
		EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "+1 HP", Color("#4ADE80"))
	else:
		_grant_shield(false)
		EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "SHIELD!", Color("#4ADE80"))
	if _has_synergy("fortress_cream"):
		_apply_fortress_bonus()


func _on_elite_killed_energy(_world_position: Vector2) -> void:
	_add_energy(ENERGY_PER_ELITE)


func _on_boss_hp_changed_energy(current_boss_hp: float, _max_boss_hp: float) -> void:
	if _last_boss_hp > 0.0 and current_boss_hp < _last_boss_hp and current_boss_hp > 0.0:
		_add_energy(ENERGY_PER_BOSS_HIT)
	_last_boss_hp = current_boss_hp


func _add_energy(amount: float) -> void:
	if amount <= 0.0 or _overdrive_remaining > 0.0 or current_hp <= 0 or _level_clear_active:
		return
	var scaled_amount: float = amount * GameState.get_energy_gain_mult()
	var next_energy: float = minf(_energy + scaled_amount, ENERGY_MAX)
	if not is_equal_approx(next_energy, _energy):
		_energy = next_energy
		EventBus.energy_changed.emit(_energy, ENERGY_MAX)


func is_energy_ready() -> bool:
	return _energy >= ENERGY_MAX and _overdrive_remaining <= 0.0 and current_hp > 0 and not _level_clear_active


func trigger_energy_repair() -> bool:
	if not is_energy_ready():
		return false
	_energy = 0.0
	EventBus.energy_changed.emit(_energy, ENERGY_MAX)
	_erase_enemy_bullets(REPAIR_BULLET_CLEAR_RADIUS)
	if current_hp < max_hp:
		current_hp += 1
		EventBus.player_health_changed.emit(current_hp, max_hp)
		EventBus.callout_requested.emit(global_position + Vector2(0.0, -36.0), "REPAIR +1 HP!", Color("#4ADE80"))
	else:
		_grant_shield(false)
		EventBus.callout_requested.emit(global_position + Vector2(0.0, -36.0), "REPAIR SHIELD!", Color("#4ADE80"))
	AudioManager.play_sfx("powerup", 0.05)
	return true


func trigger_energy_overdrive() -> bool:
	if not is_energy_ready():
		return false
	_energy = 0.0
	EventBus.energy_changed.emit(_energy, ENERGY_MAX)
	var overdrive_duration: float = OVERDRIVE_DURATION + GameState.get_overdrive_duration_bonus()
	_overdrive_remaining = overdrive_duration
	_overdrive_visual_elapsed = 0.0
	_erase_enemy_bullets(160.0)
	AudioManager.play_sfx("powerup", 0.06)
	EventBus.overdrive_activated.emit(overdrive_duration)
	EventBus.callout_requested.emit(global_position + Vector2(0.0, -40.0), "SUPER MODE!", Color("#FFD166"))
	queue_redraw()
	return true


func _grant_random_jackpot_spell() -> String:
	var candidates: Array[SpellData] = []
	for spell_data: SpellData in GameState.get_unlocked_spells():
		if GameState.get_spell_charges(spell_data.spell_id) < GameState.get_effective_spell_max_charges(spell_data):
			candidates.append(spell_data)
	if candidates.is_empty():
		GameState.add_coins(FULL_SPELL_COIN_BONUS)
		return "+10 BONUS & SHIELD!"
	candidates.shuffle()
	var chosen: SpellData = candidates[0]
	GameState.add_spell_charge(chosen.spell_id, 1)
	match chosen.spell_id:
		"emp_zap":
			return "EMP +1 & SHIELD!"
		"orbital_wingman":
			return "WINGMAN +1 & SHIELD!"
		"mirror_aegis":
			return "AEGIS +1 & SHIELD!"
		"cream_vortex":
			return "VORTEX +1 & SHIELD!"
		"hyper_beam":
			return "BEAM +1 & SHIELD!"
		_:
			return "NOVA +1 & SHIELD!"


func _draw() -> void:
	if _overdrive_remaining <= 0.0:
		return
	var pulse: float = 0.5 + 0.5 * sin(_overdrive_visual_elapsed * TAU * 4.5)
	var warn: bool = _overdrive_remaining <= OVERDRIVE_WARNING_SECONDS
	var ring_color: Color = Color(1.0, 0.36, 0.46, 0.45 + pulse * 0.35) if warn else Color(1.0, 0.82, 0.42, 0.45 + pulse * 0.35)
	var fill_color: Color = ring_color
	fill_color.a *= 0.22
	draw_circle(Vector2(2.0, 0.0), 60.0 + pulse * 5.0, fill_color)
	draw_arc(Vector2(2.0, 0.0), 60.0 + pulse * 5.0, 0.0, TAU, 32, ring_color, 3.0, true)


func _on_run_mod_selected(mod_data: RunModData) -> void:
	if mod_data == null:
		return
	if mod_data.id == "lucky_magnet":
		(_magnet_shape.shape as CircleShape2D).radius += 70.0
	elif mod_data.id == "spell_recycler" and _total_equipped_spell_charges() == 0:
		var target_spell_id: String = _get_first_equipped_spell_id()
		GameState.add_spell_charge(target_spell_id, 1)
		EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "+1 FREE SPELL", Color("#FFD166"))


func _on_run_synergy_unlocked(synergy_id: String, _title: String, _description: String, _accent_color: Color) -> void:
	if synergy_id == "fortress_cream":
		_grant_shield(false)


func _grant_shield(immediate: bool) -> void:
	_has_shield = true
	_shield_remaining = SHIELD_DURATION * _powerup_duration_mult
	_sync_shield_visual(immediate)
	EventBus.shield_changed.emit(true)
	EventBus.powerup_activated.emit(&"shield", _shield_remaining)


func _clear_shield(immediate: bool) -> void:
	_has_shield = false
	_shield_remaining = 0.0
	_sync_shield_visual(immediate)
	EventBus.shield_changed.emit(false)
	EventBus.powerup_activated.emit(&"shield", 0.0)


func _sync_shield_visual(immediate: bool) -> void:
	if _shield_bubble != null:
		_shield_bubble.set_shield_active(_has_shield, immediate)


func _total_equipped_spell_charges() -> int:
	var total: int = 0
	for spell_id: String in GameState.get_equipped_spells():
		if not spell_id.is_empty():
			total += GameState.get_spell_charges(spell_id)
	return total


func _get_first_equipped_spell_id() -> String:
	for spell_id: String in GameState.get_equipped_spells():
		if not spell_id.is_empty():
			return spell_id
	return "nova_bomb"


func _graze_shield_zap() -> void:
	_erase_enemy_bullets(120.0)
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		if node is BaseEnemy and global_position.distance_to((node as Node2D).global_position) <= 140.0:
			(node as BaseEnemy).take_damage(2.0)
	EventBus.callout_requested.emit(global_position + Vector2(0.0, -54.0), "STATIC ZAP!", Color("#60A5FA"))
	AudioManager.play_sfx("spell_emp", 0.12, -5.0)
	if _has_synergy("fortress_cream"):
		_apply_fortress_bonus()


func _apply_fortress_bonus() -> void:
	if score_tracker != null:
		score_tracker.add_bonus_score(150)
	TimeManager.trigger_time_slow(0.55, 0.6)


func _erase_enemy_bullets(radius: float) -> void:
	if enemy_bullet_pool != null:
		enemy_bullet_pool.erase_bullets_in_radius(global_position, radius)
