class_name BossEnemy
extends BaseEnemy

enum AttackState { PATROL, BEAM_WARNING, BEAM_ACTIVE, RAIL_WARNING, WARP_WARNING }

const BASE_ENEMY_SCENE_PATH: String = "res://scenes/enemies/base_enemy.tscn"
const BOSS_SCALE_MULT: float = 1.18
const PHASE_TWO_HEALTH_FRACTION: float = 0.5
const FIRST_ATTACK_DELAY: float = 0.55
const BEAM_WARNING_SECONDS: float = 0.85
const BEAM_ACTIVE_SECONDS: float = 0.6
const VOLLEY_WINGS: int = 2
const CARRIER_TWIN_WINGS: int = 1
const CARRIER_CANNON_SPLIT_Y: float = 24.0
const CARRIER_MINE_DRIFT_SPEED: float = 115.0
const MAX_VOLLEY_AIM_DEGREES: float = 25.0
const EMP_TINT_SECONDS: float = 0.4
const RAIL_WARNING_SECONDS: float = 0.75
const WARP_WARNING_SECONDS: float = 0.65

var _boss_data: BossData
var _patrol_down: bool = true
var _attack_state: AttackState = AttackState.PATROL
var _attack_remaining: float = FIRST_ATTACK_DELAY
var _beam_next: bool
var _phase_speed: float = 1.0
var _pending_emp_delay: float = 0.0
var _emp_tint_remaining: float = 0.0
var _carrier_step: int = 0
var _dread_step: int = 0
var _sovereign_step: int = 0
var _overlord_step: int = 0
var _empress_step: int = 0
var _matriarch_step: int = 0
var _titan_step: int = 0
var _warp_target_y: float = 0.0
var _spiral_angle: float = 0.0
var _summoned_minions: Array[BaseEnemy] = []

@onready var _accent: Sprite2D = $Sprite2D
@onready var _beam: BossBeam = $BossBeam


func _ready() -> void:
	super._ready()
	_boss_data = enemy_data as BossData
	_visual.scale = Vector2.ONE * (get_effective_width() / _visual.texture.get_size().x)
	_accent.scale = Vector2.ONE * (get_effective_width() / _accent.texture.get_size().x)
	var boss_collision: CollisionShape2D = $CollisionShape2D
	var boss_hull: CircleShape2D = boss_collision.shape as CircleShape2D
	boss_hull.radius = get_effective_width() * 0.40
	boss_collision.scale = Vector2(1.0, 0.62) if _is_carrier() else Vector2(1.0, 0.58)
	_accent.self_modulate = Color.WHITE
	EventBus.boss_spawned.emit(_boss_data.display_name, _max_hp)


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	if _emp_tint_remaining > 0.0:
		_emp_tint_remaining = maxf(_emp_tint_remaining - world_delta, 0.0)
		if _emp_tint_remaining == 0.0:
			_accent.self_modulate = _get_base_accent()
	var hold_x: float = _get_hold_x()
	if absf(global_position.x - hold_x) > 0.5:
		global_position.x = _get_approach_x(hold_x, world_delta)
		if absf(global_position.x - hold_x) > 0.5:
			return
	global_position.x = hold_x

	if _attack_state == AttackState.PATROL:
		var phase_delta: float = world_delta * _phase_speed
		_patrol(phase_delta)
		_attack_remaining -= phase_delta
		if _attack_remaining <= 0.0:
			_start_attack()
		return

	_attack_remaining -= world_delta
	if _attack_state == AttackState.BEAM_WARNING:
		if _attack_remaining > 0.0:
			_beam.update_warning(BEAM_WARNING_SECONDS - _attack_remaining)
		else:
			_beam.fire()
			_attack_state = AttackState.BEAM_ACTIVE
			_attack_remaining = BEAM_ACTIVE_SECONDS
	elif _attack_state == AttackState.RAIL_WARNING:
		queue_redraw()
		if _attack_remaining <= 0.0:
			if _boss_data.boss_archetype == BossData.BossArchetype.TEMPEST_MATRIARCH:
				_fire_corridor_rails()
			else:
				_fire_rail_cannons()
			_attack_state = AttackState.BEAM_ACTIVE
			_attack_remaining = BEAM_ACTIVE_SECONDS
			queue_redraw()
	elif _attack_state == AttackState.WARP_WARNING:
		queue_redraw()
		if _attack_remaining <= 0.0:
			global_position.y = _warp_target_y
			if _boss_data.boss_archetype == BossData.BossArchetype.OBSIDIAN_TITAN:
				_fire_rail_cannons()
			else:
				_fire_astral_ring()
			_attack_state = AttackState.PATROL
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval) + _pending_emp_delay
			_pending_emp_delay = 0.0
			queue_redraw()
	elif _attack_remaining <= 0.0:
		_beam.clear()
		_attack_state = AttackState.PATROL
		_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval) + _pending_emp_delay
		_pending_emp_delay = 0.0


