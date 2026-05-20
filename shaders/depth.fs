#pragma language glsl3

varying float z;

vec4 effect(vec4 color, Image tex, vec2 texcoord, vec2 screen_coords) {
    return vec4(z, 0.0, 0.0, 1.0);
}
