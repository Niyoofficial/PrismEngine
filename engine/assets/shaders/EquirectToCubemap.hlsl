#include "BindlessResources.hlsli"

#define CUBEMAP_RESOLUTION 2048

RESOURCE_INDICES(EquirectResources,
	int g_environment;
	int g_skybox;
);

static const float PI = 3.14159265359f;
static const float TwoPI = 2 * PI;

[numthreads(32, 32, 1)]
void main(int3 groupThreadID : SV_GroupThreadID,
		  int3 dispatchThreadID : SV_DispatchThreadID)
{
	Texture2D environment = ResourceDescriptorHeap[Resources.g_environment];
	RWTexture2DArray<float4> skybox = ResourceDescriptorHeap[Resources.g_skybox];
	
	float x = ((float)dispatchThreadID.x / (CUBEMAP_RESOLUTION - 1.f)) * 2.f - 1.f;
	float y = ((float)dispatchThreadID.y / (CUBEMAP_RESOLUTION - 1.f)) * 2.f - 1.f;

	float3 direction;
	if (dispatchThreadID.z == 0)
		direction = normalize(float3(1.f, -y, -x));
	else if (dispatchThreadID.z == 1)
		direction = normalize(float3(-1.f, -y, x));
	else if (dispatchThreadID.z == 2)
		direction = normalize(float3(x, 1.f, y));
	else if (dispatchThreadID.z == 3)
		direction = normalize(float3(x, -1.f, -y));
	else if (dispatchThreadID.z == 4)
		direction = normalize(float3(x, -y, 1.f));
	else if (dispatchThreadID.z == 5)
		direction = normalize(float3(-x, -y, -1.f));
	
    float phi = atan2(direction.z, direction.x);
    float theta = -asin(direction.y); // Inverted because in DirectX UV(0, 0) is in the _top_ left
    float2 uv = float2(phi / TwoPI, theta / PI) + 0.5f;

    SamplerState samLinearClamp = SamplerDescriptorHeap[SAMPLER_LINEAR_CLAMP];

    skybox[dispatchThreadID] = clamp(environment.SampleLevel(samLinearClamp, uv, 0), 0, 1);
}
