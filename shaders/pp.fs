#pragma language glsl3

vec3 toneMap(vec3 x) { // aces
    const float a = 2.51;
    const float b = 0.03;
    const float c = 2.43;
    const float d = 0.59;
    const float e = 0.14;
    return (x * (a * x + b)) / (x * (c * x + d) + e);
}

uniform float exposure;

vec4 effect(vec4 color, Image tex, vec2 texcoord, vec2 screen_coords) {
    vec3 raw = texture(tex, texcoord).rgb;
    return vec4(toneMap(raw * exposure), texture(tex, texcoord).a);
}
