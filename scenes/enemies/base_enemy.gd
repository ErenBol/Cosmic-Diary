class_name BaseEnemy
extends Area2D

enum BullState { ENTERING, TELEGRAPH, CHARGING }
enum SniperState { ENTERING, TRACKING, LOCKED, COOLDOWN }
enum PhaserState { ENTERING, IDLE, TELEGRAPH }

const MILK_MINE_SCENE: PackedScene = preload("res://scenes/enemies/milk_mine.tscn")
const CARAMEL_MORTAR_SCENE: PackedScene = preload("res://scenes/enemies/caramel_mortar_bomb.tscn")
const HIT_FLASH_DURATION: float = 0.08
const ENTRY_OFFSET: float = 60.0
const HUD_MARGIN: float = 72.0
const BOTTOM_MARGIN: float = 48.0
const RETURN_Y_SPREAD: float = 72.0
const HOLD_BRAKE_RATE: float = 3.0
const HOLD_MIN_APPROACH_SPEED: float = 12.0
const IDLE_BOB_HEIGHT: float = 2.0
const IDLE_TILT_DEGREES: float = 4.0
const IDLE_BOB_FREQUENCY: float = 0.8
const SEPARATION_RADIUS_MIN: float = 56.0
const SEPARATION_WIDTH_MULTIPLIER: float = 0.8
const SEPARATION_SPEED: float = 48.0
const STUN_TINT: Color = Color("#60A5FA")
const STUN_JITTER_PX: float = 3.0
const BULL_ENTRY_TRACK_SPEED: float = 260.0
const BULL_TELEGRAPH_COLOR: Color = Color("#FF5C77")
const BULL_DASH_LENGTH: float = 22.0
const BULL_DASH_GAP: float = 14.0
const BULL_CHARGE_JITTER_PX: float = 2.0
const SNIPER_LASER_BLUE: Color = Color("#60A5FA")
const SNIPER_LASER_CORAL: Color = Color("#FF5C77")
const SNIPER_CORAL_FLASH_WINDOW: float = 0.20
const STANDARD_SCALE_MULT: float = 1.48
const REFERENCE_WIDTH: float = 1280.0
const ELITE_SCALE_MULT: float = 1.28
const ELITE_HP_MULT: float = 2.6
const ELITE_FIRE_INTERVAL_MULT: float = 0.78
const ELITE_TINT: Color = Color(1.18, 0.96, 0.72, 1.0)
const ELITE_HP_TRACK: Color = Color("#16192C")
const ELITE_HP_FILL_START: Color = Color("#FFD166")
const ELITE_HP_FILL_END: Color = Color("#FF5C77")
const PALADIN_SHIELD_SECONDS: float = 2.4
const PALADIN_VULNERABLE_SECONDS: float = 2.2

@export var enemy_data: EnemyData

var player: Node2D
var enemy_bullet_pool: EnemyBulletPool
var mines_container: Node2D
var formation_hold_x: float = INF
var is_elite: bool = false
var wave_number: int = 1
var hp_scale_override: float = 1.0
var sine_phase_offset: float = 0.0

var _hp: float
var _max_hp: float = 1.0
var _spawn_y: float
var _elapsed: float
var _hit_flash: Tween
var _hold_x: float
var _seconds_until_shot: float
var _visual_elapsed: float
var _stun_remaining: float = 0.0
var _bull_state: BullState = BullState.ENTERING
var _sniper_state: SniperState = SniperState.ENTERING
var _phaser_state: PhaserState = PhaserState.ENTERING
var _phaser_target_y: float = 0.0
var _striker_fired: bool = false
var _behavior_timer: float = 0.0
var _paladin_shield_up: bool = true
var _cryo_direction: float = 1.0
var _new_behavior_stage: int = 0
var _prism_rotation_degrees: float = 0.0

@onready var _visual: Sprite2D = $Sprite2D
@onready var _hit_flash_material: ShaderMaterial = _visual.material as ShaderMaterial
@onready var _hitbox: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_max_hp = maxf(enemy_data.max_hp * (ELITE_HP_MULT if is_elite else 1.0) * GameState.get_enemy_hp_mult() * hp_scale_override, 1.0)
	_hp = _max_hp
	_spawn_y = global_position.y
	add_to_group(&"enemies")
	if _uses_hold_column():
		_pick_hold_x()
	if enemy_data.behavior_type == EnemyData.BehaviorType.MILK_BOMBER:
		_behavior_timer = randf_range(0.75, 1.35)
	elif enemy_data.behavior_type == EnemyData.BehaviorType.SHIELD_PALADIN:
		_behavior_timer = PALADIN_SHIELD_SECONDS
	elif enemy_data.behavior_type == EnemyData.BehaviorType.CARAMEL_MORTAR:
		_seconds_until_shot = randf_range(0.75, 1.25)
	elif enemy_data.behavior_type == EnemyData.BehaviorType.ASTRAL_PHASER:
		_behavior_timer = randf_range(0.95, 1.45)
	elif enemy_data.behavior_type == EnemyData.BehaviorType.TESLA_COIL or enemy_data.behavior_type == EnemyData.BehaviorType.VOID_PRISM:
		_new_behavior_stage = 0
		_behavior_timer = randf_range(0.75, 1.35)
	_visual.texture = enemy_data.sprite_texture
	var texture_size: Vector2 = _visual.texture.get_size()
	var visual_scale: float = get_effective_width() / texture_size.x
	_visual.scale = Vector2.ONE * visual_scale
	_visual.self_modulate = _get_idle_tint()
	var hull: CircleShape2D = _hitbox.shape as CircleShape2D
	hull.radius = get_effective_width() * 0.41


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	if _stun_remaining > 0.0:
		_stun_remaining = maxf(_stun_remaining - world_delta, 0.0)
		if _stun_remaining > 0.0:
			_visual.position = Vector2(
				randf_range(-STUN_JITTER_PX, STUN_JITTER_PX),
				randf_range(-STUN_JITTER_PX, STUN_JITTER_PX),
			)
			return
		_visual.position = Vector2.ZERO
		_visual.self_modulate = _get_idle_tint()
		queue_redraw()
	_visual_elapsed += world_delta

	match enemy_data.behavior_type:
		EnemyData.BehaviorType.BULL_CHARGER:
			_process_bull_charger(world_delta)
		EnemyData.BehaviorType.MILK_BOMBER:
			_process_milk_bomber(world_delta)
		EnemyData.BehaviorType.SNIPER_COW:
			_process_sniper_cow(world_delta)
		EnemyData.BehaviorType.SPLITTER_COW:
			_process_splitter(world_delta)
		EnemyData.BehaviorType.SHIELD_PALADIN:
			_process_paladin(world_delta)
		EnemyData.BehaviorType.CRYO_COW:
			_process_cryo(world_delta)
		EnemyData.BehaviorType.CARAMEL_MORTAR:
			_process_caramel_mortar(world_delta)
		EnemyData.BehaviorType.FORGE_STRIKER:
			_process_forge_striker(world_delta)
		EnemyData.BehaviorType.ASTRAL_PHASER:
			_process_astral_phaser(world_delta)
		EnemyData.BehaviorType.TESLA_COIL:
			_process_tesla_coil(world_delta)
		EnemyData.BehaviorType.LANCER_DASH:
			_process_lancer_dash(world_delta)
		EnemyData.BehaviorType.VOID_PRISM:
			_process_void_prism(world_delta)
		_:
			_process_standard_enemy(world_delta)


