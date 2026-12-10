#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uHighlightStrength;
uniform float uEdgeWidth;
uniform vec2 uLightDirection;
uniform vec3 uHighlightColor;

out vec4 fragColor;

void main() {
  vec2 size = max(uSize, vec2(1.0));
  vec2 uv = FlutterFragCoord().xy / size;
  float left = uv.x;
  float right = 1.0 - uv.x;
  float top = uv.y;
  float bottom = 1.0 - uv.y;
  float edgeDistance = min(min(left, right), min(top, bottom));

  // Outward normals in Flutter's top-left-origin coordinate system.
  vec2 edgeNormal = vec2(0.0);
  if (edgeDistance == left) edgeNormal = vec2(-1.0, 0.0);
  else if (edgeDistance == right) edgeNormal = vec2(1.0, 0.0);
  else if (edgeDistance == top) edgeNormal = vec2(0.0, -1.0);
  else edgeNormal = vec2(0.0, 1.0);

  float edgeMask = 1.0 - smoothstep(
    0.0, max(uEdgeWidth, 0.001), edgeDistance
  );
  vec2 lightDirection = normalize(uLightDirection);
  float directional = max(dot(edgeNormal, lightDirection), 0.0);
  float topSheen = (1.0 - smoothstep(0.0, 0.68, uv.y)) * 0.22;
  float specular = pow(directional, 1.35);
  float alpha = clamp(
    edgeMask * (specular + topSheen) * uHighlightStrength,
    0.0,
    1.0
  );

  fragColor = vec4(uHighlightColor * alpha, alpha);
}
