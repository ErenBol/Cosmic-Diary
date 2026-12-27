extends Area2D

signal deactivated()

const EXIT_MARGIN: float = 12.0

var damage: float = 0.0
var _velocity: Vector2 = Vector2.ZERO

@onready var _collision_shape: CollisionShape2D = $CollisionShape2D
@onready var _screen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D


func _ready() -> void:
	set_physics_process(false)
	_screen_notifier.screen_exited.connect(deactivate)
	area_entered.connect(_on_area_entered)


func activate(pos: Vector2, velocity: Vector2, bullet_damage: float) -> void:
	global_position = pos
	rotation = velocity.angle()
	_velocity = velocity
	damage = bullet_damage
	_collision_shape.set_deferred("disabled", false)
	show()
	set_physics_process(true)


func deactivate() -> void:
	if not is_physics_processing():
		return
	set_physics_process(false)
	_collision_shape.set_deferred("disabled", true)
	hide()
	deactivated.emit()


func _physics_process(delta: float) -> void:
	global_position += _velocity * delta
	if not get_viewport_rect().grow(EXIT_MARGIN).has_point(global_position):
		deactivate()


func _on_area_entered(area: Area2D) -> void:
	if is_physics_processing() and area is BaseEnemy:
		var enemy: BaseEnemy = area
		enemy.take_damage(damage)
		deactivate()
