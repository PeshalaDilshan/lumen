# Lumen

Lumen is a Flutter design system and component library built around a custom visual language, composable widgets, and an extensible rendering architecture.

The repository contains two packages:

- **[lumen_flutter](packages/lumen_flutter/)** — the framework-independent core design system: theme, semantic tokens, components, accessibility behavior, and renderer-neutral surface contracts.
- **[lumen_glass](packages/lumen_glass/)** — an optional Apple Liquid Glass-inspired rendering extension. It depends on core; core never depends on glass.

> **Project status:** Active pre-1.0 development is currently focused on stabilizing the `lumen_flutter` core package. `lumen_glass` is temporarily paused while core APIs, components, accessibility behavior, tests, and documentation are brought to a stable baseline. Public APIs may change before 1.0, and neither package has been published to pub.dev. Native-device visual, accessibility, and performance qualification remains outstanding.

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

The interactive core gallery lives in [packages/lumen_flutter/example](packages/lumen_flutter/example). The glass showcase remains available for reference, but Glass feature development is temporarily paused.

## Engineering principles

- Flutter-native core built without Material or Cupertino widget dependencies.
- No mandatory runtime dependencies in `lumen_flutter` beyond Flutter.
- Composable APIs with explicit state ownership and minimal hidden behavior.
- Accessibility, keyboard interaction, responsive constraints, and reduced motion are foundational requirements.
- Optional rendering extensions integrate through core-owned contracts.
- Keep implementation details private; public APIs use Lumen-owned types.
- Prefer a small, coherent, maintainable component system over component count or speculative abstractions.

## Development focus

Current development work is limited to `lumen_flutter`. Priorities are core
correctness, component completeness, API consistency, accessibility, responsive
behavior, test coverage, and documentation. Do not add new Glass features or
expand the Glass API until the core package reaches a stable baseline.

## Validation

The repository is standardized on Flutter 3.47.1 (stable). Both packages and
their examples require Flutter 3.47.1 or newer. Core validation remains active;
Glass validation should be preserved when relevant but is not the current
feature-development target.

From either package directory:

```sh
flutter pub get
flutter analyze
flutter test
```

See each package README for examples and package-specific requirements.

## License

The core package is MIT licensed. Lumen Glass is MIT licensed and includes separate third-party notices and license texts for vendored implementation code. See the package-local license files and notices.