func _patrol(delta: float) -> void:
	var bounds: Rect2 = get_viewport_rect()
	var boss_extent: float = get_effective_width() * 0.5
	var top: float = bounds.position.y + HUD_MARGIN + boss_extent
	var bottom: float = bounds.end.y - BOTTOM_MARGIN - boss_extent
	if top > bottom:
		var mid: float = (top + bottom) * 0.5
		top = mid
		bottom = mid
	var goal_y: float = bottom if _patrol_down else top
	global_position.y = move_toward(global_position.y, goal_y, _boss_data.patrol_speed * delta)
	if absf(global_position.y - goal_y) <= 0.5:
		global_position.y = goal_y
		_patrol_down = not _patrol_down


func _start_attack() -> void:
	if _is_carrier():
		_start_carrier_attack()
		return
	if _boss_data.boss_archetype == BossData.BossArchetype.DREADNOUGHT:
		_start_dreadnought_attack()
		return
	if _boss_data.boss_archetype == BossData.BossArchetype.SOVEREIGN:
		_start_sovereign_attack()
		return
	if _boss_data.boss_archetype == BossData.BossArchetype.FORGE_OVERLORD:
		_start_overlord_attack()
		return
	if _boss_data.boss_archetype == BossData.BossArchetype.ASTRAL_EMPRESS:
		_start_empress_attack()
		return
	if _boss_data.boss_archetype == BossData.BossArchetype.TEMPEST_MATRIARCH:
		_start_matriarch_attack()
		return
	if _boss_data.boss_archetype == BossData.BossArchetype.OBSIDIAN_TITAN:
		_start_titan_attack()
		return
	if not _beam_next:
		_fire_volley()
		_beam_next = true
		_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)
		return

	var left_x: float = get_viewport_rect().position.x
	var length: float = global_position.x - get_effective_width() * 0.48 - left_x
	_beam.global_position = Vector2(left_x + length * 0.5, global_position.y)
	_beam.warn(length, _boss_data.beam_width)
	_attack_state = AttackState.BEAM_WARNING
	_attack_remaining = BEAM_WARNING_SECONDS
	_beam_next = false


func _start_matriarch_attack() -> void:
	var step: int = _matriarch_step
	_matriarch_step = (_matriarch_step + 1) % 4
	match step:
		0:
			_fire_storm_spiral()
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)
		1:
			_attack_state = AttackState.RAIL_WARNING
			_attack_remaining = RAIL_WARNING_SECONDS
			queue_redraw()
		2:
			_start_boss_beam(Color("#10B981"))
		3:
			if _boss_data.spawns_minions and _boss_data.minion_data != null and _get_live_minion_count() < _boss_data.max_active_minions:
				_deploy_carrier_minions(2 if _is_phase_two() else 1)
			else:
				_fire_storm_spiral()
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)


