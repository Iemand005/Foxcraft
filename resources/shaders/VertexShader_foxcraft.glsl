#version 330 core
#extension GL_ARB_separate_shader_objects : enable

layout (location = 0) in ivec3 aPos;
layout (location = 1) in uint aNormalLayer;

layout (location = 0) out vec3 Normal;
layout (location = 1) out vec3 FragPos;
layout (location = 2) out vec2 TexCoord;

#ifdef FE_VULKAN
layout (push_constant) uniform Push {
    mat4 model;
};
layout (set = 0, binding = 0) uniform Camera {
    mat4 view;
    mat4 projection;
};
#else
uniform mat4 model;
uniform mat4 view;
uniform mat4 projection;
#endif

vec3 decodeNormal(uint idx) {
    vec3 dirs[6] = vec3[](
        vec3(1,0,0), vec3(-1,0,0),
        vec3(0,1,0), vec3(0,-1,0),
        vec3(0,0,1), vec3(0,0,-1)
    );
    return dirs[idx];
}

void main()
{
    vec3 pos = vec3(aPos);
    uint face = aNormalLayer & 0x7u;
    vec3 aNormal = decodeNormal(face);

    vec2 uv;
    if (face < 2u) uv = pos.zy;
    else if (face < 4u) uv = pos.xz;
    else uv = pos.xy;

    vec4 worldPos = model * vec4(pos, 1.0);
    gl_Position = projection * view * worldPos;

    mat3 normalMat = transpose(inverse(mat3(model)));
    Normal = normalMat * aNormal;
    FragPos = worldPos.xyz;
    TexCoord = uv;
}