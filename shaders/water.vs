#pragma language glsl3

uniform mat4 view;
uniform mat4 proj;
uniform mat4 model;

varying vec3 world;

uniform sampler2D noise;

vec4 position(mat4 transform_projection, vec4 vertex_position) {
    vec4 p = model * vertex_position;
    p.y += texture(noise, p.xz * vec2(0.01)).r * 0.7 - 0.3;
    world = p.xyz;
    // p.y += texture(noise, p.xz * vec2(0.01)).r - 0.2;
    vec4 worldPos = view * p;
    vec4 projected = proj * worldPos;
    return projected;
}