func _start_titan_attack() -> void:
	var step: int = _titan_step
	_titan_step = (_titan_step + 1) % 5
	match step:
		0:
			_fire_titan_ring()
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)
		1:
			_warp_target_y = clampf(global_position.y + (120.0 if global_position.y < get_viewport_rect().get_center().y else -120.0), HUD_MARGIN + get_effective_width() * 0.5, get_viewport_rect().end.y - BOTTOM_MARGIN - get_effective_width() * 0.5)
			_attack_state = AttackState.WARP_WARNING
			_attack_remaining = WARP_WARNING_SECONDS
			queue_redraw()
		2:
			_launch_carrier_mines()
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)
		3:
			_start_boss_beam(Color("#FF5C77"))
		4:
			if _boss_data.spawns_minions and _boss_data.minion_data != null and _get_live_minion_count() < _boss_data.max_active_minions:
				_deploy_carrier_minions(2 if _is_phase_two() else 1)
			else:
				_fire_titan_ring()
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)


func _start_boss_beam(accent: Color) -> void:
	var left_x: float = get_viewport_rect().position.x
	var length: float = global_position.x - get_effective_width() * 0.48 - left_x
	_beam.global_position = Vector2(left_x + length * 0.5, global_position.y)
	_beam.modulate = accent
	_beam.warn(length, _boss_data.beam_width)
	_attack_state = AttackState.BEAM_WARNING
	_attack_remaining = BEAM_WARNING_SECONDS


func _fire_storm_spiral() -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var muzzle: Vector2 = global_position + Vector2.LEFT * get_effective_width() * 0.42
	var speed: float = _get_effective_projectile_speed(_boss_data.projectile_speed)
	for wing: int in range(2):
		for index: int in range(5):
			var angle: float = _spiral_angle + float(wing) * PI + float(index - 2) * 0.12
			enemy_bullet_pool.spawn_bullet(muzzle, Vector2.from_angle(angle) * speed, _boss_data.projectile_texture)
	_spiral_angle += 0.24
	AudioManager.play_sfx("shoot", 0.06, -4.0)


func _fire_titan_ring() -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var muzzle: Vector2 = global_position + Vector2.LEFT * get_effective_width() * 0.40
	var count: int = 10 if _is_phase_two() else 8
	var speed: float = _get_effective_projectile_speed(_boss_data.projectile_speed) * 0.82
	for index: int in range(count):
		var angle: float = _spiral_angle + TAU * float(index) / float(count)
		enemy_bullet_pool.spawn_bullet(muzzle, Vector2.from_angle(angle) * speed, _boss_data.projectile_texture)
	_spiral_angle += deg_to_rad(15.0)
	AudioManager.play_sfx("shoot", 0.06, -4.0)


func _start_dreadnought_attack() -> void:
	var step: int = _dread_step
	_dread_step = (_dread_step + 1) % 3
	match step:
		0:
			_fire_cheese_spiral()
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)
		1:
			_attack_state = AttackState.RAIL_WARNING
			_attack_remaining = RAIL_WARNING_SECONDS
			queue_redraw()
		2:
			if _get_live_minion_count() < _boss_data.max_active_minions:
				_deploy_carrier_minions()
			else:
				_fire_cheese_spiral()
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)


func _start_sovereign_attack() -> void:
	var step: int = _sovereign_step
	_sovereign_step = (_sovereign_step + 1) % 3
	match step:
		0:
			_fire_glacial_fan()
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)
		1:
			var left_x: float = get_viewport_rect().position.x
			var length: float = global_position.x - get_effective_width() * 0.48 - left_x
			_beam.global_position = Vector2(left_x + length * 0.5, global_position.y)
			_beam.warn(length, _boss_data.beam_width)
			_attack_state = AttackState.BEAM_WARNING
			_attack_remaining = BEAM_WARNING_SECONDS
		2:
			_launch_carrier_mines()
			if _get_live_minion_count() < _boss_data.max_active_minions:
				_deploy_carrier_minions(1)
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)


