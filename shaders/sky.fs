#pragma language glsl3

uniform mat4 invProjection;
uniform mat4 invView;
uniform sampler2D skyTex;
uniform vec3 camPos;

vec3 getRayDirection(vec2 uv)
{
    vec4 ndc = vec4(
        uv.x * 2.0 - 1.0,
        -(1.0 - uv.y * 2.0),
        1.0,
        1.0
    );

    vec4 view = invProjection * ndc;
    view /= view.w;

    vec3 dir = (invView * vec4(view.xyz, 1.0)).xyz - camPos;
    return normalize(dir);
}


const float pi = 3.14159264;
vec2 sphereToUV(vec3 p)
{
    float h = acos(p.y);
    float w = atan(p.x, p.z);

    vec2 uv;
    uv.x = w / (2.0 * pi);
    uv.y = h / pi;

    if (uv.x < 0.0)
        uv.x += 1.0;

    return uv;
}

vec4 effect(vec4 color, Image tex, vec2 texcoord, vec2 screen_coords) {
    vec3 rayDir = getRayDirection(texcoord);
    return texture(skyTex, sphereToUV(rayDir));
}
