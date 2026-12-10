# Lumen

Lumen is a Flutter design system and component library built around a custom visual language, composable widgets, and an extensible rendering architecture.

The repository contains two packages:

- **[lumen_flutter](packages/lumen_flutter/)** — the framework-independent core design system: theme, semantic tokens, components, accessibility behavior, and renderer-neutral surface contracts.
- **[lumen_glass](packages/lumen_glass/)** — an optional Apple Liquid Glass-inspired rendering extension. It depends on core; core never depends on glass.

> **Project status:** Active pre-1.0 development. Both packages pass the current CI quality and archive checks. Lumen Glass also builds its Android and iOS release targets and its web fallback example in CI. Native-device visual and performance qualification remains outstanding. Public APIs may change before 1.0, and neither package has been published to pub.dev.

## Start here

- [Core package guide](packages/lumen_flutter/README.md)
- [Glass extension guide](packages/lumen_glass/README.md)
- [Design system and engineering principles](DESIGN.md)
- [Glass engine architecture](packages/lumen_glass/ENGINE_ARCHITECTURE.md)
- [Core package release checklist](packages/lumen_flutter/PUBLISHING.md)

## Core component coverage

- **Foundation:** application integration, theme data, seven visual styles, semantic colors, typography, spacing, radius, shadows, motion, breakpoints, material definitions, and renderer contracts.
- **Actions and primitives:** Button, ButtonGroup, Toggle, ToggleGroup, Label, Badge, Card, Separator, Avatar, Skeleton, Spinner, Empty, Kbd, Alert, Progress, Toast, and ToastRegion.
- **Forms:** Field, FieldGroup, InputGroup, TextField, TextArea, Checkbox, Radio, Switch, and Slider.
- **Selection:** Select, Combobox, and DropdownMenu.
- **Navigation and menus:** Breadcrumb, Pagination, NavigationMenu, Menubar, ContextMenu, and Command.
- **Overlays:** Dialog, Sheet, Popover, Tooltip, and HoverCard.
- **Advanced:** Tabs, Accordion, Calendar, Table, Resizable, and ScrollArea.

The interactive core gallery lives in [packages/lumen_flutter/example](packages/lumen_flutter/example). The glass showcase lives in [packages/lumen_glass/example](packages/lumen_glass/example).

## Engineering principles

- Flutter-native core built without Material or Cupertino widget dependencies.
- No mandatory runtime dependencies in `lumen_flutter` beyond Flutter.
- Composable APIs with explicit state ownership and minimal hidden behavior.
- Accessibility, keyboard interaction, responsive constraints, and reduced motion are foundational requirements.
- Optional rendering extensions integrate through core-owned contracts.
- Keep implementation details private; public APIs use Lumen-owned types.
- Prefer a small, coherent, maintainable component system over component count or speculative abstractions.

## Development

Use Flutter 3.47.1 or newer for the current monorepo validation workflow. The core package declares a lower Flutter SDK constraint of 3.22.0; Lumen Glass requires Flutter 3.47.0 or newer because it uses Flutter GPU APIs.

From either package directory:

```sh
flutter pub get
flutter analyze
flutter test
```

See each package README for examples and package-specific requirements.

## Current CI evidence

The [Flutter package quality run](https://github.com/PeshalaDilshan/lumen/actions/runs/48492672722) completed successfully on `beta` at commit `f111a2c42cd779f9f60d102750e6a7e628bf72d0`.

It passed core and glass analysis, tests, and publish-archive validation; Android and iOS glass release builds; and the glass web example formatting, analysis, and fallback build. CI success does not replace native-device visual, accessibility, or performance testing.

## License

The core package is MIT licensed. Lumen Glass is MIT licensed and includes separate third-party notices and license texts for vendored implementation code. See the package-local license files and notices.