func _process_standard_enemy(world_delta: float) -> void:
	_apply_idle_motion()
	_update_chase_lane(world_delta)
	var formation_shooter: bool = enemy_data.move_pattern == EnemyData.MovePattern.FORMATION_SHOOTER
	var movement_y: float = 0.0
	if enemy_data.move_pattern != EnemyData.MovePattern.STRAIGHT:
		_elapsed += world_delta
		movement_y = sin(_elapsed * TAU * enemy_data.sine_frequency + sine_phase_offset) * enemy_data.sine_amplitude

	var next_x: float = global_position.x - enemy_data.speed * world_delta
	if formation_shooter:
		next_x = _get_approach_x(_hold_x, world_delta)
	global_position = Vector2(next_x, _spawn_y + movement_y)
	_apply_enemy_separation(world_delta, movement_y)

	if formation_shooter:
		if absf(next_x - _hold_x) <= 0.5 and enemy_data.can_shoot:
			_fire_when_ready(world_delta)
	elif next_x < get_viewport_rect().position.x - ENTRY_OFFSET:
		global_position = get_spawn_position(get_viewport_rect(), enemy_data, player, ELITE_SCALE_MULT if is_elite else 1.0)
		_spawn_y = global_position.y
		_elapsed = 0.0


func _process_splitter(world_delta: float) -> void:
	_process_standard_enemy(world_delta)
	if _hp <= _max_hp * 0.4:
		var pulse: float = 0.65 + 0.35 * absf(sin(_visual_elapsed * TAU * 2.0))
		_visual.self_modulate = Color(1.0, 0.78 + pulse * 0.22, 0.34 + pulse * 0.20, 1.0)


func _process_paladin(world_delta: float) -> void:
	_apply_idle_motion()
	var next_x: float = _get_approach_x(_hold_x, world_delta)
	global_position = Vector2(next_x, _spawn_y + sin(_visual_elapsed * 2.2) * 8.0)
	if absf(next_x - _hold_x) > 0.5:
		return
	global_position.x = _hold_x
	_behavior_timer -= world_delta
	if _behavior_timer <= 0.0:
		_paladin_shield_up = not _paladin_shield_up
		_behavior_timer = PALADIN_SHIELD_SECONDS if _paladin_shield_up else PALADIN_VULNERABLE_SECONDS
		queue_redraw()
	if not _paladin_shield_up:
		_fire_when_ready(world_delta)


func _process_cryo(world_delta: float) -> void:
	_apply_idle_motion()
	var next_x: float = _get_approach_x(_hold_x, world_delta)
	var bounds: Rect2 = get_viewport_rect()
	var margin: float = get_effective_width() * 0.5 + HUD_MARGIN
	var top: float = bounds.position.y + margin
	var bottom: float = bounds.end.y - BOTTOM_MARGIN - get_effective_width() * 0.5
	if bottom < top:
		top = bounds.get_center().y
		bottom = top
	if absf(next_x - _hold_x) <= 0.5:
		next_x = _hold_x
		_spawn_y += _cryo_direction * 95.0 * world_delta
		if _spawn_y <= top or _spawn_y >= bottom:
			_spawn_y = clampf(_spawn_y, top, bottom)
			_cryo_direction *= -1.0
	global_position = Vector2(next_x, _spawn_y)
	if absf(next_x - _hold_x) <= 0.5:
		_fire_cryo_fan(world_delta)


func _process_caramel_mortar(world_delta: float) -> void:
	_apply_idle_motion()
	var next_x: float = _get_approach_x(_hold_x, world_delta)
	global_position = Vector2(next_x, _spawn_y + sin(_visual_elapsed * 2.0) * 6.0)
	if absf(next_x - _hold_x) > 2.0:
		return
	global_position.x = _hold_x
	_seconds_until_shot -= world_delta
	if _seconds_until_shot <= 0.0:
		_launch_caramel_mortar()
		_seconds_until_shot = maxf(_get_effective_fire_interval(enemy_data.fire_interval), 0.9)


func _launch_caramel_mortar() -> void:
	var container: Node2D = mines_container if is_instance_valid(mines_container) else get_parent() as Node2D
	if container == null or not is_instance_valid(enemy_bullet_pool):
		return
	var viewport: Rect2 = get_viewport_rect()
	var aim_pos: Vector2 = Vector2(viewport.position.x + viewport.size.x * 0.34, viewport.get_center().y)
	if is_instance_valid(player) and not player.is_queued_for_deletion():
		aim_pos = player.global_position + Vector2(randf_range(35.0, 120.0), randf_range(-40.0, 40.0))
	var min_x: float = viewport.position.x + 160.0
	var max_x: float = viewport.position.x + viewport.size.x * 0.65
	var min_y: float = viewport.position.y + HUD_MARGIN + 44.0
	var max_y: float = viewport.end.y - BOTTOM_MARGIN - 44.0
	var offsets: Array[float] = [0.0]
	if is_elite:
		offsets = [-70.0, 70.0]
	for offset_y: float in offsets:
		var bomb: CaramelMortarBomb = CARAMEL_MORTAR_SCENE.instantiate() as CaramelMortarBomb
		bomb.start_pos = global_position + Vector2.LEFT * (get_effective_width() * 0.35)
		bomb.target_pos = Vector2(clampf(aim_pos.x, min_x, max_x), clampf(aim_pos.y + offset_y, min_y, max_y))
		bomb.enemy_bullet_pool = enemy_bullet_pool
		bomb.projectile_texture = enemy_data.projectile_texture
		container.add_child(bomb)
	AudioManager.play_sfx("shoot", 0.06, -5.0)


