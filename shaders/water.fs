#pragma language glsl3

varying vec3 world;

uniform vec3 camPos;
uniform sampler2D skyTex;

uniform sampler2D depthBuffer;
uniform sampler2D colorBuffer;
uniform mat4 view;
uniform mat4 proj;

uniform sampler2D normalMap;

uniform vec2 trail[16];
const float trailWidthStart = 0.5;
const float trailWidthEnd = 1.6;

vec3 calcNormal(vec3 p) {
	vec3 dx = dFdx(p);
    vec3 dy = dFdy(p);
    return normalize(cross(dx, dy));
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

vec3 project(vec3 pos) {
    vec4 p = proj * view * vec4(pos,1.0);
    return p.xyz / p.w;
}

uniform vec2 screenSize;

const int maxSteps = 160;
const float stepSize = 0.05;
const float expectedDepth = 0.05;

const float normalWeight = 5.5;

uniform sampler2D normalBuffer;

float traceDist = 0.0;
vec4 trace(vec3 origin, vec3 rayDir, vec3 screenRay) {
    vec3 rayPos = origin;

    traceDist = 0.0;
    for (int i = 0; i < maxSteps; i++) {
        rayPos += rayDir * stepSize;
        traceDist += stepSize;
        vec3 projected = project(rayPos);

        float z = -(view * vec4(rayPos,1.0)).z;

        if (projected.z < 0.0) break;
        if (projected.x > 1.0 || projected.x < -1.0) break;
        if (projected.y > 1.0 || projected.y < -1.0) break;

        float diff = z - texture(depthBuffer, projected.xy * 0.5 + 0.5).r;
        if (diff > 0.0 && diff < expectedDepth + (1.0 - abs(dot(screenRay, texture(normalBuffer, projected.xy * 0.5 + 0.5).rgb))) * normalWeight * expectedDepth) return vec4(texture(colorBuffer, projected.xy * 0.5 + 0.5).rgb, 1.0);
    }

    return vec4(0.0);
    // return texture(skyTex, sphereToUV(rayDir)).rgb;
}

vec2 distanceToLine( vec2 pos)
{
    float minDist = 1e20;
    float along = 0.0;
    float totalLength = 0.0;
    float totalSoFar = 0.0;

    for (int i = 0; i < 15; ++i)
        totalLength += length(trail[i + 1] - trail[i]);

    for (int i = 0; i < 15; ++i)
    {
        vec2 a = trail[i];
        vec2 b = trail[i + 1];
        vec2 ab = b - a;
        float ab2 = dot(ab, ab);

        if (ab2 > 0.0)
        {
            float t = clamp(dot(pos - a, ab) / ab2, 0.0, 1.0);
            vec2 p = a + ab * t;
            float d = length(pos - p);

            if (d < minDist)
            {
                minDist = d;
                along = totalSoFar + length(ab) * t;
            }

            totalSoFar += length(ab);
        }
    }

    return vec2(minDist, along / max(totalLength, 1e-6));
}

float getTrail(vec2 pos) {
    vec2 p = distanceToLine(pos);
    if (p.x < mix(trailWidthEnd, trailWidthStart, p.y) && p.y > 0.001 && p.y < 0.999) {
        return p.y * pow(1.0 - p.x / mix(trailWidthEnd, trailWidthStart, p.y), 0.7);
    }
    return 0.0;
}

uniform sampler2D noise;

const float absorption = 3.0;

vec4 effect(vec4 color, Image tex, vec2 texcoord, vec2 screen_coords) {
    if (-(view * vec4(world,1.0)).z > texture(depthBuffer, screen_coords / screenSize).r) return vec4(0.0);

    vec3 world2 = world;
    // world2 = world + vec3(0.0, texture(noise, world.xz * vec2(0.01)).r, 0.0);

    // vec3 normal = calcNormal(world2);
    // vec3 normal = normalize(vec3(sin(world.x * 3.0) * 0.1, 1.0, 0.0) );
    // vec3 normal = normalize( texture(normalMap, world.xz * vec2(0.1)).rgb * vec3(1.0, 1.0, 1.0) );
    vec3 normal = normalize(
        texture(normalMap, world.xz * vec2(0.01)).rgb * vec3(2.0, 1.0, 2.0) +
        // calcNormal(world2)
        texture(normalMap, world.xz * vec2(0.05)).rgb * vec3(0.9, 1.0, 0.9)
    );

    vec3 rayDir = normalize(world2 - camPos);
    vec3 reflectDir = reflect(rayDir, normal);

    // vec3 reflectCol = texture(skyTex, sphereToUV(reflectDir)).rgb;
    vec4 reflected = trace(world2, reflectDir, rayDir);
    vec3 reflectCol = mix(texture(skyTex, sphereToUV(reflectDir)).rgb, reflected.rgb, reflected.a);
    // vec3 refractCol = mix(texture(colorBuffer, screen_coords / screenSize).rgb , vec3(0.0, 0.3, 0.6), texture(depthBuffer, screen_coords / screenSize).r);
    vec4 refracted = trace(world2, refract(rayDir, normal, 0.75), rayDir);
    vec3 refractCol = mix(vec3(0.0, 0.15, 0.25), refracted.rgb, refracted.a / (1.0 + traceDist * absorption));

    float cosTheta = max(dot(-rayDir, normal), 0.0);
    float F0 = 0.02;
    float reflectChance = F0 + (1.0 - F0) * pow(1.0 - cosTheta, 5.0);

    float trail = getTrail(world.xz);
    trail = clamp(trail - texture(noise, world.xz * 0.1).r * 0.5, 0.0, 1.0);

    return vec4(mix(
        mix(refractCol, reflectCol, reflectChance),
        vec3(1.0),
        trail
    ), 1.0);
}
