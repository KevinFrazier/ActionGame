shader_type spatial;
render_mode blend_add, depth_draw_never;


varying vec4 color;
varying vec4 color2;
uniform float pulse_speed = 1;

#include "res://shaders/wind.gdshaderinc"

void fragment() {
  //ALBEDO = mix(color, color2, UV.y).rgb;
  float pulse = sin(TIME * pulse_speed);

	// Transparency
	//ALPHA = ALPHA * pulse;
  //EMISSION = (color2).rgb;

}

void vertex() {
    VERTEX = wind_movement(VERTEX, vec2(1.0, 1.0), 0.2, .5);
	// Called for every vertex the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
