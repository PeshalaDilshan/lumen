#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uHighlightStrength;
uniform float uEdgeWidth;

out vec4 fragColor;

void main() {
  vec2 size = max(uSize, vec2(1.0));
  vec2 uv = FlutterFragCoord().xy / size;

  float edgeDistance = min(
    min(uv.x, 1.0 - uv.x),
    min(uv.y, 1.0 - uv.y)
  );
  float edgeMask = 1.0 - smoothstep(0.0, max(uEdgeWidth, 0.001), edgeDistance);
  float upperLight = 1.0 - smoothstep(0.0, 0.72, uv.y);
  float alpha = edgeMask * mix(0.48, 1.0, upperLight) * uHighlightStrength;

  // Flutter runtime-effect output uses premultiplied alpha.
  fragColor = vec4(vec3(alpha), alpha);
}
