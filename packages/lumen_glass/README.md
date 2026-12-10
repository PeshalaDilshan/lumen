# Lumen Glass

Optional Liquid Glass rendering capabilities for the Lumen Flutter UI library.

Lumen Glass is a rendering extension, not a second component library. All UI
components remain in lumen_flutter; this package supplies material presets,
shader assets, and the renderer that existing components can use.

## Install

    dependencies:
      lumen_flutter: ^0.1.0
      lumen_glass: ^0.1.0

During monorepo development, pubspec_overrides.yaml resolves lumen_flutter
to its sibling package. Do not publish that override as part of a release.

## Configure the renderer

    import 'package:flutter/widgets.dart';
    import 'package:lumen_flutter/lumen_flutter.dart';
    import 'package:lumen_glass/lumen_glass.dart';

    final theme = LumenThemeData.light(
      surfaceRenderer: const LumenGlassRenderer(
        refraction: LumenGlassRefraction(
          strength: 0.018,
          opticalDepth: 0.32,
        ),
        lighting: LumenGlassLighting(
          lightDirection: Offset(-0.55, -0.84),
          highlightOpacity: 0.22,
        ),
      ),
      surfaceMaterial: LumenGlassMaterial.regular.toDefinition(),
    );

## Refraction

The refraction engine uses a Flutter fragment shader as a backdrop image
filter. It samples the backdrop, bends sample coordinates toward the lens
perimeter, applies subtle optical-depth attenuation, and optionally separates
RGB channels near the rim. The shader is loaded lazily and composed with the
native blur filter. Before it is ready, or if loading fails, the renderer uses
its ordinary blur/tint surface.

Flutter's shader-backed ImageFilter is currently supported by the Impeller
renderer only. Lumen checks runtime support before creating the filter and
falls back to native BackdropFilter blur on other backends. Refraction strength
is normalized UV displacement, not a pixel measurement. Keep it subtle; values
are constrained to 0–0.08. Set strength to zero to disable refraction.

## Lighting and compositing

Directional edge lighting uses a separate fragment shader with configurable
light direction, highlight color, and rim width. Static depth shadows remain
available. Backdrop blend mode is explicit through LumenGlassCompositing,
defaulting to BlendMode.srcOver.

## Current support

- Flutter BackdropFilter blur.
- Impeller shader-backed backdrop refraction with optical depth and subtle
  chromatic separation.
- Directional shader edge highlights and static depth shadows.
- Configurable backdrop blend mode.
- Graceful fallback when shaders are unavailable, not yet loaded, or fail.

Environment-captured reflections, displacement-map authoring, and a
multi-pass compositor are not implemented yet. The renderer does not claim
those capabilities.
