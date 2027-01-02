class_name MeteorSpawner
extends Node2D

const METEOR_SCENE: PackedScene = preload("res://scenes/hazards/meteor.tscn")
const WARNING_DURATION: float = 0.5
const STAGGER_DELAY: float = 0.45
const TOP_ENTRY_MIN: float = 0.45
const TOP_ENTRY_MAX: float = 0.95
const RIGHT_ENTRY_MIN: float = 0.12
const RIGHT_ENTRY_MAX: float = 0.45
const WARNING_CORAL: Color = Color("#FF5C77")
const WARNING_ORANGE: Color = Color("#FF9F1C")

@export var hazards_container: Node2D
@export var level_number: int = 1:
	set(value):
		level_number = value
		if is_inside_tree():
			_configure_level()

var _spawn_timer: float = 0.0
var _stagger_timer: float = -1.0
var _warnings: Array[Dictionary] = []


func _ready() -> void:
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.boss_defeated.connect(_on_boss_defeated)
	_configure_level()


func _physics_process(delta: float) -> void:
	var world_delta: float = TimeManager.get_world_delta(delta)
	if world_delta <= 0.0:
		return
	_spawn_timer -= world_delta
	if _spawn_timer <= 0.0:
		_schedule_warning()
		_spawn_timer = _get_interval()
		var double_chance: float = 0.0
		if GameState.is_hard_mode() and level_number >= 2:
			double_chance = 0.42 if level_number >= 4 else 0.22
		elif GameState.is_easy_mode():
			double_chance = 0.12 if level_number >= 4 else 0.0
		elif level_number >= 4:
			double_chance = 0.30
		if randf() < double_chance:
			_stagger_timer = STAGGER_DELAY
	if _stagger_timer >= 0.0:
		_stagger_timer -= world_delta
		if _stagger_timer < 0.0:
			_schedule_warning()
			_stagger_timer = -1.0
	var had_warnings: bool = not _warnings.is_empty()
	var index: int = _warnings.size() - 1
	while index >= 0:
		var warning: Dictionary = _warnings[index]
		var remaining: float = float(warning["remaining"]) - world_delta
		if remaining <= 0.0:
			_spawn_meteor(warning)
			_warnings.remove_at(index)
		else:
			warning["remaining"] = remaining
			_warnings[index] = warning
		index -= 1
	if had_warnings:
		queue_redraw()


func stop_and_clear() -> void:
	set_physics_process(false)
	_warnings.clear()
	_stagger_timer = -1.0
	queue_redraw()


func reset_for_level(next_level_number: int) -> void:
	_warnings.clear()
	_stagger_timer = -1.0
	level_number = next_level_number
	_configure_level()
	queue_redraw()


func _on_level_completed(_completed_level: int) -> void:
	stop_and_clear()


func _on_boss_defeated(_world_position: Vector2) -> void:
	stop_and_clear()


func _schedule_warning() -> void:
	var viewport: Rect2 = get_viewport_rect()
	var from_top: bool = randf() < 0.5
	var entry: Vector2
	var angle: float
	if from_top:
		entry = Vector2(viewport.position.x + randf_range(viewport.size.x * TOP_ENTRY_MIN, viewport.size.x * TOP_ENTRY_MAX), viewport.position.y + 3.0)
		angle = deg_to_rad(randf_range(125.0, 155.0))
	else:
		entry = Vector2(viewport.end.x - 3.0, viewport.position.y + randf_range(viewport.size.y * RIGHT_ENTRY_MIN, viewport.size.y * RIGHT_ENTRY_MAX))
		angle = deg_to_rad(randf_range(145.0, 168.0))
	var speed: float = randf_range(330.0, 400.0)
	if level_number >= 22:
		speed = randf_range(550.0, 650.0)
	elif level_number >= 19:
		speed = randf_range(530.0, 630.0)
	elif level_number >= 16:
		speed = randf_range(510.0, 610.0)
	elif level_number >= 13:
		speed = randf_range(490.0, 585.0)
	elif level_number >= 10:
		speed = randf_range(470.0, 565.0)
	elif level_number >= 7:
		speed = randf_range(450.0, 540.0)
	elif level_number >= 4:
		speed = randf_range(420.0, 510.0)
	if GameState.is_hard_mode():
		speed *= 1.12
	elif GameState.is_easy_mode():
		speed *= 0.84
	_warnings.append({"entry": entry, "velocity": Vector2.from_angle(angle) * speed, "remaining": WARNING_DURATION, "from_top": from_top})
	queue_redraw()