func _process_forge_striker(world_delta: float) -> void:
	_apply_idle_motion()
	_update_chase_lane(world_delta)
	_elapsed += world_delta
	var movement_y: float = sin(_elapsed * TAU * enemy_data.sine_frequency + sine_phase_offset) * enemy_data.sine_amplitude
	var viewport: Rect2 = get_viewport_rect()
	var difficulty_surge: float = 0.88 if GameState.is_easy_mode() else (1.10 if GameState.is_hard_mode() else 1.0)
	var move_speed: float = enemy_data.speed
	if _striker_fired:
		move_speed = maxf(enemy_data.charge_speed * 0.85, enemy_data.speed * 1.65) * difficulty_surge
	var next_x: float = global_position.x - move_speed * world_delta
	global_position = Vector2(next_x, _spawn_y + movement_y)
	_apply_enemy_separation(world_delta, movement_y)

	if not _striker_fired and global_position.x <= viewport.position.x + viewport.size.x * 0.76:
		_striker_fired = true
		_fire_striker_burst()
	elif global_position.x < viewport.position.x - ENTRY_OFFSET:
		global_position = get_spawn_position(viewport, enemy_data, player, ELITE_SCALE_MULT if is_elite else 1.0)
		_spawn_y = global_position.y
		_elapsed = 0.0
		_striker_fired = false


func _fire_striker_burst() -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var muzzle: Vector2 = global_position + Vector2.LEFT * (get_effective_width() * 0.42)
	var direction: Vector2 = Vector2.LEFT
	if is_instance_valid(player) and not player.is_queued_for_deletion():
		direction = muzzle.direction_to(player.global_position)
	var angles: Array[float] = [-8.0, 8.0]
	if is_elite:
		angles = [-15.0, 0.0, 15.0]
	var speed: float = _get_effective_projectile_speed(enemy_data.projectile_speed)
	for angle: float in angles:
		enemy_bullet_pool.spawn_bullet(muzzle, direction.rotated(deg_to_rad(angle)) * speed, enemy_data.projectile_texture)
	AudioManager.play_sfx("shoot", 0.06, -5.0)


func _process_astral_phaser(world_delta: float) -> void:
	match _phaser_state:
		PhaserState.ENTERING:
			_apply_idle_motion()
			var next_x: float = _get_approach_x(_hold_x, world_delta)
			global_position = Vector2(next_x, _spawn_y)
			if absf(global_position.x - _hold_x) <= 2.0:
				global_position.x = _hold_x
				_phaser_state = PhaserState.IDLE
				_behavior_timer = randf_range(0.65, 1.15)
		PhaserState.IDLE:
			_apply_idle_motion()
			global_position = Vector2(_hold_x, _spawn_y)
			_behavior_timer -= world_delta
			if _behavior_timer <= 0.0:
				var bounds: Vector2 = get_spawn_y_bounds(get_viewport_rect(), enemy_data, ELITE_SCALE_MULT if is_elite else 1.0)
				var chosen_y: float = randf_range(bounds.x, bounds.y)
				for _attempt: int in range(5):
					if absf(chosen_y - global_position.y) >= 110.0:
						break
					chosen_y = randf_range(bounds.x, bounds.y)
				_phaser_target_y = chosen_y
				_phaser_state = PhaserState.TELEGRAPH
				_behavior_timer = maxf(enemy_data.telegraph_duration, 0.50)
				queue_redraw()
		PhaserState.TELEGRAPH:
			_visual.position = Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5))
			_behavior_timer = maxf(_behavior_timer - world_delta, 0.0)
			queue_redraw()
			if _behavior_timer <= 0.0:
				_visual.position = Vector2.ZERO
				_spawn_y = _phaser_target_y
				global_position = Vector2(_hold_x, _spawn_y)
				_fire_astral_fan()
				_phaser_state = PhaserState.IDLE
				_behavior_timer = maxf(_get_effective_fire_interval(enemy_data.fire_interval), 0.95)
				queue_redraw()


func _process_tesla_coil(world_delta: float) -> void:
	_apply_idle_motion()
	var next_x: float = _get_approach_x(_hold_x, world_delta)
	global_position = Vector2(next_x, _spawn_y + sin(_visual_elapsed * 2.0) * 7.0)
	if absf(next_x - _hold_x) > 2.0:
		return
	global_position.x = _hold_x
	_behavior_timer = maxf(_behavior_timer - world_delta, 0.0)
	if _new_behavior_stage == 0:
		if _behavior_timer <= 0.0:
			_new_behavior_stage = 1
			_behavior_timer = maxf(enemy_data.telegraph_duration, 0.35)
			queue_redraw()
	else:
		queue_redraw()
		if _behavior_timer <= 0.0:
			_fire_sector_fan(3, 28.0, 0.0)
			_new_behavior_stage = 0
			_behavior_timer = maxf(_get_effective_fire_interval(enemy_data.fire_interval) - enemy_data.telegraph_duration, 0.65)
			queue_redraw()