func _start_overlord_attack() -> void:
	var step: int = _overlord_step
	_overlord_step = (_overlord_step + 1) % 3
	match step:
		0:
			_launch_overlord_mortars()
			_fire_glacial_fan()
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)
		1:
			var left_x: float = get_viewport_rect().position.x
			var length: float = global_position.x - get_effective_width() * 0.48 - left_x
			_beam.global_position = Vector2(left_x + length * 0.5, global_position.y)
			_beam.warn(length, _boss_data.beam_width)
			_attack_state = AttackState.BEAM_WARNING
			_attack_remaining = BEAM_WARNING_SECONDS
		2:
			_fire_cheese_spiral()
			if _get_live_minion_count() < _boss_data.max_active_minions:
				_deploy_carrier_minions(1)
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)


func _launch_overlord_mortars() -> void:
	var container: Node2D = mines_container if is_instance_valid(mines_container) else get_parent() as Node2D
	if container == null or not is_instance_valid(enemy_bullet_pool):
		return
	var viewport: Rect2 = get_viewport_rect()
	var bomb_count: int = 4 if _is_phase_two() else 3
	var min_y: float = viewport.position.y + HUD_MARGIN + 52.0
	var max_y: float = viewport.end.y - BOTTOM_MARGIN - 52.0
	for index: int in range(bomb_count):
		var bomb: CaramelMortarBomb = CARAMEL_MORTAR_SCENE.instantiate() as CaramelMortarBomb
		bomb.start_pos = global_position + Vector2.LEFT * (get_effective_width() * 0.38)
		var frac: float = float(index + 1) / float(bomb_count + 1)
		var tx: float = viewport.position.x + viewport.size.x * randf_range(0.22, 0.54)
		var ty: float = lerpf(min_y, max_y, frac)
		bomb.target_pos = Vector2(tx, ty)
		bomb.enemy_bullet_pool = enemy_bullet_pool
		bomb.projectile_texture = _boss_data.projectile_texture
		container.add_child(bomb)
	AudioManager.play_sfx("shoot", 0.06, -4.0)


func _start_empress_attack() -> void:
	var step: int = _empress_step
	_empress_step = (_empress_step + 1) % 3
	match step:
		0:
			var bounds: Rect2 = get_viewport_rect()
			var boss_extent: float = get_effective_width() * 0.5
			var top: float = bounds.position.y + HUD_MARGIN + boss_extent
			var bottom: float = bounds.end.y - BOTTOM_MARGIN - boss_extent
			var mid: float = (top + bottom) * 0.5
			var anchors: Array[float] = [top, mid, bottom]
			var best_y: float = mid
			var best_dist: float = -1.0
			for candidate: float in anchors:
				var d: float = absf(candidate - global_position.y)
				if d > best_dist:
					best_dist = d
					best_y = candidate
			_warp_target_y = best_y
			_attack_state = AttackState.WARP_WARNING
			_attack_remaining = WARP_WARNING_SECONDS
			queue_redraw()
		1:
			_attack_state = AttackState.RAIL_WARNING
			_attack_remaining = RAIL_WARNING_SECONDS
			queue_redraw()
		2:
			_fire_glacial_fan()
			if _get_live_minion_count() < _boss_data.max_active_minions:
				_deploy_carrier_minions(1)
			_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)


func _fire_astral_ring() -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var orb_count: int = 12 if _is_phase_two() else 10
	var muzzle: Vector2 = global_position + Vector2.LEFT * get_effective_width() * 0.36
	var speed: float = _get_effective_projectile_speed(_boss_data.projectile_speed) * 0.82
	for index: int in range(orb_count):
		var angle: float = _spiral_angle + TAU * float(index) / float(orb_count)
		enemy_bullet_pool.spawn_bullet(muzzle, Vector2.from_angle(angle) * speed, _boss_data.projectile_texture)
	_spiral_angle += 0.28
	AudioManager.play_sfx("shoot", 0.06, -4.0)


