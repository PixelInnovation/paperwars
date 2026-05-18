#pragma language glsl3

uniform mat4 view;
uniform mat4 proj;
uniform mat4 model;

varying vec3 world;

vec4 position(mat4 transform_projection, vec4 vertex_position) {
    vec4 p = model * vertex_position;
    world = p.xyz;
    vec4 worldPos = view * p;
    vec4 projected = proj * worldPos;
    return projected;
}
