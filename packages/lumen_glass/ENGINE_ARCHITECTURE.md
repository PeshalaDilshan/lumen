# Lumen Glass Engine Architecture

> Status: Phase 1 architecture contract. This document defines the boundaries that subsequent refactoring must enforce. It is not a claim that every boundary has already been implemented.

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

- `LumenMaterialDefinition`: renderer-neutral intent for a component surface.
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

The migration is intentionally staged. Existing vendor-derived exports and wrapper signatures are transitional until equivalent Lumen-owned APIs are implemented. Do not remove them in an isolated cleanup commit before migrating call sites, examples, tests, and documentation.

## 6. Material resolution and fallback

Material resolution remains in core:

1. A component-level material override wins.
2. Otherwise, the theme-level `surfaceMaterial` is used when the component opts into the shared surface behavior.
3. If a renderer is configured and accepts the material in the current context, it renders the surface.
4. Otherwise, core paints the renderer-neutral material fallback.

Glass-specific presets convert into `LumenMaterialDefinition`. They must not require the core theme to understand glass-specific parameters.

Fallback behavior must be intentional and documented. A fallback may preserve tint, blur, clipping, borders and shadows where supported, but it must never claim to provide GPU geometry refraction or dispersion when those capabilities are unavailable.

## 7. Capability model

Capabilities are a declaration of supported rendering features, not a guarantee that a given frame can use all of them. The implementation must distinguish:

- Package/API availability.
- Backend availability (for example, Impeller versus Skia).
- Platform support for the required GPU APIs.
- Runtime resource/shader readiness.
- Per-material support and graceful degradation.

A capability should only be advertised when the implementation can actually provide it in the active environment. If support varies by device or backend, the capability result must reflect that environment.

## 8. Migration sequence

1. **Architecture contract (this phase):** document ownership, dependency direction, core contracts, subsystem responsibilities and public API policy.
2. **Engine boundary:** place all direct vendor-engine imports behind one private Lumen adapter.
3. **Lumen-owned API:** introduce Lumen settings, appearance, shape and composition types; migrate wrappers, examples and tests.
4. **Subsystem adaptation:** progressively replace vendor assumptions in geometry, optics, lighting and compositing with Lumen-owned models.
5. **Capability and fallback correctness:** verify actual backend support and ensure the non-GPU path remains reliable.
6. **Stabilization:** tests, profiling, documentation, examples and license review before public API stabilization.

Each step should preserve working behavior unless a deliberate behavior change is documented. Avoid combining large engine rewrites with API migrations.

## 9. Non-goals

- Making `lumen_flutter` depend on glass or GPU-specific packages.
- Requiring Material or Cupertino widgets.
- Exposing vendor implementation types as Lumen's long-term public API.
- Rewriting the rendering algorithm before its current behavior and constraints are understood.
- Claiming cross-platform feature parity where the underlying rendering backends differ.
- Adding abstractions for hypothetical future renderers without a present use case.

## 10. Phase 1 acceptance criteria

- [x] Ownership and dependency direction are explicit.
- [x] Existing core rendering contracts are identified as the integration boundary.
- [x] Engine subsystem responsibilities and public API rules are documented.
- [x] Transitional vendor-facing API exposure is explicitly recorded rather than silently treated as final.
- [x] Direct vendor imports are isolated behind a private adapter.
- [x] Public wrappers no longer require vendor types.
- [ ] Runtime capability reporting reflects actual backend support.

The remaining unchecked capability item is implementation work for a later phase. The adapter boundary and Lumen-owned wrapper configuration are now implemented.