func _fire_cheese_spiral() -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var orb_count: int = 10 if _is_phase_two() else 8
	var muzzle: Vector2 = global_position + Vector2.LEFT * get_effective_width() * 0.42
	var speed: float = _get_effective_projectile_speed(_boss_data.projectile_speed) * 0.72
	for index: int in range(orb_count):
		var angle: float = _spiral_angle + TAU * float(index) / float(orb_count)
		enemy_bullet_pool.spawn_bullet(muzzle, Vector2.from_angle(angle) * speed)
	_spiral_angle += 0.38


func _fire_corridor_rails() -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var start_x: float = global_position.x - get_effective_width() * 0.48
	var speed: float = _get_effective_projectile_speed(700.0)
	var burst_count: int = 4 if _is_phase_two() else 3
	for offset_y: float in [-62.0, 62.0]:
		for step_index: int in range(burst_count):
			var shot_origin: Vector2 = Vector2(start_x - float(step_index) * 28.0, global_position.y + offset_y)
			enemy_bullet_pool.spawn_bullet(shot_origin, Vector2.LEFT * speed, _boss_data.projectile_texture)
	AudioManager.play_sfx("shoot", 0.06, -3.0)


func _fire_rail_cannons() -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var boss_scale: float = get_effective_width() / _boss_data.target_width
	var muzzle: Vector2 = global_position + _boss_data.cannon_muzzle_offset * boss_scale
	for offset_y: float in [-62.0, 62.0]:
		var shot_origin: Vector2 = muzzle + Vector2(0.0, offset_y)
		var direction: Vector2 = Vector2.LEFT
		if is_instance_valid(player):
			direction = shot_origin.direction_to(player.global_position)
		var speed: float = _get_effective_projectile_speed(680.0)
		enemy_bullet_pool.spawn_bullet(shot_origin, direction * speed, _boss_data.projectile_texture)


func _fire_glacial_fan() -> void:
	if not is_instance_valid(enemy_bullet_pool):
		return
	var muzzle: Vector2 = global_position + _boss_data.cannon_muzzle_offset * (get_effective_width() / _boss_data.target_width)
	var aim_angle: float = _get_clamped_aim_angle(muzzle)
	var angles: Array[float] = [-22.0, -11.0, 0.0, 11.0, 22.0]
	if _is_phase_two():
		angles = [-30.0, -18.0, -6.0, 6.0, 18.0, 30.0]
	for angle: float in angles:
		var velocity: Vector2 = Vector2.LEFT.rotated(aim_angle + deg_to_rad(angle)) * _get_effective_projectile_speed(_boss_data.projectile_speed)
		enemy_bullet_pool.spawn_bullet(muzzle, velocity, _boss_data.projectile_texture)


func _start_carrier_attack() -> void:
	var step: int = _carrier_step
	_carrier_step = (_carrier_step + 1) % 3
	match step:
		0:
			_fire_carrier_twin_volley()
		1:
			if _boss_data.fires_mine_salvo:
				_launch_carrier_mines()
			else:
				_fire_carrier_twin_volley()
		2:
			if _boss_data.spawns_minions and _boss_data.minion_data != null and _get_live_minion_count() < _boss_data.max_active_minions:
				_deploy_carrier_minions()
			else:
				_fire_carrier_twin_volley()
	_attack_remaining = _get_effective_fire_interval(_boss_data.fire_interval)


func _fire_volley() -> void:
	if not _boss_data.can_shoot or not is_instance_valid(enemy_bullet_pool):
		return
	var muzzle: Vector2 = global_position + Vector2.LEFT * get_effective_width() * 0.48
	var aim_angle: float = _get_clamped_aim_angle(muzzle)
	for index: int in range(-VOLLEY_WINGS, VOLLEY_WINGS + 1):
		var shot_angle: float = aim_angle + deg_to_rad(float(index) * _boss_data.volley_step_degrees)
		var velocity: Vector2 = Vector2.LEFT.rotated(shot_angle) * _get_effective_projectile_speed(_boss_data.projectile_speed)
		enemy_bullet_pool.spawn_bullet(muzzle, velocity)


