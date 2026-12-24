# Lumen Glass

Lumen Glass is the optional, Apple Liquid Glass-inspired rendering extension
for the Lumen Flutter design system. It adds Regular and Clear glass profiles,
GPU-backed geometric refraction where supported, adaptive appearance,
composition helpers, and a non-GPU fallback.

> **Development status:** Glass feature development is temporarily paused while
> the `lumen_flutter` core package is stabilized. Existing Glass code, tests,
> documentation, dependency direction, and fallback behavior remain part of
> the repository and should be kept coherent, but new Glass APIs and rendering
> features are not currently in scope.

Lumen is an independent project and is not affiliated with or endorsed by
Apple. The rendering implementation is vendored and isolated behind a private
adapter. Application code configures glass through Lumen-owned public APIs.

## Compatibility and installation

Lumen Glass requires Dart `>=3.12.0` and Flutter `>=3.47.1`. It depends on
`lumen_flutter` and Flutter GPU-related packages. The core package does not
depend on Lumen Glass. The core package supports Flutter `>=3.47.1`.

For local monorepo development, use the repository's workspace setup. For a
future hosted release, the declared package dependency is:

```yaml
dependencies:
  lumen_flutter: ^0.1.0
  lumen_glass: ^0.1.0
```

Neither package has been published to pub.dev yet. Do not treat these version
constraints as confirmation that hosted packages are currently available.

## Configure the renderer

Install the optional renderer at the application theme level:

```dart
final theme = LumenThemeData.light(
  surfaceRenderer: const LumenGlassRenderer(),
);
```

Then opt individual controls into glass rather than applying it indiscriminately:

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

The public package barrel exports these Lumen-owned APIs:

- `LumenGlassRenderer`
- `LumenGlassSettings` and `LumenGlassVariant`
- `LumenGlassAppearance`
- `LumenGlassMaterial` and its material data
- `LumenGlassLayer`
- `LumenGlassInteraction`
- `LumenGlassDimming`
- `LumenGlassAccessibility`
- `LumenGlassNavigationBar` and `LumenGlassNavigationDestination`
- `LumenGlassIconButton`
- `LumenGlassFloatingControls`
- `LumenGlassToolbar`

The vendored engine and its implementation types are private. Applications
should not import internal engine files or depend on upstream renderer types.

## Floating navigation and controls

Use the navigation bar for a selected destination within a floating pill. Its
selection is controlled by the application; it does not own routing or
navigation state.

```dart
LumenGlassLayer(
  child: Column(
    children: [
      LumenGlassNavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => setState(() {
          selectedIndex = index;
        }),
        destinations: const [
          LumenGlassNavigationDestination(
            icon: Text('⌂'),
            label: Text('Home'),
          ),
          LumenGlassNavigationDestination(
            icon: Text('♫'),
            label: Text('Library'),
          ),
        ],
      ),
      LumenGlassFloatingControls(
        children: [
          LumenGlassIconButton(
            icon: const Text('←'),
            tooltip: 'Back',
            onPressed: () {},
          ),
          LumenGlassIconButton(
            icon: const Text('◉'),
            tooltip: 'Preview',
            onPressed: () {},
          ),
        ],
      ),
      LumenGlassToolbar(
        semanticLabel: 'Media actions',
        children: [
          LumenButton(
            onPressed: () {},
            variant: LumenButtonVariant.ghost,
            child: const Text('↗'),
          ),
          LumenButton(
            onPressed: () {},
            variant: LumenButtonVariant.ghost,
            child: const Text('•••'),
          ),
        ],
      ),
    ],
  ),
)
```

- `LumenGlassNavigationBar` is horizontally scrollable when its destinations
  exceed the available width. Selection remains controlled by the caller; its
  selected glass capsule transitions with a restrained fade-and-scale motion.
- `LumenGlassIconButton` requires an accessible `tooltip`, has a circular
  target of at least 48 logical pixels, and accepts a nullable callback to
  disable the action.
- `LumenGlassFloatingControls` arranges independent controls and wraps them
  when the available width is insufficient.
- `LumenGlassToolbar` supplies one shared pill-shaped surface; its children
  keep ownership of their own action state and behavior.
- Keep sibling controls inside one `LumenGlassLayer` where possible so they
  share the same optical variant and backdrop capture.

## Regular and Clear

**Regular** is the general-purpose adaptive profile for navigation, controls,
and floating interface chrome. It resolves its appearance against the active
Lumen theme brightness.

**Clear** is intended for selective use over visually rich media. It remains
more transparent and requires deliberate foreground contrast. It does not
automatically dim the background.

For bright media, place `LumenGlassDimming` between the media and the glass
controls in the same `Stack`. Its default 35% black veil is a starting point,
not a universal contrast guarantee. Tune it against the actual background and
verify the resulting text and icon contrast.

A `LumenGlassLayer` uses one optical variant. Keep Regular and Clear
compositions in separate layers. Avoid glass-on-glass stacking and reserve
glass for functional surfaces rather than ordinary content cards.

## Composition and interaction

