class_name HyperBeam
extends Node2D

const DURATION: float = 2.4
const HALF_HEIGHT: float = 40.0
const TICK_INTERVAL: float = 0.16
const TICK_DAMAGE: float = 3.2
const OUTER_COLOR: Color = Color("#FF5C77")
const MID_COLOR: Color = Color("#FFD166")
const CORE_COLOR: Color = Color("#FFF7E8")

var player: Player

var _remaining: float = DURATION
var _elapsed: float = 0.0
var _tick_timer: float = 0.0
var _beam_length: float = 1200.0


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	if not is_instance_valid(player) or player.is_queued_for_deletion():
		queue_free()
		return
	global_position = player.get_muzzle_global_position()
	_beam_length = maxf(get_viewport_rect().end.x - global_position.x + 80.0, 200.0)
	_elapsed += world_delta
	_remaining -= world_delta
	if _remaining <= 0.0:
		queue_free()
		return
	_tick_timer -= world_delta
	if _tick_timer <= 0.0:
		_tick_timer = TICK_INTERVAL
		_damage_targets_in_beam()
	queue_redraw()


func _damage_targets_in_beam() -> void:
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		if node is BaseEnemy and is_instance_valid(node) and not node.is_queued_for_deletion():
			var enemy: BaseEnemy = node as BaseEnemy
			var pad: float = enemy.get_effective_width() * 0.42 if enemy.enemy_data != null else 28.0
			if enemy.global_position.x >= global_position.x - 20.0 and absf(enemy.global_position.y - global_position.y) <= HALF_HEIGHT + pad:
				enemy.take_damage(TICK_DAMAGE)
	for node: Node in get_tree().get_nodes_in_group(&"mines"):
		if node is MilkMine and is_instance_valid(node) and not node.is_queued_for_deletion():
			var mine: MilkMine = node as MilkMine
			if mine.global_position.x >= global_position.x - 20.0 and absf(mine.global_position.y - global_position.y) <= HALF_HEIGHT + 22.0:
				mine.take_damage(TICK_DAMAGE)
	for node: Node in get_tree().get_nodes_in_group(&"meteors"):
		if node is Meteor and is_instance_valid(node) and not node.is_queued_for_deletion():
			var meteor: Meteor = node as Meteor
			if meteor.global_position.x >= global_position.x - 20.0 and absf(meteor.global_position.y - global_position.y) <= HALF_HEIGHT + 34.0:
				meteor.take_damage(TICK_DAMAGE)


func _draw() -> void:
	var fade: float = clampf(_remaining / 0.35, 0.0, 1.0)
	var pulse: float = 0.86 + 0.14 * sin(_elapsed * 38.0)
	var outer_h: float = HALF_HEIGHT * 2.0 * pulse
	var mid_h: float = HALF_HEIGHT * 1.15 * pulse
	var core_h: float = HALF_HEIGHT * 0.48 * pulse

	var c_outer: Color = OUTER_COLOR
	c_outer.a = 0.42 * fade
	var c_mid: Color = MID_COLOR
	c_mid.a = 0.85 * fade
	var c_core: Color = CORE_COLOR
	c_core.a = 0.96 * fade

	draw_rect(Rect2(0.0, -outer_h * 0.5, _beam_length, outer_h), c_outer)
	draw_rect(Rect2(0.0, -mid_h * 0.5, _beam_length, mid_h), c_mid)
	draw_rect(Rect2(0.0, -core_h * 0.5, _beam_length, core_h), c_core)
	draw_circle(Vector2.ZERO, outer_h * 0.52, c_mid)
	draw_circle(Vector2.ZERO, core_h * 0.72, c_core)
