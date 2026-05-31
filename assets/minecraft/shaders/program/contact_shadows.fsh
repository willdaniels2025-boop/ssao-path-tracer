#version 330

uniform sampler2D DiffuseSampler;
uniform sampler2D DiffuseDepthSampler;
uniform sampler2D NormalSampler;
uniform sampler2D FrameSampler;
uniform sampler2D NoiseSampler;

uniform vec2 InSize;
uniform float Time;

in vec2 texCoord;
flat in mat4 viewProj;
flat in mat4 invViewProj;
flat in float time;

out vec4 fragColor;

vec3 getPosition(vec2 uv, float z) {
    vec4 position_s = vec4(uv, z, 1.0) * 2.0 - 1.0;
    vec4 position_v = invViewProj * position_s;
    return position_v.xyz / position_v.w;
}

void main() {
    float depth = texture(DiffuseDepthSampler, texCoord).r;

    if (depth == 1.0) {
        fragColor = vec4(1.0);
        return;
    }

    vec3 position = getPosition(texCoord, depth);

    float shadow = 1.0;

    vec2 dirs[8] = vec2[](
        vec2( 1.0,  0.0),
        vec2(-1.0,  0.0),
        vec2( 0.0,  1.0),
        vec2( 0.0, -1.0),
        vec2( 1.0,  1.0),
        vec2(-1.0,  1.0),
        vec2( 1.0, -1.0),
        vec2(-1.0, -1.0)
    );

    for (int d = 0; d < 8; d++) {
        vec2 dir = normalize(dirs[d]);

        for (int i = 1; i <= 64; i++) {
            vec2 uv =
                texCoord +
                dir *
                float(i) /
                InSize *
                3.0;

            if (
                uv.x < 0.0 ||
                uv.x > 1.0 ||
                uv.y < 0.0 ||
                uv.y > 1.0
            ) continue;

            float sampleDepth =
                texture(
                    DiffuseDepthSampler,
                    uv
                ).r;

            if (sampleDepth == 1.0)
                continue;

            vec3 samplePos =
                getPosition(
                    uv,
                    sampleDepth
                );

            float dz =
                position.z -
                samplePos.z;

            if (dz > 0.05) {
                float strength =
                    smoothstep(
                        0.05,
                        1.0,
                        dz
                    );

                shadow -=
                    strength *
                    0.015;
            }
        }
    }

    shadow =
        clamp(
            shadow,
            0.0,
            1.0
        );

    fragColor =
        vec4(
            vec3(shadow),
            1.0
        );
}