func _spawn_meteor(warning: Dictionary) -> void:
	if not is_instance_valid(hazards_container):
		return
	var entry: Vector2 = warning["entry"] as Vector2
	var velocity: Vector2 = warning["velocity"] as Vector2
	var meteor: Meteor = METEOR_SCENE.instantiate() as Meteor
	var milk_block_chance: float = 0.30
	if level_number >= 22:
		milk_block_chance = 0.52
	elif level_number >= 19:
		milk_block_chance = 0.50
	elif level_number >= 16:
		milk_block_chance = 0.48
	elif level_number >= 13:
		milk_block_chance = 0.45
	elif level_number >= 10:
		milk_block_chance = 0.42
	elif level_number >= 7:
		milk_block_chance = 0.35
	var is_milk_block: bool = randf() < milk_block_chance
	hazards_container.add_child(meteor)
	meteor.global_position = entry - velocity.normalized() * 88.0
	meteor.configure(velocity, is_milk_block)


func _get_interval() -> float:
	if GameState.is_hard_mode() and level_number == 1:
		return randf_range(4.2, 5.6)
	var base_interval: float
	if level_number >= 22:
		base_interval = randf_range(1.50, 2.30)
	elif level_number >= 19:
		base_interval = randf_range(1.58, 2.40)
	elif level_number >= 16:
		base_interval = randf_range(1.65, 2.50)
	elif level_number >= 13:
		base_interval = randf_range(1.75, 2.65)
	elif level_number >= 10:
		base_interval = randf_range(1.9, 2.9)
	elif level_number >= 7:
		base_interval = randf_range(2.1, 3.2)
	elif level_number >= 4:
		base_interval = randf_range(2.4, 3.6)
	else:
		base_interval = randf_range(4.8, 6.4)
	if GameState.is_hard_mode():
		return base_interval * (0.78 if level_number >= 2 else 1.0)
	if GameState.is_easy_mode():
		return base_interval * 1.35
	return base_interval


func _configure_level() -> void:
	if GameState.is_easy_mode() and level_number <= 3:
		set_physics_process(false)
		return
	if level_number <= 1 and not GameState.is_hard_mode():
		set_physics_process(false)
		return
	_spawn_timer = _get_interval()
	set_physics_process(true)


func _draw() -> void:
	var viewport: Rect2 = get_viewport_rect()
	for warning: Dictionary in _warnings:
		var entry: Vector2 = warning["entry"] as Vector2
		var velocity: Vector2 = warning["velocity"] as Vector2
		var remaining: float = float(warning["remaining"])
		var pulse: float = 0.5 + 0.5 * sin((WARNING_DURATION - remaining) * TAU * 4.0)
		var color: Color = WARNING_CORAL.lerp(WARNING_ORANGE, pulse)
		var direction: Vector2 = velocity.normalized()
		var anchor: Vector2 = Vector2(
			clampf(entry.x, viewport.position.x + 28.0, viewport.end.x - 28.0),
			clampf(entry.y, viewport.position.y + 72.0, viewport.end.y - 28.0),
		)
		var tip: Vector2 = anchor + direction * 18.0
		var side: Vector2 = direction.orthogonal() * 9.0
		draw_line(anchor, tip, color, 4.0, true)
		draw_line(tip, tip - direction * 10.0 + side, color, 4.0, true)
		draw_line(tip, tip - direction * 10.0 - side, color, 4.0, true)
		draw_string(ThemeDB.fallback_font, anchor + Vector2(-5.0, -8.0), "!", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 22, color)
