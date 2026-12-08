# Lumen

A modern, customizable Flutter UI library built around a fully custom design system. Lumen is designed to provide expressive styles, accessible components, and flexible theming without depending on Material or Cupertino widgets.

> **Status:** Early development. APIs are not yet stable.

## Package

The Flutter package lives in [`packages/lumen_flutter`](packages/lumen_flutter). See the [package documentation](packages/lumen_flutter/README.md) for installation, usage examples, and the component catalogue. The [design specification](DESIGN.md) describes the visual language, architecture, component conventions, accessibility requirements, and development direction.

## Component coverage

- **Foundation:** theme engine, seven visual styles, custom color palettes, typography, spacing, radius, shadows and motion.
- **Primitives:** Button, ButtonGroup, Toggle, ToggleGroup, Label, Badge, Card, Separator, Avatar, Skeleton, Spinner, Empty, Kbd, Alert and Progress.
- **Forms:** TextField, TextArea, Checkbox, Radio, Switch and Slider.
- **Selection:** Select, Combobox and DropdownMenu.
- **Overlays:** Dialog, Sheet, Popover and Tooltip.
- **Advanced:** Tabs, Accordion, Calendar and Table.

An interactive example application is available in [`packages/lumen_flutter/example`](packages/lumen_flutter/example).

## Design principles

- No Material or Cupertino widget dependency.
- Zero mandatory runtime dependencies.
- Seven built-in visual styles: Lumen, Slate, Mist, Ember, Sage, Mono, and Aurora.
- Light and dark themes, with custom color palettes supported from the beginning.
- Accessibility and reduced-motion support are foundational requirements.

## Development

Use the Flutter SDK. Start with the [package README](packages/lumen_flutter/README.md) for setup and the interactive gallery instructions.

## License

MIT. See [LICENSE](LICENSE).
