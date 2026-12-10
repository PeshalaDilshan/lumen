# Lumen Glass

Optional Liquid Glass rendering capabilities for the Lumen Flutter UI library.

Lumen Glass is a rendering extension, not a second component library. All UI
components remain in `lumen_flutter`; this package supplies the renderer,
shared glass layers, shape blending, and material configuration.

## Install

```yaml
dependencies:
  lumen_flutter: ^0.1.0
  lumen_glass: ^0.1.0
```

The renderer is built on
[liquid_glass_renderer](https://pub.dev/packages/liquid_glass_renderer),
which provides the GPU geometry pipeline, refraction, tint, frost, directional
glint, shape composition, and a FakeGlass fallback. The upstream package is
Apache-2.0 licensed and remains a separately maintained dependency.

## Configure the renderer

```dart
final theme = LumenThemeData.light(
  surfaceRenderer: const LumenGlassRenderer(),
  surfaceMaterial: LumenGlassMaterial.regular.toDefinition(),
);
```

Existing Lumen components continue to use the standard surface-renderer
contract. When no glass renderer is configured, they retain their ordinary
core rendering.

## Share a backdrop layer

Wrap sibling glass components in one layer. This lets them share optical
settings and a backdrop sample rather than creating a separate capture for
every surface.

```dart
LumenGlassLayer(
  settings: LiquidGlassSettings.ios27Regular(
    brightness: MediaQuery.platformBrightnessOf(context),
  ),
  child: Row(
    children: [
      LumenCard(child: Text('One')),
      LumenButton(child: Text('Two'), onPressed: () {}),
    ],
  ),
)
```

Use `LumenGlassBlendGroup` for shapes that should melt together. Use
`LumenGlassCapture` only for nested glass-on-glass compositions; it bounds
the extra backdrop capture. Multiple independent captures can be expensive.

```dart
LumenGlassLayer(
  child: LumenGlassBlendGroup(
    blend: 20,
    child: Row(
      children: [
        LiquidGlass.grouped(
          shape: const LiquidOval(),
          child: const SizedBox.square(dimension: 48),
        ),
        LiquidGlass.grouped(
          shape: const LiquidRoundedSuperellipse(borderRadius: 24),
          child: const SizedBox(width: 140, height: 48),
        ),
      ],
    ),
  ),
)
```

The upstream widget types are selectively exported for advanced composition.
The Lumen-prefixed layer, blend-group, capture, and visibility widgets provide
stable integration points for Lumen applications.

The adapter currently maps material blur, tint, refraction strength and
dispersion, edge intensity, and exterior shadows into the upstream renderer.
Custom light-direction vectors and arbitrary backdrop blend modes are not
wired through yet, and the renderer does not advertise those as capabilities.

## Startup precache

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await precacheLumenGlass();
  runApp(const MyApp());
}
```

Precache trades startup time for fewer fallback frames on first use. It does
not remove all first-use GPU work.

## Platform behavior

Full glass requires Impeller and Flutter GPU. The upstream renderer falls back
to FakeGlass when those capabilities are unavailable, including Skia and web.
The fallback retains blur, tint, glint, border, inner shadow, visibility and
exterior shadows, but does not provide geometric refraction or dispersion.
Flutter GPU is still an evolving API; profile real screens on physical devices
before shipping.

## Performance rules

- Prefer one shared layer for sibling glass surfaces.
- Keep layers and captures tightly bounded.
- Do not share a backdrop group across overlapping surfaces that must see one
  another.
- Keep blend-group geometry mostly static.
- Use an opaque surface instead of glass on low-power or low-end devices when
  backdrop sampling is too expensive.

## Compatibility

The current renderer integration requires Flutter 3.47 or newer, matching the
upstream GPU renderer requirement. The core `lumen_flutter` package remains
independent of this optional extension.
