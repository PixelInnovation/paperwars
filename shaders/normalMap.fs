#pragma language glsl3

uniform vec2 res;

const float offset = 1.0;
vec4 effect(vec4 color, Image tex, vec2 texcoord, vec2 screen_coords) {
    float dx = texture(tex, texcoord + vec2(offset, 0.0) / res).r - texture(tex, texcoord + vec2(-offset, 0.0) / res).r;
    float dy = texture(tex, texcoord + vec2(0.0, offset) / res).r - texture(tex, texcoord + vec2(0.0, -offset) / res).r;
    return vec4(dx, 1.0, dy, 1.0);
}
