#include <metal_stdlib>
using namespace metal;

// Vertex: outputs a big triangle covering the screen; we'll derive UV from SV_Position
struct VOut {
    float4 position [[position]];
    float2 uv;
};

vertex VOut passthroughVertex(uint vid [[vertex_id]]) {
    float2 pos;
    // Big triangle technique: 3 vertices forming a full-screen cover
    if (vid == 0)      pos = float2(-1.0, -1.0);
    else if (vid == 1) pos = float2( 3.0, -1.0);
    else               pos = float2(-1.0,  3.0);

    VOut out;
    out.position = float4(pos, 0.0, 1.0);
    // Map from NDC to [0,1] UV
    out.uv = pos * 0.5 + 0.5;
    return out;
}

fragment float4 glassFragment(VOut in [[stage_in]],
                              constant float &time [[buffer(0)]],
                              texture2d<float> noiseTexture [[texture(1)]]) {
    constexpr sampler s(address::repeat, filter::linear);

    // Flowing noise
    float2 flow = float2(time * 0.08, time * 0.05);
    float n = noiseTexture.sample(s, in.uv + flow).r;

    // Edge shaping (stronger refraction at bottom, fading up)
    float edge = smoothstep(1.0, 0.0, in.uv.y); // 1 at bottom -> 0 at top
    float strength = 0.018 * edge;

    // Distorted coordinates
    float2 offset = (n - 0.5) * strength;
    float2 uv = in.uv + offset;

    // Chromatic aberration (very subtle)
    float2 ra = uv + float2( 0.0016, 0.0);
    float2 ga = uv;
    float2 ba = uv + float2(-0.0016, 0.0);

    // Since we don't have the background as a texture here, we render a soft
    // energy pattern to simulate refracted light (additive sparkle).
    float vignette = smoothstep(1.1, 0.2, distance(in.uv, float2(0.5)));
    float spark = n * 0.10 * edge * vignette;

    float3 col = float3(spark + 0.02 * edge); // mostly dark, tiny refraction sheen
    // Slight RGB shift for fringe
    col.r += spark * 0.6;
    col.g += spark * 0.5;
    col.b += spark * 0.7;

    return float4(col, 0.85); // alpha keeps it dark
}