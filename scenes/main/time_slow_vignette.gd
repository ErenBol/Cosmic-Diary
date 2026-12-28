extends ColorRect

const TRANSITION_SECONDS: float = 0.2
const SLOW_SCALE_THRESHOLD: float = 0.99

var _target_intensity: float = 0.0
var _intensity_tween: Tween

@onready var _vignette_material: ShaderMaterial = material as ShaderMaterial


func _process(_delta: float) -> void:
	var next_intensity: float = 1.0 if TimeManager.world_scale < SLOW_SCALE_THRESHOLD else 0.0
	if is_equal_approx(next_intensity, _target_intensity):
		return
	_target_intensity = next_intensity
	if _intensity_tween != null:
		_intensity_tween.kill()
	_intensity_tween = create_tween()
	_intensity_tween.tween_property(_vignette_material, "shader_parameter/intensity", _target_intensity, TRANSITION_SECONDS)
