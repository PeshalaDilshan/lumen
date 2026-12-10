# lumen_flutter

The core Lumen Flutter UI library: a custom design system and component toolkit that does not depend on Material or Cupertino widgets.

## Rendering architecture

All UI components live in this package. Components that need a surface can use the shared `LumenSurface` primitive and `LumenMaterialDefinition`.

Rendering is supplied through `LumenSurfaceRenderer`. The core package includes a lightweight fallback renderer; optional packages can implement specialized rendering without becoming dependencies of core.

See [lumen_glass](../lumen_glass) for the optional Liquid Glass renderer.