func _process_lancer_dash(world_delta: float) -> void:
	_apply_idle_motion()
	var next_x: float = _get_approach_x(_hold_x, world_delta)
	global_position = Vector2(next_x, _spawn_y)
	if absf(next_x - _hold_x) > 2.0:
		return
	global_position.x = _hold_x
	if _new_behavior_stage == 0:
		_spawn_y = _track_player_y(_spawn_y, 190.0, world_delta)
		_behavior_timer += world_delta
		if _behavior_timer >= enemy_data.track_duration:
			_new_behavior_stage = 1
			_behavior_timer = maxf(enemy_data.telegraph_duration, 0.35)
			queue_redraw()
	elif _new_behavior_stage == 1:
		_behavior_timer = maxf(_behavior_timer - world_delta, 0.0)
		queue_redraw()
		if _behavior_timer <= 0.0:
			_fire_lancer_bolt()
			_new_behavior_stage = 2
			_behavior_timer = 0.14
			queue_redraw()
	elif _new_behavior_stage == 2:
		_behavior_timer = maxf(_behavior_timer - world_delta, 0.0)
		if _behavior_timer <= 0.0:
			_fire_lancer_bolt()
			_new_behavior_stage = 3
			_behavior_timer = maxf(_get_effective_fire_interval(enemy_data.fire_interval) - enemy_data.track_duration - enemy_data.telegraph_duration, 0.55)
			var lane_bounds: Vector2 = get_spawn_y_bounds(get_viewport_rect(), enemy_data, ELITE_SCALE_MULT if is_elite else 1.0)
			_spawn_y = clampf(_spawn_y + randf_range(-110.0, 110.0), lane_bounds.x, lane_bounds.y)
	else:
		_behavior_timer = maxf(_behavior_timer - world_delta, 0.0)
		if _behavior_timer <= 0.0:
			_new_behavior_stage = 0
			_behavior_timer = 0.0


func _process_void_prism(world_delta: float) -> void:
	_apply_idle_motion()
	var next_x: float = _get_approach_x(_hold_x, world_delta)
	global_position = Vector2(next_x, _spawn_y)
	if absf(next_x - _hold_x) > 2.0:
		return
	global_position.x = _hold_x
	_behavior_timer = maxf(_behavior_timer - world_delta, 0.0)
	if _new_behavior_stage == 0:
		if _behavior_timer <= 0.0:
			_new_behavior_stage = 1
			_behavior_timer = maxf(enemy_data.telegraph_duration, 0.35)
			queue_redraw()
	else:
		queue_redraw()
		if _behavior_timer <= 0.0:
			_fire_sector_fan(6, 0.0, _prism_rotation_degrees)
			_prism_rotation_degrees = fposmod(_prism_rotation_degrees + 30.0, 360.0)
			_new_behavior_stage = 0
			_behavior_timer = maxf(_get_effective_fire_interval(enemy_data.fire_interval) - enemy_data.telegraph_duration, 0.65)
			queue_redraw()


func _fire_lancer_bolt() -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var muzzle: Vector2 = global_position + Vector2.LEFT * (get_effective_width() * 0.44)
	var speed: float = _get_effective_projectile_speed(enemy_data.projectile_speed)
	enemy_bullet_pool.spawn_bullet(muzzle, Vector2.LEFT * speed, enemy_data.projectile_texture)
	AudioManager.play_sfx("shoot", 0.05, -6.0)


func _fire_sector_fan(count: int, spread_degrees: float, rotation_degrees: float) -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var muzzle: Vector2 = global_position + Vector2.LEFT * (get_effective_width() * 0.42)
	var center_direction: Vector2 = Vector2.LEFT
	if is_instance_valid(player) and not player.is_queued_for_deletion():
		center_direction = muzzle.direction_to(player.global_position)
	var speed: float = _get_effective_projectile_speed(enemy_data.projectile_speed)
	for index: int in range(count):
		var offset_degrees: float = rotation_degrees
		if count == 3:
			offset_degrees += float(index - 1) * spread_degrees
		else:
			offset_degrees += 360.0 * float(index) / float(count)
		var velocity: Vector2 = center_direction.rotated(deg_to_rad(offset_degrees)) * speed
		enemy_bullet_pool.spawn_bullet(muzzle, velocity, enemy_data.projectile_texture)
	AudioManager.play_sfx("shoot", 0.05, -6.0)


func _fire_astral_fan() -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var muzzle: Vector2 = global_position + Vector2.LEFT * (get_effective_width() * 0.42)
	var direction: Vector2 = Vector2.LEFT
	if is_instance_valid(player) and not player.is_queued_for_deletion():
		direction = muzzle.direction_to(player.global_position)
	var angles: Array[float] = [-14.0, 0.0, 14.0]
	if is_elite:
		angles = [-24.0, -12.0, 0.0, 12.0, 24.0]
	var speed: float = _get_effective_projectile_speed(enemy_data.projectile_speed)
	for angle: float in angles:
		enemy_bullet_pool.spawn_bullet(muzzle, direction.rotated(deg_to_rad(angle)) * speed, enemy_data.projectile_texture)
	AudioManager.play_sfx("shoot", 0.06, -5.0)


func _fire_cryo_fan(world_delta: float) -> void:
	if not is_instance_valid(player) or not is_instance_valid(enemy_bullet_pool):
		return
	_seconds_until_shot -= world_delta
	if _seconds_until_shot > 0.0:
		return
	var muzzle: Vector2 = global_position + Vector2.LEFT * enemy_data.target_width * 0.42
	var direction: Vector2 = muzzle.direction_to(player.global_position)
	var spread: Array[float] = [-13.0, 0.0, 13.0]
	if is_elite:
		spread = [-26.0, -13.0, 0.0, 13.0, 26.0]
	for angle: float in spread:
		var velocity: Vector2 = direction.rotated(deg_to_rad(angle)) * _get_effective_projectile_speed(enemy_data.projectile_speed)
		enemy_bullet_pool.spawn_bullet(muzzle, velocity, enemy_data.projectile_texture)
	_seconds_until_shot = _get_effective_fire_interval(enemy_data.fire_interval)
	AudioManager.play_sfx("shoot", 0.05, -6.0)


