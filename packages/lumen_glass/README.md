# Lumen Glass

Lumen Glass is the optional, Apple Liquid Glass-inspired rendering extension
for the Lumen Flutter design system. It provides adaptive Regular and Clear
glass profiles, geometric refraction, environment-aware color response,
geometry-derived highlights, shadows, backdrop composition and a non-GPU
fallback.

It is an independent Lumen integration. The rendering engine is vendored in
this repository and accessed through a private adapter; application code uses
Lumen-owned APIs. Lumen is not affiliated with or endorsed by Apple.

## Design principles

Lumen Glass follows the broad design principles described in Apple's
[Liquid Glass design session](https://developer.apple.com/videos/play/wwdc2025/219/)
and [Materials guidance](https://developer.apple.com/design/human-interface-guidelines/materials):

- Treat glass as a distinct functional layer for navigation, controls and
  floating interface chrome. Keep ordinary content surfaces in the content
  layer.
- Prefer **Regular** for adaptive everyday use. Its appearance responds to
  light or dark context and helps preserve legibility over changing content.
- Use **Clear** selectively over media-rich content. It remains more
  transparent and needs deliberate foreground contrast and a dimming treatment
  behind the glass.
- Do not mix Regular and Clear in one `LumenGlassLayer`.
- Avoid stacking separate glass surfaces. Use a shared layer for sibling
  controls that occupy the same visual plane.
- Apply tint selectively to primary actions rather than tinting every control.
- Use restrained touch-responsive motion only on interactive glass controls;
  static glass should not track pointer movement.

These are design recommendations, not platform-specific behavior guarantees.
The exact result varies with the rendering backend and device.

## Install and configure

```yaml
dependencies:
  lumen_flutter: ^0.1.0
  lumen_glass: ^0.1.0
```

Configure the renderer without assigning glass globally to every component:

```dart
final theme = LumenThemeData.light(
  surfaceRenderer: const LumenGlassRenderer(),
);
```

Apply glass only to the controls and navigation surfaces that need it:

```dart
LumenGlassLayer(
  settings: const LumenGlassSettings(),
  child: LumenNavigationMenu(
    material: LumenGlassMaterial.regular.toDefinition(),
    items: const [
      LumenNavigationMenuItem(label: Text('Home'), selected: true),
      LumenNavigationMenuItem(label: Text('Library')),
      LumenNavigationMenuItem(label: Text('Search')),
    ],
  ),
)
```

Use `LumenGlassMaterial.tinted` sparingly for a primary action that needs
emphasis. Use `LumenGlassMaterial.frosted` for a more diffused Regular surface. Wrap
interactive glass controls in `LumenGlassInteraction` for subtle touch-driven
stretch; it automatically disables when reduced motion is requested.
Custom materials can set tint, blur, radius, border, clipping and shadows.
The GPU geometry model uses continuous superellipse corners; use uniform
circular radii such as `BorderRadius.circular(24)` for predictable geometry.

## Regular and Clear

Regular is the default profile:

```dart
const LumenGlassSettings(
  variant: LumenGlassVariant.regular,
)
```

Clear is an explicit choice for media-rich backgrounds:

```dart
LumenGlassLayer(
  settings: const LumenGlassSettings(
    variant: LumenGlassVariant.clear,
  ),
  child: LumenButton(
    onPressed: onPlay,
    material: LumenGlassMaterial.clear.toDefinition(),
    child: const Text('Play'),
  ),
)
```

Clear does not automatically dim the content behind it. For bright media,
place `LumenGlassDimming` between the media and the glass controls in the same
`Stack`. Its default 35% black veil follows Apple's guidance as a starting
point; tune it for the actual content and verify foreground contrast. Do not
use Clear as a general-purpose card material.

A shared layer has one optical profile. Keep all its shapes on the same variant;
place Regular and Clear compositions in separate layers.

## Accessibility

- High-contrast environments automatically receive stronger contour and tint
  settings through the rendering context.
- Flutter does not expose a cross-platform reduced-transparency preference.
  Applications that have access to that preference can opt in with
  `LumenGlassAccessibility(reduceTransparency: true)` on the renderer or layer.
  This selects a more opaque, frosted Regular profile.
- The fallback remains a mostly opaque, bordered surface when full glass
  rendering is unavailable.
- Glass visibility can be controlled without removing the child from layout
  using `LumenGlassVisibility`.

## Performance and rendering

- Place sibling controls in one `LumenGlassLayer` so they share geometry and
  backdrop work.
- Enable `useBackdropGroup` only for non-overlapping effects sampling the same
  content plane.
- Keep `LumenGlassCapture` regions tightly bounded; avoid nested captures
  unless a composition requires them.
- Keep dispersion at zero unless chromatic separation is an intentional part
  of the design.
- Avoid unnecessary glass-on-glass composition.
- Await `precacheLumenGlass()` before first display when startup latency is
  acceptable. This warms shader and GPU resources and reduces first-use
  fallback frames; it does not replace device profiling.

The engine uses its GPU geometry path only when Flutter GPU resources initialize
successfully. Otherwise it uses the in-package fallback. The adapter maps the
Lumen material to a continuous rounded superellipse; asymmetric per-corner
radii are not currently supported by the geometry renderer. The fallback provides
a legible translucent/frosted treatment but does not claim geometric refraction
or dispersion. `LumenGlassRenderer.capabilities` reports full refraction only
after the geometry bundle is ready.

Flutter 3.47 or newer is required. The package analysis, tests, archive dry-run
and web fallback example build are exercised in CI on Flutter 3.47.1. Verify the
native GPU path on supported iOS and Android devices, and verify fallback
behavior on devices where Flutter GPU is unavailable. See Flutter's
[Impeller documentation](https://docs.flutter.dev/perf/impeller) for backend
availability and platform differences.

## Run the example

From the repository root:

```sh
cd packages/lumen_glass/example
flutter pub get
flutter run
```

The example app demonstrates Regular navigation glass, a selectively tinted
control and Clear glass over dimmed media. It awaits shader precaching before
mounting its first screen.

## Upstream and third-party notices

The rendering implementation is derived from
[flutter_liquid_glass](https://github.com/whynotmake-it/flutter_liquid_glass),
specifically its `liquid_glass_renderer` package. Its Apache-2.0 license and
third-party notices are retained under `licenses/`. Lumen's own package
license is in this directory's `LICENSE` file.
