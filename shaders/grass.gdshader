shader_type spatial;
render_mode cull_disabled;

uniform vec4 color : source_color;
uniform vec4 color2 : source_color;
uniform sampler2D noise;
uniform float noiseScale;

varying vec3 worldPos;

#include "res://shaders/wind.gdshaderinc"

void fragment() {
    vec3 noiseLevel = texture(noise, worldPos.xz / noiseScale).rgb;
    vec3 normal = NORMAL;
    if (!FRONT_FACING) {
        NORMAL = -normal;
    }
    ALBEDO = mix(color, color2, UV.y).rgb;
}

void vertex() {
    worldPos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    VERTEX += wind_movement(VERTEX, vec2(1.0, 1.0), 0.2, .5);
	// Called for every vertex the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