func _process_bull_charger(world_delta: float) -> void:
	var viewport: Rect2 = get_viewport_rect()
	match _bull_state:
		BullState.ENTERING:
			_apply_idle_motion()
			var next_x: float = _get_approach_x(_hold_x, world_delta)
			var next_y: float = _track_player_y(global_position.y, BULL_ENTRY_TRACK_SPEED, world_delta)
			global_position = Vector2(next_x, next_y)
			_spawn_y = next_y
			if absf(global_position.x - _hold_x) <= 2.0:
				global_position.x = _hold_x
				_bull_state = BullState.TELEGRAPH
				_behavior_timer = enemy_data.telegraph_duration
				queue_redraw()
		BullState.TELEGRAPH:
			_visual.rotation_degrees = 0.0
			_visual.position = Vector2(
				randf_range(-1.2, 1.2),
				randf_range(-1.5, 1.5),
			)
			_behavior_timer = maxf(_behavior_timer - world_delta, 0.0)
			queue_redraw()
			if _behavior_timer <= 0.0:
				_bull_state = BullState.CHARGING
				_visual.position = Vector2.ZERO
				queue_redraw()
		BullState.CHARGING:
			_visual.rotation_degrees = 0.0
			_visual.position = Vector2(
				randf_range(-1.0, 1.0),
				randf_range(-BULL_CHARGE_JITTER_PX, BULL_CHARGE_JITTER_PX),
			)
			var difficulty_charge_mult: float = 0.88 if GameState.is_easy_mode() else (1.10 if GameState.is_hard_mode() else 1.0)
			var charge_multiplier: float = (1.15 if is_elite else 1.0) * difficulty_charge_mult
			global_position.x -= enemy_data.charge_speed * charge_multiplier * world_delta
			if global_position.x < viewport.position.x - ENTRY_OFFSET:
				global_position = get_spawn_position(viewport, enemy_data, player, ELITE_SCALE_MULT if is_elite else 1.0)
				_spawn_y = global_position.y
				formation_hold_x = INF
				_pick_hold_x()
				_bull_state = BullState.ENTERING
				_visual.position = Vector2.ZERO


func _process_milk_bomber(world_delta: float) -> void:
	_apply_idle_motion()
	_elapsed += world_delta
	var movement_y: float = sin(_elapsed * TAU * enemy_data.sine_frequency + sine_phase_offset) * enemy_data.sine_amplitude
	var next_x: float = global_position.x - enemy_data.speed * world_delta
	global_position = Vector2(next_x, _spawn_y + movement_y)
	_apply_enemy_separation(world_delta, movement_y)

	var viewport: Rect2 = get_viewport_rect()
	if global_position.x < viewport.position.x - ENTRY_OFFSET:
		global_position = get_spawn_position(viewport, enemy_data, player, ELITE_SCALE_MULT if is_elite else 1.0)
		_spawn_y = global_position.y
		_elapsed = 0.0
		return

	if global_position.x > viewport.position.x + 180.0 and global_position.x < viewport.end.x - 60.0:
		_behavior_timer -= world_delta
		if _behavior_timer <= 0.0:
			_drop_milk_mine()
			_behavior_timer = maxf(enemy_data.mine_drop_interval, 0.6)


func _process_sniper_cow(world_delta: float) -> void:
	match _sniper_state:
		SniperState.ENTERING:
			_apply_idle_motion()
			var next_x: float = _get_approach_x(_hold_x, world_delta)
			global_position = Vector2(next_x, _spawn_y)
			if absf(global_position.x - _hold_x) <= 2.0:
				global_position.x = _hold_x
				_sniper_state = SniperState.TRACKING
				_behavior_timer = enemy_data.track_duration
		SniperState.TRACKING:
			_apply_idle_motion()
			var track_speed: float = enemy_data.chase_y_speed if enemy_data.chase_y_speed > 0.0 else 160.0
			_spawn_y = _track_player_y(_spawn_y, track_speed, world_delta)
			global_position = Vector2(_hold_x, _spawn_y)
			_behavior_timer -= world_delta
			if _behavior_timer <= 0.0:
				_sniper_state = SniperState.LOCKED
				_behavior_timer = enemy_data.telegraph_duration
				_visual.position = Vector2.ZERO
				_visual.rotation_degrees = 0.0
				queue_redraw()
		SniperState.LOCKED:
			_visual.position = Vector2.ZERO
			_visual.rotation_degrees = 0.0
			_behavior_timer = maxf(_behavior_timer - world_delta, 0.0)
			queue_redraw()
			if _behavior_timer <= 0.0:
				_fire_sniper_rail()
				_sniper_state = SniperState.COOLDOWN
				_behavior_timer = maxf(_get_effective_fire_interval(enemy_data.fire_interval), 0.5)
				queue_redraw()
		SniperState.COOLDOWN:
			_apply_idle_motion()
			_behavior_timer -= world_delta
			if _behavior_timer <= 0.0:
				_sniper_state = SniperState.TRACKING
				_behavior_timer = enemy_data.track_duration


func _apply_idle_motion() -> void:
	var idle_phase: float = _visual_elapsed * TAU * IDLE_BOB_FREQUENCY
	_visual.position.x = 0.0
	_visual.position.y = sin(idle_phase) * IDLE_BOB_HEIGHT
	_visual.rotation_degrees = sin(idle_phase) * IDLE_TILT_DEGREES


func _uses_hold_column() -> bool:
	return (
		enemy_data.move_pattern == EnemyData.MovePattern.FORMATION_SHOOTER
		or enemy_data.behavior_type == EnemyData.BehaviorType.BULL_CHARGER
		or enemy_data.behavior_type == EnemyData.BehaviorType.SNIPER_COW
		or enemy_data.behavior_type == EnemyData.BehaviorType.SHIELD_PALADIN
		or enemy_data.behavior_type == EnemyData.BehaviorType.CRYO_COW
		or enemy_data.behavior_type == EnemyData.BehaviorType.CARAMEL_MORTAR
		or enemy_data.behavior_type == EnemyData.BehaviorType.ASTRAL_PHASER
		or enemy_data.behavior_type == EnemyData.BehaviorType.TESLA_COIL
		or enemy_data.behavior_type == EnemyData.BehaviorType.LANCER_DASH
		or enemy_data.behavior_type == EnemyData.BehaviorType.VOID_PRISM
	)


func _pick_hold_x() -> void:
	_hold_x = formation_hold_x
	var viewport: Rect2 = get_viewport_rect()
	var effective_width: float = get_effective_width()
	var min_x: float = viewport.position.x + viewport.size.x * 0.55
	var max_x: float = maxf(min_x, viewport.end.x - effective_width * 0.65)
	if is_inf(_hold_x):
		var scale_x: float = viewport.size.x / REFERENCE_WIDTH
		_hold_x = randf_range(enemy_data.hold_x_min * scale_x, enemy_data.hold_x_max * scale_x)
	_hold_x = clampf(_hold_x, min_x, max_x)


