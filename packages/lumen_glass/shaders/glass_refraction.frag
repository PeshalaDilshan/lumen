#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform sampler2D uTexture;
uniform float uStrength;
uniform float uOpticalDepth;
uniform float uChromaticAberration;

out vec4 fragColor;

void main() {
  vec2 size = max(uSize, vec2(1.0));
  vec2 uv = FlutterFragCoord().xy / size;
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif

  vec2 centered = (uv - vec2(0.5)) * 2.0;
  float radialDistance = length(centered);
  vec2 radialDirection = centered / max(radialDistance, 0.0001);

  float rim = smoothstep(0.18, 0.96, radialDistance);
  float lensProfile = 0.35 + 0.65 * rim;
  vec2 displacement = radialDirection * uStrength * lensProfile;
  vec2 sampleUv = clamp(uv - displacement, vec2(0.0), vec2(1.0));

  float chroma = uChromaticAberration * rim;
  float red = texture(
    uTexture,
    clamp(sampleUv + radialDirection * chroma, vec2(0.0), vec2(1.0))
  ).r;
  vec4 centerSample = texture(uTexture, sampleUv);
  float blue = texture(
    uTexture,
    clamp(sampleUv - radialDirection * chroma, vec2(0.0), vec2(1.0))
  ).b;

  float transmission = 1.0 - (uOpticalDepth * 0.08 * lensProfile);
  vec3 refracted = vec3(red, centerSample.g, blue) * transmission;
  fragColor = vec4(refracted, centerSample.a);
}
