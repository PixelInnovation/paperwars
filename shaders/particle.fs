#pragma language glsl3

varying vec3 world;

vec3 calcNormal(vec3 p) {
	vec3 dx = dFdx(p);
    vec3 dy = dFdy(p);
    return normalize(cross(dx, dy));
}

vec4 effect(vec4 color, Image tex, vec2 texcoord, vec2 screen_coords) {
    vec3 normal = calcNormal(world);
    if (length(texcoord - 0.5) > 0.5) discard;
    return vec4(vec3(1.0), 1.0);
}
