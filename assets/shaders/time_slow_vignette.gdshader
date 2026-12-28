shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint_color : source_color = vec4(0.376, 0.647, 0.980, 1.0);

void fragment() {
    vec2 centered = UV - vec2(0.5);
    float dist = length(centered * vec2(1.15, 1.0));
    float vignette = smoothstep(0.32, 0.78, dist);
    COLOR = vec4(tint_color.rgb, vignette * intensity * 0.48);
}