func get_effective_width() -> float:
	return enemy_data.target_width * STANDARD_SCALE_MULT * (ELITE_SCALE_MULT if is_elite else 1.0)


func _get_idle_tint() -> Color:
	return ELITE_TINT if is_elite else Color.WHITE


func _get_effective_fire_interval(base_interval: float) -> float:
	return base_interval * (ELITE_FIRE_INTERVAL_MULT if is_elite else 1.0) * GameState.get_enemy_fire_interval_mult()


func _get_effective_projectile_speed(base_speed: float) -> float:
	return base_speed * GameState.get_enemy_bullet_speed_mult()


func _track_player_y(current_y: float, track_speed: float, world_delta: float) -> float:
	if not is_instance_valid(player) or player.is_queued_for_deletion():
		return current_y
	var bounds: Vector2 = get_spawn_y_bounds(get_viewport_rect(), enemy_data, ELITE_SCALE_MULT if is_elite else 1.0)
	var target_y: float = clampf(player.global_position.y, bounds.x, bounds.y)
	return move_toward(current_y, target_y, track_speed * world_delta)


func _drop_milk_mine() -> void:
	var container: Node2D = mines_container if is_instance_valid(mines_container) else get_parent() as Node2D
	if container == null:
		return
	var mine_offsets: Array[float] = [0.0]
	if is_elite:
		mine_offsets = [-24.0, 24.0]
	for offset_y: float in mine_offsets:
		var mine: MilkMine = MILK_MINE_SCENE.instantiate() as MilkMine
		mine.player = player
		mine.enemy_bullet_pool = enemy_bullet_pool
		var drop_pos: Vector2 = global_position + Vector2(0.0, 20.0 + offset_y)
		mine.position = container.to_local(drop_pos)
		container.add_child(mine)


func _fire_sniper_rail() -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var muzzle: Vector2 = global_position + Vector2.LEFT * (get_effective_width() * 0.45)
	var angles: Array[float] = [0.0]
	if is_elite:
		angles = [-10.0, 0.0, 10.0]
	for angle: float in angles:
		var velocity: Vector2 = Vector2.LEFT.rotated(deg_to_rad(angle)) * _get_effective_projectile_speed(enemy_data.projectile_speed)
		enemy_bullet_pool.spawn_bullet(muzzle, velocity, enemy_data.projectile_texture)
	AudioManager.play_sfx("shoot", 0.05, -6.0)


func _draw() -> void:
	if is_queued_for_deletion() or enemy_data == null:
		return
	if is_elite:
		var hp_ratio: float = clampf(_hp / _max_hp, 0.0, 1.0)
		var hp_bar_rect: Rect2 = Rect2(-29.0, get_effective_width() * 0.5 + 4.0, 58.0, 5.0)
		draw_rect(hp_bar_rect, ELITE_HP_TRACK)
		if hp_ratio > 0.0:
			var fill_rect: Rect2 = Rect2(hp_bar_rect.position, Vector2(hp_bar_rect.size.x * hp_ratio, hp_bar_rect.size.y))
			draw_rect(fill_rect, ELITE_HP_FILL_END.lerp(ELITE_HP_FILL_START, hp_ratio))
	if _stun_remaining > 0.0:
		return
	var viewport: Rect2 = get_viewport_rect()
	var left_local_x: float = viewport.position.x - global_position.x
	var start_x: float = -get_effective_width() * 0.45

	if enemy_data.behavior_type == EnemyData.BehaviorType.BULL_CHARGER and _bull_state == BullState.TELEGRAPH:
		var pulse: float = 0.45 + 0.55 * absf(sin(_visual_elapsed * TAU * 7.0))
		var line_color: Color = BULL_TELEGRAPH_COLOR
		line_color.a = pulse
		var cursor_x: float = start_x
		while cursor_x > left_local_x:
			var dash_end: float = maxf(cursor_x - BULL_DASH_LENGTH, left_local_x)
			draw_line(Vector2(cursor_x, 0.0), Vector2(dash_end, 0.0), line_color, 2.5)
			cursor_x -= BULL_DASH_LENGTH + BULL_DASH_GAP
	elif enemy_data.behavior_type == EnemyData.BehaviorType.SNIPER_COW and _sniper_state == SniperState.LOCKED:
		var is_final_flash: bool = _behavior_timer <= SNIPER_CORAL_FLASH_WINDOW
		var base_color: Color = SNIPER_LASER_CORAL if is_final_flash else SNIPER_LASER_BLUE
		var alpha: float = (0.55 + 0.45 * absf(sin(_visual_elapsed * TAU * 14.0))) if is_final_flash else 0.80
		var glow_color: Color = base_color
		glow_color.a = alpha * 0.28
		var core_color: Color = base_color
		core_color.a = alpha
		draw_line(Vector2(start_x, 0.0), Vector2(left_local_x, 0.0), glow_color, 5.5 if is_final_flash else 4.0)
		draw_line(Vector2(start_x, 0.0), Vector2(left_local_x, 0.0), core_color, 2.6 if is_final_flash else 1.8)
	if enemy_data.behavior_type == EnemyData.BehaviorType.SHIELD_PALADIN and _paladin_shield_up:
		var shield_color: Color = Color(1.0, 0.78, 0.28, 0.28 + 0.12 * absf(sin(_visual_elapsed * 3.0)))
		var shield_points: PackedVector2Array = PackedVector2Array()
		for index: int in range(9):
			var angle: float = deg_to_rad(-68.0 + float(index) * 17.0)
			shield_points.append(Vector2.LEFT * (get_effective_width() * 0.52) + Vector2.from_angle(angle) * 38.0)
		for index: int in range(shield_points.size() - 1):
			draw_line(shield_points[index], shield_points[index + 1], shield_color, 7.0, true)
	elif enemy_data.behavior_type == EnemyData.BehaviorType.TESLA_COIL and _new_behavior_stage == 1:
		var pulse: float = 0.5 + 0.5 * absf(sin(_visual_elapsed * TAU * 7.0))
		var tint: Color = Color("#10B981")
		tint.a = 0.40 + pulse * 0.55
		var top_local_y: float = get_viewport_rect().position.y - global_position.y
		var bottom_local_y: float = get_viewport_rect().end.y - global_position.y
		draw_line(Vector2(0.0, top_local_y), Vector2(0.0, -get_effective_width() * 0.5), tint, 2.5, true)
		draw_line(Vector2(0.0, get_effective_width() * 0.5), Vector2(0.0, bottom_local_y), tint, 2.5, true)
	elif enemy_data.behavior_type == EnemyData.BehaviorType.LANCER_DASH and _new_behavior_stage == 1:
		var is_final_flash: bool = _behavior_timer <= SNIPER_CORAL_FLASH_WINDOW
		var pulse: float = 0.5 + 0.5 * absf(sin(_visual_elapsed * TAU * 12.0))
		var tint: Color = Color("#FFD166") if is_final_flash else Color("#2EC4B6")
		tint.a = 0.55 + pulse * 0.45
		draw_line(Vector2(start_x, 0.0), Vector2(left_local_x, 0.0), Color(tint.r, tint.g, tint.b, tint.a * 0.30), 6.0, true)
		draw_line(Vector2(start_x, 0.0), Vector2(left_local_x, 0.0), tint, 2.6, true)
	elif enemy_data.behavior_type == EnemyData.BehaviorType.VOID_PRISM and _new_behavior_stage == 1:
		var prism_color: Color = Color(1.0, 0.36, 0.47, 0.48 + 0.48 * absf(sin(_visual_elapsed * TAU * 6.0)))
		draw_arc(Vector2.ZERO, get_effective_width() * 0.62, deg_to_rad(_prism_rotation_degrees), TAU + deg_to_rad(_prism_rotation_degrees), 6, prism_color, 3.2, true)
	elif enemy_data.behavior_type == EnemyData.BehaviorType.ASTRAL_PHASER and _phaser_state == PhaserState.TELEGRAPH:
		var dy: float = _phaser_target_y - global_position.y
		var pulse: float = 0.5 + 0.5 * absf(sin(_visual_elapsed * TAU * 8.0))
		var ring_col: Color = Color("#A78BFA")
		ring_col.a = 0.45 + 0.45 * pulse
		draw_line(Vector2.ZERO, Vector2(0.0, dy), Color(0.65, 0.55, 0.98, 0.35), 2.0, true)
		draw_arc(Vector2(0.0, dy), 26.0 + pulse * 6.0, 0.0, TAU, 24, ring_col, 3.0, true)
		draw_circle(Vector2(0.0, dy), 8.0, Color(1.0, 0.85, 0.45, 0.75 * pulse))


