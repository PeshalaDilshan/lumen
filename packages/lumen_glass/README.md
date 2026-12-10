# Lumen Glass

Lumen Glass is Lumen's optional glass-rendering extension. Its rendering
pipeline, geometry passes, shader programs, fallback renderer, and composition
widgets live inside this package. A private Lumen adapter isolates the vendored
engine; application code uses Lumen-owned configuration types. The package
does **not** depend on or import the upstream `liquid_glass_renderer` package
at runtime.

The implementation is derived from
[flutter_liquid_glass](https://github.com/whynotmake-it/flutter_liquid_glass),
specifically its `liquid_glass_renderer` package. The original project is
licensed under Apache-2.0. Its license and required third-party notices are
retained under `licenses/`. The engine sources and shaders are being adapted
inside Lumen rather than linked as a separate package.

## Architecture

- `lumen_flutter` owns the design system, components, themes, neutral material
  descriptions, and renderer contracts.
- `lumen_glass` owns glass configuration, rendering, geometry, shaders,
  compositing, capture, fallback behavior, and GPU resource lifecycle.
- The vendored implementation is private infrastructure behind the adapter.
  Lumen-owned configuration and composition types form the application-facing
  API; engine internals can now evolve without changing component contracts.
- No upstream package import or package dependency is used by the renderer.

See [Engine Architecture](ENGINE_ARCHITECTURE.md) for ownership rules, subsystem
boundaries, capability requirements, fallback policy, and the migration plan.

## Install and configure

```yaml
dependencies:
  lumen_flutter: ^0.1.0
  lumen_glass: ^0.1.0
```

```dart
final theme = LumenThemeData.light(
  surfaceRenderer: const LumenGlassRenderer(),
  surfaceMaterial: LumenGlassMaterial.regular.toDefinition(),
);
```

## Shared glass composition

```dart
LumenGlassLayer(
  settings: const LumenGlassSettings(blurSigma: 6),
  child: LumenGlassBlendGroup(
    blend: 20,
    child: Row(
      children: [
        LumenCard(child: Text('One')),
        LumenButton(child: Text('Two'), onPressed: () {}),
      ],
    ),
  ),
)
```

Use `LumenGlassCapture` for bounded nested glass-on-glass scenes and
`LumenGlassVisibility` to control the visibility of a glass subtree without
removing its layout. Configure surfaces with `LumenGlassSettings` and
`LumenGlassAppearance`; application code does not need engine-specific types.

## Startup precache

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await precacheLumenGlass();
  runApp(const MyApp());
}
```

Precache reduces initial fallback frames; it does not eliminate first-use GPU
work.

## Rendering and fallback

Full geometry refraction requires Flutter GPU and Impeller on supported native
targets. The engine uses its in-package lightweight glass fallback when full GPU
rendering is unavailable, including web and unsupported backends. The fallback
retains a glass-like appearance with blur, tint, glints, borders, and shadows,
but not geometric refraction or dispersion.

Flutter GPU is evolving. Profile on physical iOS and Android devices and verify
web/Skia fallback behavior before release.

## Performance guidance

- Put sibling glass surfaces in one shared `LumenGlassLayer`.
- Keep backdrop captures tightly bounded.
- Avoid nested captures unless the composition requires them.
- Keep blended shape geometry stable where possible.
- Prefer an opaque material on low-power devices when backdrop sampling is
  expensive.

## Upstream and third-party notices

See `licenses/liquid_glass_renderer/LICENSE` and
`licenses/third_party/` for the preserved license texts. Lumen's integration
and adaptations are maintained in this repository.
