# Lumen Glass Engine Architecture

> Status: Implemented architecture contract. The core/extension ownership boundary, private engine adapter, Lumen-owned public API, and conservative capability reporting are implemented. Native-device visual and performance qualification remain open.

## 1. Ownership

Lumen is one design system with optional rendering extensions.

| Responsibility | Owner |
| --- | --- |
| Components, component behavior, accessibility and interaction | `lumen_flutter` |
| Theme, semantic tokens, material descriptions and renderer contracts | `lumen_flutter` |
| Glass-specific public configuration and presets | `lumen_glass` |
| Glass geometry, shaders, optical calculations and GPU resources | `lumen_glass` |
| Adaptation between Lumen contracts and the vendored rendering implementation | Private `lumen_glass` engine adapter |

The core package must not import `lumen_glass`, Flutter GPU, shader packages, or any glass implementation. The extension may depend on core contracts, but core must never depend on an extension.

## 2. Dependency direction

The allowed dependency direction is:

```text
Application
  ├── lumen_flutter
  └── lumen_glass
        ├── lumen_flutter (public contracts)
        └── private glass engine
              ├── geometry
              ├── shaders
              ├── compositing and capture
              └── platform-specific GPU implementation
```

The vendored engine is an implementation detail. Upstream package names, types, and concepts must not become requirements in application code. Attribution and license notices remain in the repository.

## 3. Core contracts

The following contracts are owned by `lumen_flutter` and are the stable integration boundary for rendering extensions:

- `LumenMaterialDefinition`: renderer-neutral intent for a component surface, including optional typed `LumenMaterialExtensionData` that core preserves without interpreting.
- `LumenSurfaceRenderer`: implementation that can render a material and build its surface.
- `LumenRenderingCapabilities`: declared feature support.
- `LumenRenderingContext`: runtime environment supplied for a render.
- `LumenSurface`: dispatches to the configured renderer and retains a core decoration fallback.
- `LumenThemeData.surfaceRenderer` and `surfaceMaterial`: application-level renderer and default surface material configuration.

Core contracts describe *what* a component requests. They must not describe how a particular renderer implements blur, refraction, lighting, shader uniforms, render passes, or GPU resources.

### Renderer contract rules

1. A renderer must decline unsupported materials or runtime environments through `canRender`.
2. A renderer must not assume that a declared feature is available on every device.
3. Core components must remain functional when no extension renderer is installed.
4. The renderer must preserve the supplied child, its semantics, and interaction behavior.
5. Runtime capability checks must be based on actual backend/platform support, not merely on the presence of a dependency.
6. Optional rendering must not change component state ownership or introduce hidden application state.

## 4. Glass extension boundaries

The target internal subsystems are:

| Subsystem | Owns | Must not own |
| --- | --- | --- |
| Public glass API | Lumen-named settings, appearance, material presets and composition widgets | Vendor-specific types |
| Renderer adapter | Mapping from core material/context to glass engine inputs | Shader math or render-object lifecycle |
| Geometry | Shape descriptions, SDF generation and geometry buffers | Theme policy |
| Optical model | Refraction, dispersion, optical depth and edge response | Widget layout |
| Lighting | Directional response, glints, edge highlights and inner shadows | Component interaction |
| Compositing | Backdrop sampling, blend groups, captures and pass ordering | Public theme resolution |
| Platform backend | GPU capability checks, shader loading, resource allocation and disposal | Public API design |
| Fallback renderer | Predictable non-GPU glass approximation | Claims of full geometric refraction |

Subsystems should be separated when they have distinct responsibilities or lifecycles. Do not introduce factories, registries, strategy layers, or extension points without a concrete second implementation or testability need.

## 5. Public API policy

Application developers should configure glass using Lumen-owned names and types. No application-facing API should require importing a vendored engine barrel or constructing a vendor settings, appearance, shape, or render-scope object.

Advanced capabilities may be exposed when they represent stable user-facing concepts. Internal render objects, shader programs, geometry links, pass objects, cache keys, and platform implementation classes remain private.

The public API migration is implemented. Lumen-owned settings, appearance, material metadata and composition wrappers are the application-facing API. Vendored engine types remain behind the private adapter.

## 6. Material resolution and fallback

Material resolution remains in core:

1. A component-level material override wins.
2. Otherwise, the theme-level `surfaceMaterial` is used when the component opts into the shared surface behavior.
3. If a renderer is configured and accepts the material in the current context, it renders the surface.
4. Otherwise, core paints the renderer-neutral material fallback.

Glass-specific presets convert into `LumenMaterialDefinition` and attach `LumenGlassMaterialData`. Core preserves this typed extension payload through component overrides and does not depend on glass-specific parameters.

