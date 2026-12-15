#include "BRDF.hlsli"
#include "FullscreenTriangleVertexShader.hlsli"
#include "BindlessResources.hlsli"

RESOURCE_INDICES(LightingResources,
	int g_sceneBuffer;
	int g_irradiance;
	int g_envMap;
	int g_brdfLUT;
	int g_colorTexture;
	int g_normalTexture;
	int g_roughnessMetalAOTexture;
	int g_depthTexture;
);

struct SceneBuffer
{
	CameraInfo camera;
};

struct SceneIrradiance
{
	SH::L2_RGB irradianceSH;
};

float4 psmain(FullscreenVertexOut pin) : SV_Target
{
	ConstantBuffer<SceneBuffer> sceneBuffer = ResourceDescriptorHeap[Resources.g_sceneBuffer];
    ConstantBuffer<SceneIrradiance> sceneIrradiance = ResourceDescriptorHeap[Resources.g_irradiance];

	Texture2D normalTexture = ResourceDescriptorHeap[Resources.g_normalTexture];
	Texture2D roughnessMetalAOTexture = ResourceDescriptorHeap[Resources.g_roughnessMetalAOTexture];
	Texture2D albedoTexture = ResourceDescriptorHeap[Resources.g_colorTexture];
	Texture2D<float> depthTexture = ResourceDescriptorHeap[Resources.g_depthTexture];
	TextureCube prefilteredEnvMap = ResourceDescriptorHeap[Resources.g_envMap];
	Texture2D brdfLUT = ResourceDescriptorHeap[Resources.g_brdfLUT];

	SamplerState samLinearWrap = SamplerDescriptorHeap[SAMPLER_LINEAR_WRAP];

	BRDFSurface surface;
	surface.albedo = albedoTexture.Sample(samLinearWrap, pin.texCoords).rgb;
	float3 rougnessMetalAO = roughnessMetalAOTexture.Sample(samLinearWrap, pin.texCoords).rgb;
	surface.roughness = rougnessMetalAO.r;
	surface.metallic = rougnessMetalAO.g;
	surface.normal = normalTexture.Sample(samLinearWrap, pin.texCoords).rgb;
	
	float4 projectedPos = float4(pin.ndc.x, pin.ndc.y, depthTexture.Sample(samLinearWrap, pin.texCoords), 1.f);
	float4 positionWorld =  mul(sceneBuffer.camera.invViewProj, projectedPos);
	positionWorld.xyz /= positionWorld.w;
	
	float3 toCamera = normalize(sceneBuffer.camera.camPos - positionWorld.xyz);
	
	float3 r = reflect(-toCamera, surface.normal);
	const int MAX_MIP_LEVEL = 5;
	float3 prefilteredSpecularColor = prefilteredEnvMap.SampleLevel(samLinearWrap, r, surface.roughness * MAX_MIP_LEVEL).xyz;
	float2 F0ScaleBias = brdfLUT.SampleLevel(samLinearWrap, float2(max(dot(surface.normal, toCamera), 0.f), surface.roughness), 0).xy;
	float3 diffuseIrradiance = SH::CalculateIrradiance(sceneIrradiance.irradianceSH, surface.normal); // Does the cosine lobe scale
	float3 envLight = EnvironmentBRDF(surface, toCamera, diffuseIrradiance, prefilteredSpecularColor, F0ScaleBias);
	
	float3 color = envLight * 0.25f;

	return float4(color, 1.f);
}
