# Lumen

A modern, customizable Flutter UI library built around a fully custom design system. Lumen is designed to provide expressive styles, accessible components, and flexible theming without depending on Material or Cupertino widgets.

> **Status:** Early development. APIs are not yet stable.

## Packages

- [`lumen_flutter`](packages/lumen_flutter): Core design system and the single home for all Lumen UI components.
- [`lumen_glass`](packages/lumen_glass): Optional Liquid Glass rendering extension. It depends on core; core never depends on it.

## Design principles

- No Material or Cupertino widget dependency.
- Zero mandatory runtime dependencies in core.
- One unified component API across rendering implementations.
- Optional rendering extensions with graceful core fallbacks.
- Seven built-in visual styles: Lumen, Slate, Mist, Ember, Sage, Mono, and Aurora.
- Light and dark themes, with custom color palettes supported from the beginning.
- Accessibility and reduced-motion support are foundational requirements.

## Development

The packages are developed with the Flutter SDK. See each package README for setup and usage.

## License

MIT. See [LICENSE](LICENSE).