func _update_chase_lane(world_delta: float) -> void:
	if enemy_data.chase_y_speed <= 0.0 or not is_instance_valid(player) or player.is_queued_for_deletion():
		return
	if global_position.x <= player.global_position.x + enemy_data.chase_stop_margin_x:
		return
	var bounds: Vector2 = get_spawn_y_bounds(get_viewport_rect(), enemy_data, ELITE_SCALE_MULT if is_elite else 1.0)
	var target_y: float = clampf(player.global_position.y, bounds.x, bounds.y)
	_spawn_y = move_toward(_spawn_y, target_y, enemy_data.chase_y_speed * world_delta)


func _apply_enemy_separation(world_delta: float, movement_y: float) -> void:
	var separation_radius: float = maxf(SEPARATION_RADIUS_MIN, get_effective_width() * SEPARATION_WIDTH_MULTIPLIER)
	var separation_direction: Vector2 = Vector2.ZERO
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		if node == self or node is BossEnemy or node.is_queued_for_deletion():
			continue
		if node is not BaseEnemy:
			continue
		var other: BaseEnemy = node as BaseEnemy
		if not other.is_physics_processing():
			continue
		separation_radius = maxf(separation_radius, (get_effective_width() + other.get_effective_width()) * 0.55)
		var away: Vector2 = global_position - other.global_position
		var distance: float = away.length()
		if distance >= separation_radius:
			continue
		if distance == 0.0:
			away = Vector2.UP if get_instance_id() < other.get_instance_id() else Vector2.DOWN
		else:
			away /= distance
		var influence: float = (separation_radius - distance) / separation_radius
		separation_direction += away * influence
	if separation_direction == Vector2.ZERO:
		return
	var maximum_step: float = SEPARATION_SPEED * world_delta
	var separation_step: Vector2 = (separation_direction * maximum_step).limit_length(maximum_step)
	var bounds: Vector2 = get_spawn_y_bounds(get_viewport_rect(), enemy_data, ELITE_SCALE_MULT if is_elite else 1.0)
	_spawn_y = clampf(_spawn_y + separation_step.y, bounds.x, bounds.y)
	var viewport: Rect2 = get_viewport_rect()
	var extent: float = get_effective_width() * 0.5
	var top: float = viewport.position.y + HUD_MARGIN + extent
	var bottom: float = viewport.end.y - BOTTOM_MARGIN - extent
	var actual_y: float = clampf(_spawn_y + movement_y, top, bottom)
	global_position = Vector2(global_position.x + separation_step.x, actual_y)


static func get_spawn_position(viewport_rect: Rect2, data: EnemyData, target: Node2D = null, scale_multiplier: float = 1.0) -> Vector2:
	var bounds: Vector2 = get_spawn_y_bounds(viewport_rect, data, scale_multiplier)
	var min_y: float = bounds.x
	var max_y: float = bounds.y
	if is_instance_valid(target) and not target.is_queued_for_deletion():
		var target_y: float = clampf(target.global_position.y, min_y, max_y)
		min_y = maxf(min_y, target_y - RETURN_Y_SPREAD)
		max_y = minf(max_y, target_y + RETURN_Y_SPREAD)
	return Vector2(viewport_rect.end.x + ENTRY_OFFSET, randf_range(min_y, max_y))


static func get_spawn_y_bounds(viewport_rect: Rect2, data: EnemyData, scale_multiplier: float = 1.0) -> Vector2:
	var extent: float = data.target_width * STANDARD_SCALE_MULT * scale_multiplier * 0.5
	if data.move_pattern != EnemyData.MovePattern.STRAIGHT:
		extent += absf(data.sine_amplitude)
	return Vector2(
		viewport_rect.position.y + HUD_MARGIN + extent,
		viewport_rect.end.y - BOTTOM_MARGIN - extent,
	)


