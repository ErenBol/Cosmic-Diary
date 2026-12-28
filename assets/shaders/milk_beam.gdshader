shader_type canvas_item;

uniform vec4 core_color : source_color = vec4(1.0, 0.992, 0.961, 1.0);
uniform vec4 edge_color : source_color = vec4(1.0, 0.361, 0.467, 1.0);
uniform float scroll_speed : hint_range(0.0, 10.0) = 4.0;
uniform float pulse_intensity : hint_range(0.0, 0.5) = 0.12;

void fragment() {
    float dist = abs(UV.y - 0.5) * 2.0;
    float wave = sin(UV.x * 24.0 + TIME * scroll_speed * 6.0) * pulse_intensity;
    float core_mask = smoothstep(0.55 + wave, 0.2, dist);
    float edge_mask = smoothstep(1.0, 0.7, dist);
    vec3 col = mix(edge_color.rgb, core_color.rgb, core_mask);
    COLOR = vec4(col, edge_mask * COLOR.a);
}
