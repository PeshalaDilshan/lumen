# lumen_glass

Optional Liquid Glass rendering extension for [Lumen](https://github.com/PeshalaDilshan/lumen).

All UI components remain in `lumen_flutter`. This package provides rendering capabilities that those components can opt into through the core surface-renderer contract.

## Current implementation

- Backdrop blur and translucent tint rendering.
- Configurable blur ceiling through `LumenGlassEngine`.
- Frosted and subtle material presets.
- Explicit capability reporting; refraction, lighting, custom shaders, and advanced compositing are not implemented yet.

## Usage

```dart
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_glass/lumen_glass.dart';

final theme = LumenThemeData.light().copyWith(
  surfaceRenderer: const LumenGlassRenderer(),
);

LumenSurface(
  material: LumenGlassMaterials.frosted,
  borderRadius: BorderRadius.circular(20),
  child: const Text('Liquid Glass surface'),
);
```

The renderer is optional. Without it, Lumen surfaces use the core fallback renderer.
