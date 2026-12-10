# Lumen Glass

Optional Liquid Glass rendering capabilities for the Lumen Flutter UI library.

Lumen Glass is a rendering extension, not a second component library. All UI
components remain in `lumen_flutter`; this package supplies material presets
and a renderer that existing components can use.

## Install

```yaml
dependencies:
  lumen_flutter: ^0.1.0
  lumen_glass: ^0.1.0
```

During monorepo development, `pubspec_overrides.yaml` resolves
`lumen_flutter` to its sibling package. Do not publish that override as part
of a package release.

## Configure the renderer

```dart
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_glass/lumen_glass.dart';

final theme = LumenThemeData.light(
  surfaceRenderer: const LumenGlassRenderer(),
  surfaceMaterial: LumenGlassMaterial.regular.toDefinition(),
);
```

## Apply a glass material to existing components

```dart
LumenApp(
  theme: theme,
  home: LumenCard(
    material: LumenGlassMaterial.frosted.toDefinition(),
    child: const Text('A glass card'),
  ),
);
```

The theme-level `surfaceMaterial` applies the material to supported Lumen
surfaces globally, including cards, buttons, navigation menus, and shared
overlay surfaces (dialogs, sheets, popovers, and menu panels). A component's
explicit `material` property overrides the theme default.

## Current rendering support

- Flutter `BackdropFilter` blur.
- Configurable tint, opacity, radius, and border.
- Static edge highlight and depth shadow configuration.
- Blur remains static and is not coupled to reduced-motion preferences.

Shader-based refraction, dynamic environment lighting, and advanced
compositing are not implemented yet and are not advertised as supported
capabilities. The renderer falls back to ordinary core surface rendering when
no extension renderer is configured.
