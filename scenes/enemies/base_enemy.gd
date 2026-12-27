class_name BaseEnemy
extends Area2D

const HIT_FLASH_DURATION: float = 0.08

@export var enemy_data: EnemyData

var _hp: float
var _spawn_y: float
var _elapsed: float
var _hit_flash: Tween

@onready var _visual: Polygon2D = $Polygon2D
@onready var _hitbox: CollisionPolygon2D = $CollisionPolygon2D


func _ready() -> void:
	_hp = enemy_data.max_hp
	_spawn_y = global_position.y
	_visual.scale = Vector2.ONE * enemy_data.size
	_visual.self_modulate = enemy_data.color
	_hitbox.polygon = _visual.polygon
	_hitbox.scale = _visual.scale


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	var movement_y: float = 0.0
	if enemy_data.move_pattern == EnemyData.MovePattern.SINE_WAVE:
		_elapsed += world_delta
		movement_y = sin(_elapsed * TAU * enemy_data.sine_frequency) * enemy_data.sine_amplitude
	global_position = Vector2(
		global_position.x - enemy_data.speed * world_delta,
		_spawn_y + movement_y
	)
	if global_position.x + enemy_data.size < get_viewport_rect().position.x:
		queue_free()


func get_contact_damage() -> int:
	return 0 if is_queued_for_deletion() else enemy_data.contact_damage


func take_damage(amount: float) -> void:
	if is_queued_for_deletion():
		return
	_hp -= amount
	if _hp <= 0.0:
		queue_free()
		EventBus.enemy_killed.emit(enemy_data, global_position)
		return
	if _hit_flash != null:
		_hit_flash.kill()
	_visual.self_modulate = Color.WHITE
	_hit_flash = create_tween()
	_hit_flash.tween_property(_visual, "self_modulate", enemy_data.color, HIT_FLASH_DURATION)
