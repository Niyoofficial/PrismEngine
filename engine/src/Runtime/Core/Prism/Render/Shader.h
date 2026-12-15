#pragma once

#include "yaml-cpp/yaml.h"

namespace Prism::Render
{
enum class ShaderType : uint8_t
{
	VertexShader,
	PixelShader,
	DomainShader,
	HullShader,
	GeometryShader,
	MeshShader,
	AmplificationShader,
	ComputeShader,

	VS = VertexShader,
	PS = PixelShader,
	DS = DomainShader,
	HS = HullShader,
	GS = GeometryShader,
	MS = MeshShader,
	AS = AmplificationShader,
	CS = ComputeShader
};

struct ShaderDesc
{
	bool IsValid() const;
	bool operator==(const ShaderDesc& other) const;

	std::fs::path filepath;
	std::wstring entryName;
	ShaderType shaderType;
};

struct ShaderResourceIndex
{
	std::wstring name;

	uint32_t byteOffset = 0;
};

struct ShaderResourceIndexLayout
{
	uint32_t byteOffset = 0;

	uint32_t byteSize = 0;

	std::vector<ShaderResourceIndex> members;

	bool IsEmpty() const { return members.empty(); }
};

YAML::Emitter& operator<<(YAML::Emitter& out, const ShaderDesc& shaderCreateInfo);
}

template<>
struct std::hash<Prism::Render::ShaderDesc>
{
	size_t operator()(const Prism::Render::ShaderDesc& shaderCreateInfo) const noexcept
	{
		return
			std::hash<std::fs::path>()(shaderCreateInfo.filepath) ^
			std::hash<std::wstring>()(shaderCreateInfo.entryName) ^
			std::hash<Prism::Render::ShaderType>()(shaderCreateInfo.shaderType);
	}
};
