#pragma language glsl3

varying vec3 world;

uniform sampler2D colorTex;

vec3 calcNormal(vec3 p) {
	vec3 dx = dFdx(p);
    vec3 dy = dFdy(p);
    return normalize(cross(dx, dy));
}

vec4 effect(vec4 color, Image tex, vec2 texcoord, vec2 screen_coords) {
    vec3 normal = calcNormal(world);

    return vec4(normal, 1.0);
}
