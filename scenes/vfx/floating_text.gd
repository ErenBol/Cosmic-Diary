class_name FloatingText
extends Node2D

const LIFETIME_SECONDS: float = 0.75
const RISE_SPEED: float = 46.0
const LABEL_SIZE: Vector2 = Vector2(240.0, 36.0)

var _elapsed: float = 0.0
var _label: Label


func _ready() -> void:
	_label = Label.new()
	_label.size = LABEL_SIZE
	_label.position = -LABEL_SIZE * 0.5
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 18)
	_label.add_theme_color_override("font_outline_color", Color("#16192C"))
	_label.add_theme_constant_override("outline_size", 4)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.z_index = 8
	add_child(_label)


func setup(text: String, tint: Color) -> void:
	_label.text = text
	_label.add_theme_color_override("font_color", tint)


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_elapsed += delta
	position.y -= RISE_SPEED * delta
	var fade: float = 1.0 - clampf(_elapsed / LIFETIME_SECONDS, 0.0, 1.0)
	_label.modulate.a = fade
	if _elapsed >= LIFETIME_SECONDS:
		queue_free()