func _get_approach_x(goal_x: float, world_delta: float) -> float:
	var distance: float = absf(global_position.x - goal_x)
	var approach_speed: float = minf(enemy_data.speed, maxf(distance * HOLD_BRAKE_RATE, HOLD_MIN_APPROACH_SPEED))
	return move_toward(global_position.x, goal_x, approach_speed * world_delta)


func _fire_when_ready(world_delta: float) -> void:
	if not is_instance_valid(player) or player.is_queued_for_deletion():
		return
	if not is_instance_valid(enemy_bullet_pool):
		return
	_seconds_until_shot -= world_delta
	if _seconds_until_shot > 0.0:
		return
	var muzzle: Vector2 = global_position + Vector2.LEFT * enemy_data.size
	var direction: Vector2 = muzzle.direction_to(player.global_position)
	var speed: float = _get_effective_projectile_speed(enemy_data.projectile_speed)
	if enemy_data.behavior_type == EnemyData.BehaviorType.SHIELD_PALADIN:
		var burst_angles: Array[float] = [-7.0, 7.0]
		if is_elite:
			burst_angles = [-12.0, 0.0, 12.0]
		for angle: float in burst_angles:
			enemy_bullet_pool.spawn_bullet(muzzle, direction.rotated(deg_to_rad(angle)) * speed, enemy_data.projectile_texture)
	elif is_elite:
		for angle: float in [-14.0, 0.0, 14.0]:
			enemy_bullet_pool.spawn_bullet(muzzle, direction.rotated(deg_to_rad(angle)) * speed)
	elif not GameState.is_easy_mode() and ((wave_number >= 4 and (GameState.current_level >= 2 or GameState.endless_mode_active)) or GameState.is_hard_mode()):
		for angle: float in [-9.0, 9.0]:
			enemy_bullet_pool.spawn_bullet(muzzle, direction.rotated(deg_to_rad(angle)) * speed)
	else:
		enemy_bullet_pool.spawn_bullet(muzzle, direction * speed)
	_seconds_until_shot = _get_effective_fire_interval(enemy_data.fire_interval)


func get_contact_damage() -> int:
	return 0 if is_queued_for_deletion() else enemy_data.contact_damage


func apply_stun(duration: float) -> void:
	if is_queued_for_deletion() or duration <= 0.0:
		return
	_stun_remaining = maxf(_stun_remaining, duration)
	_visual.self_modulate = STUN_TINT
	if enemy_data != null:
		if enemy_data.behavior_type == EnemyData.BehaviorType.BULL_CHARGER:
			if _bull_state == BullState.CHARGING or _bull_state == BullState.TELEGRAPH:
				_bull_state = BullState.TELEGRAPH
				_behavior_timer = enemy_data.telegraph_duration
		elif enemy_data.behavior_type == EnemyData.BehaviorType.SNIPER_COW:
			if _sniper_state == SniperState.LOCKED:
				_sniper_state = SniperState.TRACKING
				_behavior_timer = enemy_data.track_duration
		elif enemy_data.behavior_type == EnemyData.BehaviorType.SHIELD_PALADIN:
			_paladin_shield_up = false
			_behavior_timer = PALADIN_VULNERABLE_SECONDS
		elif enemy_data.behavior_type == EnemyData.BehaviorType.ASTRAL_PHASER:
			if _phaser_state == PhaserState.TELEGRAPH:
				_phaser_state = PhaserState.IDLE
				_behavior_timer = 1.0
		elif enemy_data.behavior_type == EnemyData.BehaviorType.TESLA_COIL:
			_new_behavior_stage = 0
			_behavior_timer = maxf(enemy_data.telegraph_duration, 0.5)
		elif enemy_data.behavior_type == EnemyData.BehaviorType.LANCER_DASH:
			_new_behavior_stage = 0
			_behavior_timer = 0.0
		elif enemy_data.behavior_type == EnemyData.BehaviorType.VOID_PRISM:
			_new_behavior_stage = 0
			_behavior_timer = maxf(enemy_data.telegraph_duration, 0.5)
	queue_redraw()


func take_damage(amount: float) -> void:
	if is_queued_for_deletion():
		return
	if _hit_flash != null:
		_hit_flash.kill()
	_hit_flash_material.set_shader_parameter("flash_amount", 1.0)
	_hit_flash = create_tween()
	_hit_flash.tween_property(_hit_flash_material, "shader_parameter/flash_amount", 0.0, HIT_FLASH_DURATION)
	AudioManager.play_sfx("enemy_hit")
	var applied_damage: float = amount
	if enemy_data.behavior_type == EnemyData.BehaviorType.SHIELD_PALADIN and _paladin_shield_up:
		applied_damage = amount * 0.35
		if amount >= 8.0:
			_paladin_shield_up = false
			_behavior_timer = PALADIN_VULNERABLE_SECONDS
			queue_redraw()
	_hp = maxf(_hp - applied_damage, 0.0)
	if is_elite:
		queue_redraw()
	if _hp == 0.0:
		if enemy_data.behavior_type == EnemyData.BehaviorType.SPLITTER_COW and _stun_remaining <= 0.0 and is_instance_valid(enemy_bullet_pool):
			var orb_count: int = 8 if is_elite else 6
			var orb_speed: float = _get_effective_projectile_speed(enemy_data.projectile_speed)
			for index: int in range(orb_count):
				var angle: float = TAU * float(index) / float(orb_count)
				enemy_bullet_pool.spawn_bullet(global_position, Vector2.from_angle(angle) * orb_speed)
		if is_elite and not (self is BossEnemy):
			EventBus.elite_killed.emit(global_position)
			EventBus.callout_requested.emit(global_position + Vector2(0.0, -34.0), "ELITE DOWN!", Color("#FFD166"))
			for index: int in range(4):
				var angle: float = TAU * float(index) / 4.0
				EventBus.coin_drop_requested.emit(global_position + Vector2.from_angle(angle) * 20.0, 1)
		set_physics_process(false)
		queue_free()
		_on_health_changed()
		EventBus.enemy_killed.emit(enemy_data, global_position)
		return
	_on_health_changed()


func _on_health_changed() -> void:
	pass
