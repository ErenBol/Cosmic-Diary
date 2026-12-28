class_name BossEnemy
extends BaseEnemy

enum AttackState { PATROL, BEAM_WARNING, BEAM_ACTIVE }

const HOLD_X: float = 1040.0
const PHASE_TWO_HEALTH_FRACTION: float = 0.5
const FIRST_ATTACK_DELAY: float = 0.55
const BEAM_WARNING_SECONDS: float = 0.85
const BEAM_ACTIVE_SECONDS: float = 0.6
const VOLLEY_WINGS: int = 2
const MAX_VOLLEY_AIM_DEGREES: float = 25.0
const EMP_TINT_SECONDS: float = 0.4

var _boss_data: BossData
var _patrol_down: bool = true
var _attack_state: AttackState = AttackState.PATROL
var _attack_remaining: float = FIRST_ATTACK_DELAY
var _beam_next: bool
var _phase_speed: float = 1.0
var _pending_emp_delay: float = 0.0
var _emp_tint_remaining: float = 0.0

@onready var _accent: Sprite2D = $Sprite2D
@onready var _beam: BossBeam = $BossBeam


func _ready() -> void:
	super._ready()
	_boss_data = enemy_data as BossData
	_accent.scale = Vector2.ONE * (_boss_data.target_width / _accent.texture.get_size().x)
	var boss_collision: CollisionShape2D = $CollisionShape2D
	var boss_hull: CircleShape2D = boss_collision.shape as CircleShape2D
	boss_hull.radius = _boss_data.target_width * 0.40
	_accent.self_modulate = Color.WHITE
	EventBus.boss_spawned.emit(_boss_data.display_name, _boss_data.max_hp)


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	if _emp_tint_remaining > 0.0:
		_emp_tint_remaining = maxf(_emp_tint_remaining - world_delta, 0.0)
		if _emp_tint_remaining == 0.0:
			_accent.self_modulate = _get_base_accent()
	if global_position.x != HOLD_X:
		global_position.x = _get_approach_x(HOLD_X, world_delta)
		return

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
	elif _attack_remaining <= 0.0:
		_beam.clear()
		_attack_state = AttackState.PATROL
		_attack_remaining = _boss_data.fire_interval + _pending_emp_delay
		_pending_emp_delay = 0.0


func _patrol(delta: float) -> void:
	var bounds: Rect2 = get_viewport_rect()
	var boss_extent: float = _boss_data.target_width * 0.5
	var top: float = bounds.position.y + HUD_MARGIN + boss_extent
	var bottom: float = bounds.end.y - BOTTOM_MARGIN - boss_extent
	var goal_y: float = bottom if _patrol_down else top
	global_position.y = move_toward(global_position.y, goal_y, _boss_data.patrol_speed * delta)
	if global_position.y == goal_y:
		_patrol_down = not _patrol_down


func _start_attack() -> void:
	if not _beam_next:
		_fire_volley()
		_beam_next = true
		_attack_remaining = _boss_data.fire_interval
		return

	var left_x: float = get_viewport_rect().position.x
	var length: float = global_position.x - _boss_data.target_width * 0.48 - left_x
	_beam.global_position = Vector2(left_x + length * 0.5, global_position.y)
	_beam.warn(length, _boss_data.beam_width)
	_attack_state = AttackState.BEAM_WARNING
	_attack_remaining = BEAM_WARNING_SECONDS
	_beam_next = false


func _fire_volley() -> void:
	if not _boss_data.can_shoot or not is_instance_valid(enemy_bullet_pool):
		return
	var muzzle: Vector2 = global_position + Vector2.LEFT * _boss_data.target_width * 0.48
	var aim_angle: float = 0.0
	if is_instance_valid(player) and not player.is_queued_for_deletion():
		var aim_limit: float = deg_to_rad(MAX_VOLLEY_AIM_DEGREES)
		var aim: Vector2 = muzzle.direction_to(player.global_position)
		aim_angle = clampf(Vector2.LEFT.angle_to(aim), -aim_limit, aim_limit)
	for index: int in range(-VOLLEY_WINGS, VOLLEY_WINGS + 1):
		var shot_angle: float = aim_angle + deg_to_rad(float(index) * _boss_data.volley_step_degrees)
		var velocity: Vector2 = Vector2.LEFT.rotated(shot_angle) * _boss_data.projectile_speed
		enemy_bullet_pool.spawn_bullet(muzzle, velocity)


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
	if _boss_data != null and _hp < _boss_data.max_hp * PHASE_TWO_HEALTH_FRACTION:
		return _boss_data.phase_two_accent
	return Color.WHITE


func _on_health_changed() -> void:
	if _hp == 0.0:
		_beam.clear()
	elif _hp < _boss_data.max_hp * PHASE_TWO_HEALTH_FRACTION:
		_phase_speed = _boss_data.phase_two_speed_multiplier
		if _emp_tint_remaining <= 0.0:
			_accent.self_modulate = _boss_data.phase_two_accent
	EventBus.boss_hp_changed.emit(_hp, _boss_data.max_hp)
	if _hp == 0.0:
		EventBus.boss_defeated.emit(global_position)
