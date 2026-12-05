extends CanvasLayer
class_name PostProcessLayer

var _rect: ColorRect
var _mat: ShaderMaterial

const SHADER_CODE := """
shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform float cas_sharpness : hint_range(0.0, 1.0) = 0.58;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.36;
uniform float color_grade : hint_range(0.0, 1.0) = 0.45;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;

	vec3 c = texture(SCREEN_TEXTURE, uv).rgb;
	vec3 n = texture(SCREEN_TEXTURE, uv + vec2(0.0, -px.y)).rgb;
	vec3 s = texture(SCREEN_TEXTURE, uv + vec2(0.0, px.y)).rgb;
	vec3 e = texture(SCREEN_TEXTURE, uv + vec2(px.x, 0.0)).rgb;
	vec3 w = texture(SCREEN_TEXTURE, uv + vec2(-px.x, 0.0)).rgb;

	// AMD FSR CAS-style Contrast Adaptive Sharpening
	vec3 mn = min(c, min(min(n, s), min(e, w)));
	vec3 mx = max(c, max(max(n, s), max(e, w)));
	vec3 amp = clamp(min(mn, 1.0 - mx) / max(mx, vec3(0.0001)), 0.0, 1.0);
	amp = sqrt(amp);
	float peak = -1.0 / mix(8.0, 5.0, cas_sharpness);
	vec3 weight = amp * peak;
	vec3 sharpened = clamp((c + (n + s + e + w) * weight) / (1.0 + 4.0 * weight), 0.0, 1.0);

	// Cinematic Color Grading (cool industrial shadows + warm neon highlights)
	vec3 graded = mix(c, sharpened, step(0.01, cas_sharpness));
	float luma = dot(graded, vec3(0.299, 0.587, 0.114));
	vec3 shadow_tint = vec3(0.88, 0.96, 1.08);
	vec3 highlight_tint = vec3(1.06, 1.01, 0.95);
	vec3 split_tone = mix(graded * shadow_tint, graded * highlight_tint, smoothstep(0.18, 0.78, luma));
	// S-curve contrast
	vec3 s_curve = split_tone * split_tone * (3.0 - 2.0 * split_tone);
	graded = mix(graded, mix(split_tone, s_curve, 0.28), color_grade);

	// Subtle Cinematic Vignette
	vec2 centered = uv - vec2(0.5);
	float dist = dot(centered, centered);
	float vig = 1.0 - dist * vignette_strength * 1.65;
	graded *= clamp(vig, 0.35, 1.0);

	COLOR = vec4(graded, 1.0);
}
"""

func _ready() -> void:
	layer = 5
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var shader := Shader.new()
	shader.code = SHADER_CODE
	_mat = ShaderMaterial.new()
	_mat.shader = shader
	_rect.material = _mat
	add_child(_rect)

func set_ultra_mode(enabled: bool) -> void:
	visible = enabled
	if _mat != null:
		_mat.set_shader_parameter("cas_sharpness", 0.58 if enabled else 0.0)
		_mat.set_shader_parameter("vignette_strength", 0.36 if enabled else 0.0)
		_mat.set_shader_parameter("color_grade", 0.45 if enabled else 0.0)