Use `LumenGlassMaterial.regular`, `LumenGlassMaterial.clear`,
`LumenGlassMaterial.tinted`, or `LumenGlassMaterial.frosted` to express
surface intent. Custom material definitions can provide supported tint,
blur, border, radius, clipping, and shadow values.

Navigation bars, toolbars, and circular action buttons include restrained
pointer-driven stretch and scale feedback through `LumenGlassInteraction`.
The effect automatically respects Lumen and platform reduced-motion settings.
Use the interaction wrapper for other controls only when touch-responsive
movement supports the interaction; avoid applying it to static surfaces.

The GPU geometry path uses continuous superellipse corners with uniform corner
radii. Asymmetric per-corner radii are not supported by the geometry renderer;
those materials use Lumen's opaque core fallback so sheets and other asymmetric
surfaces retain their intended shape without a debug assertion.

## Flutter GPU setup

The normal fallback path does not require Flutter GPU. To enable the native
geometry path, opt in at build/run time and in each platform host.

**Flutter CLI:**

```sh
flutter run --enable-flutter-gpu
```

**iOS** — add this key to the app's `ios/Runner/Info.plist`:

```xml
<key>FLTEnableFlutterGPU</key>
<true/>
```

**Android** — add this metadata inside the `<application>` element in
`android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="io.flutter.embedding.android.EnableFlutterGPU"
    android:value="true" />
```

These opt-ins do not guarantee that a device/backend supports the GPU geometry
path. The renderer reports native refraction only after the required shader
resources have initialized; otherwise it uses the fallback.

**Device validation checklist:**

1. Run on a physical Android device and a physical iPhone with the GPU opt-in.
2. Confirm the app starts and the glass surface renders without shader errors.
3. Confirm a supported surface exhibits refraction and an unsupported device
   still renders the fallback.
4. Repeat with the opt-in disabled to verify the ordinary fallback path.
5. Profile frame times and memory on a low-end Android device before enabling
   glass broadly.

CI builds do not replace this physical-device validation.

## Accessibility and fallback

- High-contrast rendering contexts receive stronger contour and tint
  adaptations.
- Flutter does not expose a universal reduced-transparency preference.
  Applications that can detect such a preference may pass
  `LumenGlassAccessibility(reduceTransparency: true)`.
- When the GPU geometry path is unavailable or not initialized, the renderer
  uses a simpler legible fallback. The fallback does not claim full geometric
  refraction or dispersion.
- Capability reporting is conservative: full refraction is advertised only
  when the required Flutter GPU geometry resources have initialized.
- Glass cannot guarantee a fixed text-contrast ratio over arbitrary moving
  content. Prefer Regular or reduced-transparency mode for text-heavy surfaces,
  and validate actual foreground/background pairs on representative media.

For text or icons that must remain readable over arbitrary moving media,
place them inside `LumenGlassContrast`. It uses an opaque Lumen surface and
selects an inherited foreground color with at least 4.5:1 contrast:

```dart
LumenGlassContrast(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  borderRadius: BorderRadius.circular(12),
  child: const Text('Readable over any background'),
)
```

The contrast guarantee applies to inherited text and icon colors. Descendant
widgets that set explicit foreground colors remain responsible for their own
contrast. This solid backing is intentional: translucent glass alone cannot
guarantee text contrast over arbitrary content.

## Performance and platform behavior

- Put sibling controls sharing one content plane in a single
  `LumenGlassLayer` to reduce duplicated backdrop and geometry work.
- Keep glass surfaces and their captured content regions tightly bounded.
- Avoid unnecessary backdrop grouping, nested capture regions, and glass-on-
  glass composition.
- Keep dispersion disabled unless chromatic separation is an intentional
  design choice.
- Profile representative devices; successful compilation does not establish
  frame-time or memory performance.

Flutter GPU behavior varies by platform, device, and rendering backend. CI
currently verifies package analysis and tests, publish-archive validation,
Android and iOS release builds, and the web fallback example build on Flutter
3.47.1. This does not establish that full GPU refraction is available on every
device. Test both the native GPU path and fallback behavior on the actual
supported device matrix. See Flutter's
[Impeller documentation](https://docs.flutter.dev/perf/impeller) for backend
availability and platform differences.

## Run the example

From the repository root:

```sh
cd packages/lumen_glass/example
flutter pub get
flutter run
```

The example demonstrates Regular navigation glass, a selectively tinted
control, and Clear glass over dimmed media.

## Design references and third-party notices

Lumen Glass follows broad principles in Apple's
[Liquid Glass design session](https://developer.apple.com/videos/play/wwdc2025/219/)
and [Materials guidance](https://developer.apple.com/design/human-interface-guidelines/materials).
These references inform the visual direction; they do not imply an Apple
implementation or endorsement.

The rendering implementation is derived from
[flutter_liquid_glass](https://github.com/whynotmake-it/flutter_liquid_glass),
specifically its `liquid_glass_renderer` package. Its Apache-2.0 license and
third-party notices are retained under `licenses/`. Additional third-party
license texts are included there. Lumen Glass's own license is in this
directory's `LICENSE`.
