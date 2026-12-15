#pragma once

#include "RenderAPI/D3D12/D3D12Base.h"
#include "Prism/Render/Shader.h"
#include <dxc/dxcapi.h>
#include <d3d12shader.h>

#include "Prism/Render/ShaderCompiler.h"

namespace Prism::Render::D3D12
{
class D3D12Shader;

struct D3D12ShaderCompilerOutput
{
	ComPtr<IDxcBlob> bytecode;
	ComPtr<ID3D12ShaderReflection> reflection;
	ShaderResourceIndexLayout resourceIndices;
};

class D3D12ShaderCompiler : public ShaderCompiler
{
public:
	D3D12ShaderCompiler();

	const D3D12ShaderCompilerOutput& GetOrCreateShader(const ShaderDesc& desc);

	virtual void CompileShader(const ShaderDesc& desc) override;
	virtual uint64_t GetShaderCodeHash(const ShaderDesc& desc) override;

	virtual void RecompileCachedShaders() override;

private:
	std::wstring GetStringForShader(ShaderType shaderType) const;
	std::wstring GetTargetStringForShader(ShaderType shaderType, int32_t major, int32_t minor) const;

	void RemoveShaderCache(uint64_t shaderHash);

	static ShaderResourceIndexLayout BuildResourceIndexLayout(ID3D12ShaderReflection* reflection);

private:
	ComPtr<IDxcUtils> m_dxcUtils;
	ComPtr<IDxcCompiler3> m_dxcCompiler;
	ComPtr<IDxcIncludeHandler> m_dxcIncludeHandler;

	struct CompiledShaderBackend
	{
		uint64_t hash;
		D3D12ShaderCompilerOutput output;
	};

	std::unordered_map<ShaderDesc, CompiledShaderBackend> m_shaderCache;
};
}