func _fire_carrier_twin_volley() -> void:
	if not _boss_data.can_shoot or not is_instance_valid(enemy_bullet_pool):
		return
	var boss_scale: float = get_effective_width() / _boss_data.target_width
	var bow_base: Vector2 = global_position + _boss_data.cannon_muzzle_offset * boss_scale
	var cannon_offsets: Array[float] = [-CARRIER_CANNON_SPLIT_Y, CARRIER_CANNON_SPLIT_Y]
	for offset_y: float in cannon_offsets:
		var muzzle: Vector2 = bow_base + Vector2(0.0, offset_y)
		var aim_angle: float = _get_clamped_aim_angle(muzzle)
		for index: int in range(-CARRIER_TWIN_WINGS, CARRIER_TWIN_WINGS + 1):
			var shot_angle: float = aim_angle + deg_to_rad(float(index) * _boss_data.volley_step_degrees)
			var velocity: Vector2 = Vector2.LEFT.rotated(shot_angle) * _get_effective_projectile_speed(_boss_data.projectile_speed)
			enemy_bullet_pool.spawn_bullet(muzzle, velocity)


func _launch_carrier_mines() -> void:
	var container: Node2D = mines_container if is_instance_valid(mines_container) else get_parent() as Node2D
	if container == null:
		return
	var mine_count: int = 2 if _is_phase_two() else 1
	var viewport: Rect2 = get_viewport_rect()
	var top: float = viewport.position.y + HUD_MARGIN + 44.0
	var bottom: float = viewport.end.y - BOTTOM_MARGIN - 44.0
	for index: int in range(mine_count):
		var mine: MilkMine = MILK_MINE_SCENE.instantiate() as MilkMine
		mine.player = player
		mine.enemy_bullet_pool = enemy_bullet_pool
		mine.drift_speed = CARRIER_MINE_DRIFT_SPEED + float(index) * 28.0
		var y_offset: float = 0.0 if mine_count == 1 else (-54.0 if index == 0 else 54.0)
		var spawn_world: Vector2 = Vector2(
			global_position.x + _boss_data.cannon_muzzle_offset.x * (get_effective_width() / _boss_data.target_width),
			clampf(global_position.y + y_offset, top, bottom),
		)
		mine.position = container.to_local(spawn_world)
		container.add_child(mine)


func _deploy_carrier_minions(desired_override: int = -1) -> void:
	var spawner_parent: Node2D = get_parent() as Node2D
	if spawner_parent == null or _boss_data.minion_data == null:
		return
	var active_count: int = _get_live_minion_count()
	var desired: int = desired_override if desired_override > 0 else (2 if _is_phase_two() else 1)
	var to_spawn: int = mini(desired, maxi(_boss_data.max_active_minions - active_count, 0))
	var bounds: Vector2 = BaseEnemy.get_spawn_y_bounds(get_viewport_rect(), _boss_data.minion_data)
	var base_enemy_scene: PackedScene = load(BASE_ENEMY_SCENE_PATH) as PackedScene
	if base_enemy_scene == null:
		return
	for index: int in range(to_spawn):
		var minion: BaseEnemy = base_enemy_scene.instantiate() as BaseEnemy
		minion.enemy_data = _boss_data.minion_data
		minion.player = player
		minion.enemy_bullet_pool = enemy_bullet_pool
		minion.mines_container = mines_container
		var bay_y: float = -66.0 if index % 2 == 0 else 66.0
		var spawn_world: Vector2 = Vector2(
			global_position.x - 42.0,
			clampf(global_position.y + bay_y, bounds.x, bounds.y),
		)
		minion.position = spawner_parent.to_local(spawn_world)
		spawner_parent.add_child(minion)
		_summoned_minions.append(minion)


func _get_live_minion_count() -> int:
	var alive: Array[BaseEnemy] = []
	for minion: BaseEnemy in _summoned_minions:
		if is_instance_valid(minion) and not minion.is_queued_for_deletion():
			alive.append(minion)
	_summoned_minions = alive
	return _summoned_minions.size()


