//
//  Shaders.metal
//  ShadeAndTea
//
//  Created by John Brewer on 5/23/26.
//

// File for Metal kernel and shader functions

#include <metal_stdlib>
#include <simd/simd.h>

// Including header shared between this Metal shader code and Swift/C code executing Metal API commands
#import "ShaderTypes.h"

using namespace metal;

typedef struct
{
    float3 position [[attribute(VertexAttributePosition)]];
    float3 normal   [[attribute(VertexAttributeNormal)]];
    float2 texCoord [[attribute(VertexAttributeTexcoord)]];
} Vertex;

typedef struct
{
    float4 position [[position]];
    float2 texCoord;
    float3 worldPosition;
    float3 worldNormal;
} ColorInOut;

vertex ColorInOut vertexShader(Vertex in [[stage_in]],
                               constant Uniforms & uniforms [[ buffer(BufferIndexUniforms) ]])
{
    ColorInOut out;

    float4 position = float4(in.position, 1.0);
    out.position = uniforms.projectionMatrix * uniforms.modelViewMatrix * position;
    float4 worldPosition = uniforms.modelMatrix * position;
    out.worldPosition = worldPosition.xyz / worldPosition.w;
    out.worldNormal = uniforms.normalMatrix * in.normal;

    out.texCoord = in.texCoord;

    return out;
}

fragment float4 fragmentShader(ColorInOut in [[stage_in]],
                               constant Uniforms & uniforms [[ buffer(BufferIndexUniforms) ]],
                               texture2d<float> colorMap     [[ texture(TextureIndexColor) ]])
{
    constexpr sampler colorSampler(mip_filter::linear,
                                   mag_filter::linear,
                                   min_filter::linear);

    float4 colorSample   = colorMap.sample(colorSampler, in.texCoord.xy);

    float3 lightDirection = float3(0, 0, 1); // TODO: Parameterize lighting
    float diffuseIntensity = saturate(dot(lightDirection, in.worldNormal));

    return float4(colorSample.rgb * diffuseIntensity, colorSample.a);
}

vertex ColorInOut shadowVertexShader(Vertex in [[stage_in]],
                               constant Uniforms & uniforms [[ buffer(BufferIndexUniforms) ]])
{
    ColorInOut out;

    float4 position = float4(in.position, 1.0);
    out.position = uniforms.projectionMatrix * uniforms.modelViewMatrix * position;
    float4 worldPosition = uniforms.modelMatrix * position;
    out.worldPosition = worldPosition.xyz / worldPosition.w;
    out.worldNormal = uniforms.normalMatrix * in.normal;

    out.texCoord = in.texCoord;

    return out;
}

