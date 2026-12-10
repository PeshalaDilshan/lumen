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
to its sibling package. Do not publish that override as part of a package release.

## Configure the renderer

    import 'package:lumen_flutter/lumen_flutter.dart';
    import 'package:lumen_glass/lumen_glass.dart';

    final theme = LumenThemeData.light(
      surfaceRenderer: const LumenGlassRenderer(),
      surfaceMaterial: LumenGlassMaterial.regular.toDefinition(),
    );

## Apply a glass material to existing components

    LumenApp(
      theme: theme,
      home: LumenCard(
        material: LumenGlassMaterial.frosted.toDefinition(),
        child: const Text('A glass card'),
      ),
    );

The theme-level surfaceMaterial applies the material to supported Lumen
surfaces globally, including cards, buttons, navigation menus, and shared
overlay surfaces (dialogs, sheets, popovers, and menu panels). A component's
explicit material property overrides the theme default.

## Shader pipeline

Flutter fragment shaders are declared as package assets and compiled by the
Flutter build pipeline. LumenGlassShaderLibrary loads programs lazily and
shares in-flight loads through a process-wide cache. Failed loads are evicted
from the cache so they can be retried.

The bundled edge-highlight shader is applied only after it loads successfully.
Until then (or if shader loading fails), the renderer continues with its
BackdropFilter, tint, border, and shadow path. The renderer reports shader
support only after the edge-highlight program has loaded successfully.

    final shaderLibrary = const LumenGlassShaderLibrary();
    final program = await shaderLibrary.loadEdgeHighlight();
    final shaderReady = shaderLibrary.isLoaded(
      LumenGlassShaderLibrary.edgeHighlightAssetPath,
    );

## Current rendering support

- Flutter BackdropFilter blur.
- Configurable tint, opacity, radius, and border.
- Shader-driven edge illumination, loaded asynchronously with a fallback.
- Static depth shadows.
- Blur remains static and is not coupled to reduced-motion preferences.

Shader-based refraction, displacement maps, environment reflections, and
advanced multi-layer compositing are not implemented yet and are not advertised
as supported capabilities. Shader availability is determined by successful
program loading, not by speculative GPU model detection.