func _clear_summoned_minions() -> void:
	for minion: BaseEnemy in _summoned_minions:
		if is_instance_valid(minion) and not minion.is_queued_for_deletion():
			minion.set_physics_process(false)
			minion.queue_free()
	_summoned_minions.clear()


func _get_clamped_aim_angle(muzzle: Vector2) -> float:
	if not is_instance_valid(player) or player.is_queued_for_deletion():
		return 0.0
	var aim_limit: float = deg_to_rad(MAX_VOLLEY_AIM_DEGREES)
	var aim: Vector2 = muzzle.direction_to(player.global_position)
	return clampf(Vector2.LEFT.angle_to(aim), -aim_limit, aim_limit)


func _is_carrier() -> bool:
	return _boss_data != null and _boss_data.boss_archetype == BossData.BossArchetype.CARRIER


func _get_hold_x() -> float:
	var viewport: Rect2 = get_viewport_rect()
	var edge_offset: float = maxf(get_effective_width() * 0.5 + 88.0, viewport.size.x * 0.18)
	return viewport.end.x - edge_offset


func get_effective_width() -> float:
	return enemy_data.target_width * BOSS_SCALE_MULT


func _is_phase_two() -> bool:
	return _boss_data != null and _hp < _max_hp * PHASE_TWO_HEALTH_FRACTION


func apply_stun(_duration: float) -> void:
	pass


func apply_emp_slow(delay: float) -> void:
	if is_queued_for_deletion() or delay <= 0.0:
		return
	if _attack_state == AttackState.BEAM_ACTIVE:
		_pending_emp_delay += delay
	else:
		_attack_remaining += delay
	_emp_tint_remaining = EMP_TINT_SECONDS
	_accent.self_modulate = STUN_TINT


func _get_base_accent() -> Color:
	if _is_phase_two():
		return _boss_data.phase_two_accent
	return Color.WHITE


func _on_health_changed() -> void:
	if _hp == 0.0:
		_beam.clear()
		_clear_summoned_minions()
	elif _is_phase_two():
		_phase_speed = _boss_data.phase_two_speed_multiplier
		if _emp_tint_remaining <= 0.0:
			_accent.self_modulate = _boss_data.phase_two_accent
	EventBus.boss_hp_changed.emit(_hp, _max_hp)
	if _hp == 0.0:
		EventBus.boss_defeated.emit(global_position)


func _draw() -> void:
	if _attack_state == AttackState.WARP_WARNING:
		var dy: float = _warp_target_y - global_position.y
		var pulse: float = 0.5 + 0.5 * absf(sin(_attack_remaining * TAU * 6.0))
		var col: Color = Color("#A78BFA").lerp(Color("#FFD166"), pulse * 0.45)
		col.a = 0.55 + 0.40 * pulse
		draw_line(Vector2.ZERO, Vector2(0.0, dy), Color(0.65, 0.55, 0.98, 0.40), 3.0, true)
		draw_arc(Vector2(0.0, dy), 58.0 + pulse * 10.0, 0.0, TAU, 36, col, 4.0, true)
		draw_circle(Vector2(0.0, dy), 18.0, Color(1.0, 0.85, 0.45, 0.55 * pulse))
		return
	if _attack_state != AttackState.RAIL_WARNING:
		return
	var pulse: float = 0.55 + 0.45 * absf(sin(_attack_remaining * TAU * 3.0))
	var start_x: float = -get_effective_width() * 0.48
	var end_x: float = get_viewport_rect().position.x - global_position.x
	var warning_ratio: float = 1.0 - _attack_remaining / RAIL_WARNING_SECONDS
	var line_color: Color = Color(0.38, 0.78, 1.0, pulse).lerp(Color(1.0, 0.36, 0.43, pulse), warning_ratio)
	for y: float in [-62.0, 62.0]:
		draw_line(Vector2(start_x, y), Vector2(end_x, y), line_color, 5.0, true)
