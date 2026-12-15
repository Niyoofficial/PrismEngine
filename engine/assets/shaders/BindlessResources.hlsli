#ifndef BINDLESS_HLSLI
#define BINDLESS_HLSLI

#ifdef VULKAN
    #define RESOURCE_INDICES(StructName, ...) \
            struct StructName { __VA_ARGS__ }; \
            [[vk::push_constant]] StructName Resources
#else
    #define RESOURCE_INDICES(StructName, ...) \
           struct StructName { __VA_ARGS__ }; \
           cbuffer _ResourcesCB : register(b0, space0) { StructName Resources; }
#endif

#define SAMPLER_POINT_WRAP        0
#define SAMPLER_POINT_CLAMP       1
#define SAMPLER_LINEAR_WRAP       2
#define SAMPLER_LINEAR_CLAMP      3
#define SAMPLER_ANISOTROPIC_WRAP  4
#define SAMPLER_ANISOTROPIC_CLAMP 5
#define SAMPLER_SHADOW            6

#endif
