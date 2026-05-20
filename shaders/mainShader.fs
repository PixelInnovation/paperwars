#pragma language glsl3

varying vec3 world;

uniform vec3 sunDir;

uniform sampler2D colorTex;
uniform vec3 emissiveColor;

uniform sampler2D skyTex;

uniform vec3 verts[32];
uniform vec3 tris[32];
uniform int numTris;

uniform mat4 model;

vec3 calcNormal(vec3 p) {
	vec3 dx = dFdx(p);
    vec3 dy = dFdy(p);
    return normalize(cross(dx, dy));
}

const float pi = 3.14159264;
vec2 sphereToUV(vec3 p)
{
    float h = acos(abs(p.y));
    float w = atan(p.x, p.z);

    vec2 uv;
    uv.x = w / (2.0 * pi);
    uv.y = h / pi;

    if (uv.x < 0.0)
        uv.x += 1.0;

    return uv;
}

bool rayTriangleIntersect(
    vec3 rayOrigin,
    vec3 rayDir,
    vec3 v0,
    vec3 v1,
    vec3 v2,
    out vec3 hitPos,
    out float dist
) {
    const float EPSILON = 0.000001;

    vec3 edge1 = v1 - v0;
    vec3 edge2 = v2 - v0;

    vec3 pvec = cross(rayDir, edge2);
    float det = dot(edge1, pvec);

    if (abs(det) < EPSILON)
        return false;

    float invDet = 1.0 / det;
    vec3 tvec = rayOrigin - v0;

    float u = dot(tvec, pvec) * invDet;
    if (u < 0.0 || u > 1.0)
        return false;

    vec3 qvec = cross(tvec, edge1);

    float v = dot(rayDir, qvec) * invDet;
    if (v < 0.0 || u + v > 1.0)
        return false;

    float t = dot(edge2, qvec) * invDet;
    if (t < EPSILON)
        return false;

    hitPos = rayOrigin + rayDir * t;
    dist = t;
    return true;
}

bool traceRay(vec3 origin, vec3 dir, out vec3 hitPos, out int hitI) {
    float nearest = 9999.0;
    bool hit = false;
    for (int i = 0; i < numTris; i++) {
        float dih;
        vec3 pos;

        vec3 tri = tris[i];

        vec3 v1 = (model * vec4(verts[int(tri.x - 1.0)], 1.0)).xyz;
        vec3 v2 = (model * vec4(verts[int(tri.y - 1.0)], 1.0)).xyz;
        vec3 v3 = (model * vec4(verts[int(tri.z - 1.0)], 1.0)).xyz;

        bool ah = rayTriangleIntersect(origin, dir, v1, v2, v3, pos, dih);

        if (ah) {
            hit = true;
            if (dih < nearest) {
                nearest = dih;
                hitPos = pos;
                hitI = i;
            }
        }
    }
    return hit;
}

vec3 triNormal(vec3 p1, vec3 p2, vec3 p3) {
    vec3 edge1 = p2 - p1;
    vec3 edge2 = p3 - p1;

    vec3 normal = cross(edge1, edge2);

    return normalize(normal);
}

uvec3 seed = uvec3(0);
uint hash(uint n) {
    n = (n ^ 61u) ^ (n >> 16u);
    n *= 9u;
    n = n ^ (n >> 4u);
    n *= 0x27d4eb2du;
    return n ^ (n >> 15u);
}

uint hash(uvec3 v) {
    return hash(v.x ^ hash(v.y ^ hash(v.z)));
}

float rand() {
    seed += uint(1);
    return float(hash(seed)) / 4294967295.0;
}

vec3 randDir(vec3 normal) { // cosine weighted dih
    float u1 = rand();
    float u2 = rand();

    float r = sqrt(u1);
    float theta = 2.0 * pi * u2;

    vec3 localDir = vec3(
        r * cos(theta),
        sqrt(max(0.0, 1.0 - u1)),
        r * sin(theta)
    );

    vec3 up = abs(normal.y) < 0.999 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
    vec3 tangent = normalize(cross(up, normal));
    vec3 bitangent = cross(normal, tangent);

    return normalize(
        tangent * localDir.x +
        normal  * localDir.y +
        bitangent * localDir.z
    );
}

const int maxBounces = 1;

const int samples = 256;

vec4 effect(vec4 color, Image tex, vec2 texcoord, vec2 screen_coords) {
    seed = uvec3( screen_coords.x, screen_coords.y, 1.0);

    vec3 normal = calcNormal(world);

    vec3 avgColor = vec3(0.0);

    for (int eh = 0; eh < samples; eh++) {
        vec3 rayPos = world + normal * 0.001;
        vec3 rayDir = randDir(normal);

        vec3 totalLight = emissiveColor;
        vec3 totalColor = texture(colorTex, texcoord).rgb + emissiveColor;

        vec3 n = normal;

        for (int e = 0; e < maxBounces; e++) {
            vec3 hitPos;
            int hitI;
            bool rayHit = traceRay(rayPos, rayDir, hitPos, hitI);
            if (rayHit) {
                vec3 tri = tris[hitI];
                vec3 v1 = (model * vec4(verts[int(tri.x - 1.0)], 1.0)).xyz;
                vec3 v2 = (model * vec4(verts[int(tri.y - 1.0)], 1.0)).xyz;
                vec3 v3 = (model * vec4(verts[int(tri.z - 1.0)], 1.0)).xyz;

                n = triNormal(v1,v2,v3);
                if (dot(n, rayDir) > 0.0) n *= -1.0;

                rayDir = randDir(n);
                rayPos = hitPos + n * 0.001;

                color *= 0.95;
                totalLight += emissiveColor;

            } else {
                totalLight += texture(skyTex, sphereToUV(rayDir)).rgb;
            }
        }
        avgColor += totalColor * totalLight;
    }

    return vec4(avgColor / samples, 1.0);
}
