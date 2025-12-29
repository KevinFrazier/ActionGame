// Port of Unity Ice Shader to Godot 4
// by NekotoArts (converted for Godot 4)
// OG Shader - https://www.youtube.com/watch?v=Gym5JWHgjkk

shader_type spatial;

// If you want alpha blending, keep blend_mix. If you want true cutout, use blend_alpha_scissor.
render_mode blend_mix, unshaded;

uniform float fresnel_power = 2.5;
uniform vec4 fresnel_color : source_color = vec4(1.0);

uniform vec4 base_color : source_color = vec4(1.0);

uniform vec2 tiling = vec2(1.0, 1.0);
uniform vec2 offset = vec2(0.0, 0.0);

uniform sampler2D ice_texture : source_color, hint_default_white;

uniform float refraction_amount = 1.0;

uniform float metallic = 0.134;
uniform float smoothness = 0.627; // Godot uses ROUGHNESS, so we convert below.
uniform float normals_strength = 0.77;

// Godot 4: declare screen texture explicitly
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

// Tiling + offset helper (wrap 0..1)
vec2 tiling_offset_uv(vec2 uv, vec2 t, vec2 o) {
	return fract(uv * t + o);
}

// Normal-map read (Godot-style)
vec3 read_normalmap(vec3 normalmap_rgb, vec3 base_normal, vec3 tangent, vec3 binormal, float strength) {
	vec3 n = normalmap_rgb * 2.0 - 1.0;
	n.z = sqrt(max(0.0, 1.0 - dot(n.xy, n.xy)));
	vec3 tbn_normal = normalize(tangent * n.x + binormal * n.y + base_normal * n.z);
	return normalize(mix(base_normal, tbn_normal, clamp(strength, 0.0, 1.0)));
}

void fragment() {
	// Fresnel
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), fresnel_power);
	vec3 fresnel_term = fresnel * fresnel_color.rgb;

	// Ice texture sample (used for color + as a packed normal-like signal, matching your original)
	vec2 ice_uv = tiling_offset_uv(UV, tiling, offset);
	vec4 ice = texture(ice_texture, ice_uv);

	// Refraction UV distortion
	// Your original logic used dot(SCREEN_UV, vec3(0.333...)) which is basically averaging components.
	// SCREEN_UV is vec2, so we do a simple average of x and y instead.
	float screen_avg = (SCREEN_UV.x + SCREEN_UV.y) * 0.5;

	// Use ice.r as the driver like your original (n_out12p0 = ice.r)
	float distort = screen_avg * ice.r;
	float distorted_avg = screen_avg + distort;

	// n_out13p0 = SCREEN_UV - distorted_avg (as a vec2)
	vec2 delta = SCREEN_UV - vec2(distorted_avg);

	// Scale by refraction amount and offset back into screen uv
	vec2 refract_uv = SCREEN_UV + delta * refraction_amount;

	// Sample screen
	vec3 screen_col = texture(screen_tex, refract_uv).rgb;

	// Combine ice + screen + base color + fresnel (matching your graph order)
	vec3 combined = (ice.rgb + screen_col);
	vec3 albedo_out = base_color.rgb * combined + fresnel_term;

	ALBEDO = albedo_out;
	ALPHA = base_color.a;

	METALLIC = metallic;

	// Godot uses ROUGHNESS (0 = smooth, 1 = rough). Your param is "Smoothness".
	ROUGHNESS = 1.0 - clamp(smoothness, 0.0, 1.0);

	// Normal from ice texture RGB (same assumption as your original graph)
	NORMAL = read_normalmap(ice.rgb, NORMAL, TANGENT, BINORMAL, normals_strength);
}