Fallback behavior must be intentional and documented. A fallback may preserve tint, blur, clipping, borders and shadows where supported, but it must never claim to provide GPU geometry refraction or dispersion when those capabilities are unavailable.

## 7. Capability model

Capabilities are a declaration of supported rendering features, not a guarantee that a given frame can use all of them. The implementation must distinguish:

- Package/API availability.
- Backend availability (for example, Impeller versus Skia).
- Platform support for the required GPU APIs.
- Runtime resource/shader readiness.
- Per-material support and graceful degradation.

A capability should only be advertised when the implementation can actually provide it in the active environment. If support varies by device or backend, the capability result must reflect that environment.

## 8. Apple-inspired appearance policy

Lumen Glass implements an Apple-inspired visual language, not Apple's proprietary platform implementation. Its two public variants map to the vendored engine's fitted optical models:

- **Regular** resolves its color model from the active Lumen theme brightness and is the general-purpose profile for navigation, controls and floating chrome.
- **Clear** uses a stable clear color model and is reserved for media-rich contexts where the host provides a deliberate dimming treatment and sufficient foreground contrast. The public `LumenGlassDimming` helper supplies Apple's suggested 35% black veil as a starting point for bright media.

Never combine both variants in one shared layer. Avoid glass in the content layer and avoid independent overlapping glass surfaces. Use one layer for sibling controls sharing the same content plane. See the package README for examples and platform caveats.

## 9. Migration sequence

1. **Architecture contract — complete:** ownership, dependency direction and subsystem responsibilities are documented.
2. **Engine boundary — complete:** direct engine integration is isolated behind the private adapter.
3. **Lumen-owned material API — implemented:** Regular/Clear settings, appearances, typed material metadata and composition wrappers are in place.
4. **Optical adaptation — foundation in place:** the adapter maps Lumen variants to the engine's fitted Regular/Clear color and optical models. Further visual tuning requires reference capture comparisons.
5. **Capability and fallback correctness — implemented, validation pending:** capability reporting checks initialized GPU geometry resources; fallback behavior remains available when the GPU path is unavailable.
6. **Automated release validation — passed in CI:** package analysis, tests, archive dry-runs, Android and iOS release builds, and the web fallback example build pass on Flutter 3.47.1. **Native-device qualification — pending:** visual, accessibility, and performance profiling still require representative physical devices.

Each step should preserve working behavior unless a deliberate behavior change is documented. Avoid combining large engine rewrites with API migrations.

## 10. Non-goals

- Making `lumen_flutter` depend on glass or GPU-specific packages.
- Requiring Material or Cupertino widgets.
- Exposing vendor implementation types as Lumen's long-term public API.
- Rewriting the rendering algorithm before its current behavior and constraints are understood.
- Claiming cross-platform feature parity where the underlying rendering backends differ.
- Adding abstractions for hypothetical future renderers without a present use case.

## 11. Implementation and release acceptance criteria

- [x] Ownership and dependency direction are explicit.
- [x] Existing core rendering contracts are identified as the integration boundary.
- [x] Engine subsystem responsibilities and public API rules are documented.
- [x] Transitional vendor-facing API exposure is explicitly recorded rather than silently treated as final.
- [x] Direct vendor imports are isolated behind a private adapter.
- [x] Public wrappers no longer require vendor types.
- [x] Runtime capability reporting reflects initialized Flutter GPU geometry resources rather than shader-filter availability alone.
- [x] Regular and Clear variants map to separate fitted engine settings and color models.
- [x] High-contrast and explicit reduced-transparency adaptations are available.
- [x] Clear-glass dimming helper follows Apple's bright-background guidance.
- [x] GPU surfaces use continuous superellipse geometry for uniform corner radii.
- [x] Vendored engine remains the single glass rendering pipeline; unused parallel shader utilities were removed.
- [x] Touch-responsive stretch is opt-in and respects Lumen/platform reduced-motion settings.
- [ ] Full source-tree Dart formatting has been normalized; CI checks the example formatter while package analysis and tests are enforced.
- [x] Android and iOS native release targets compile successfully in CI.
- [ ] Native iOS and Android visual, accessibility, and performance profiling is complete.
- [x] Web fallback release build, static analysis and full package tests pass on Flutter 3.47.1.
- [x] Both package publication archives pass `dart pub publish --dry-run`; the glass dry-run reports only the expected local monorepo dependency-override hint.

The remaining unchecked items are publication gates. The [December 10, 2026 CI run](https://github.com/PeshalaDilshan/lumen/actions/runs/48492672722) passed all five jobs, including both native release builds. Native visual, accessibility, and performance profiling still requires supported iOS and Android devices. The glass package should be published only after `lumen_flutter` is available at the dependency version declared by its pubspec; the current monorepo path override is development-only and excluded from the archive. Until native-device qualification is complete, CI-validated builds must not be described as production-certified across platforms.
