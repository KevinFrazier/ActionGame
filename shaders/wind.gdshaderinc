uniform vec2  wind_direction = vec2(1.0, 0.4);
uniform float wind_strength  = 0.25;

uniform sampler2D noise_tex;     // e.g. FastNoiseLite baked to NoiseTexture2D
uniform float noise_scale   = 0.25;  // spatial scale of the gust texture (smaller = larger features)
uniform float noise_speed   = 1;   // scroll speed along wind
uniform float noise_power   = 1.4;   // shapes contrast (>=1). Higher = punchier gusts

uniform float sway_speed    = 2.0;   // high-frequency leaf motion

vec2 nrm(vec2 v){ return (length(v) > 1e-5) ? v/length(v) : vec2(1.0,0.0); }

float noise01(vec2 uv) {
    return clamp(texture(noise_tex, uv).r, 0.0, 1.0);
}

vec3 wind_movement(vec3 pos, vec2 direction, float strength, float tip_factor) {
    vec2 wind_dir_n = nrm(direction);

    // Scroll noise along wind to simulate passing gust cells
    vec2 flow = wind_dir_n * (TIME * noise_speed);
    vec2 uv = pos.xz * noise_scale + flow;

    float gust = pow(noise01(uv), noise_power); // contrasty 0..1
    float fast = sin(TIME * sway_speed + pos.x * 0.5 + pos.z * 0.3); // -1..1 small jitter

    // Mix a baseline with gust to avoid “dead calm” between cells
    float envelope = mix(0.3, 1.0, gust); // at least 30% of base sway
    float sway = fast * envelope;

    pos.xz += wind_dir_n * (sway * strength * tip_factor);
    return pos;
}
