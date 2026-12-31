# Lumen

Lumen is a Flutter design system and component library built around a custom visual language, composable widgets, and an extensible rendering architecture.

The repository contains two applications and two packages:

- **[Documentation site](apps/docs/)** — a static Next.js site with Fumadocs MDX, shadcn/ui source components, and a searchable component explorer. Its Flutter preview integration is under browser verification.
- **[Flutter preview app](apps/previews/)** — an internal Flutter Web app with registered Lumen scenes and a shared multi-view host integration.

- **[lumen_flutter](packages/lumen_flutter/)** — the framework-independent core design system: theme, semantic tokens, components, accessibility behavior, and renderer-neutral surface contracts.
- **[lumen_glass](packages/lumen_glass/)** — an optional Apple Liquid Glass-inspired rendering extension. It depends on core; core never depends on glass.

> **Project status:** Active pre-1.0 development is currently focused on stabilizing the `lumen_flutter` core package. `lumen_glass` is temporarily paused while core APIs, components, accessibility behavior, tests, and documentation are brought to a stable baseline. Public APIs may change before 1.0. Native-device visual, accessibility, and performance qualification remains outstanding.

## Start here

- [Public Lumen website](https://peshaladilshan.github.io/lumen/)
- [Core package guide](packages/lumen_flutter/README.md)
- [Package consumer example](packages/lumen_flutter/example/README.md)
- [Docs app development guide](apps/docs/README.md)
- [Flutter preview app guide](apps/previews/README.md)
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

The package example is a compact consumer application. Website preview scenes use real Lumen widgets from [apps/previews](apps/previews/); embedded host rendering is still under browser verification. Glass feature development remains paused.

## Engineering principles

- Flutter-native core built without Material or Cupertino widget dependencies.
- No mandatory runtime dependencies in `lumen_flutter` beyond Flutter.
- Composable APIs with explicit state ownership and minimal hidden behavior.
- Accessibility, keyboard interaction, responsive constraints, and reduced motion are foundational requirements.
- Optional rendering extensions integrate through core-owned contracts.
- Keep implementation details private; public APIs use Lumen-owned types.
- Prefer a small, coherent, maintainable component system over component count or speculative abstractions.

## Development focus

Core package and website development happen on `beta`. Core priorities remain
correctness, component completeness, API consistency, accessibility, responsive
behavior, test coverage, and package documentation. Website work stays in
`apps/docs` and `apps/previews`; it does not add dependencies or APIs to the
publishable core package. Do not resume Glass implementation or CI changes.

## Flutter SDK setup

The repository pins Flutter **3.47.1 stable** in the root `.fvmrc`. FVM's
project link and downloaded SDK are machine-local and `.fvm/` is ignored by
Git; only the version declaration is committed. FVM is optional for machines
that already have Flutter 3.47.1 on `PATH`.

Install FVM using its official installer, then run this once from the
repository root:

```sh
fvm use 3.47.1
```

Use the project-pinned SDK for daily work:

```sh
fvm flutter pub get
fvm dart format --output=none --set-exit-if-changed lib test
fvm flutter analyze
fvm flutter test
fvm dart pub publish --dry-run
```

The project SDK path for VS Code or Android Studio is
`.fvm/flutter_sdk`. Android Studio users should select that directory under
Languages & Frameworks → Flutter. FVM manages the link; it does not commit the
SDK. If Flutter 3.47.1 is already installed globally, verify it with
`flutter --version` and use it directly without creating a second SDK until
you choose to let FVM cache a project SDK. Do not create a tracked symlink to a
machine-specific Flutter path.

CI uses the same Flutter 3.47.1 stable version through
`subosito/flutter-action`.

## Website validation

The JavaScript workspace uses pnpm 12.23.0 and Node.js 22 or newer. From the
repository root:

```sh
pnpm install --frozen-lockfile
pnpm lint
pnpm typecheck
pnpm test
pnpm build
pnpm verify:site
```

`pnpm build` builds Flutter previews first, stages them under the docs app's
generated public assets, and exports the combined static site to
`apps/docs/out`. Browser QA uses Playwright with Brave only. Set `BRAVE_PATH`
for a non-standard Brave install and run `pnpm test:browser` after the site
build. The browser test does not download another browser. Current Brave QA
confirms direct docs routes and the responsive component explorer, but the
multi-view preview fixture still fails to render its Flutter host surfaces;
the preview integration is not considered verified yet.

## Flutter validation

The repository is standardized on Flutter 3.47.1 (stable). Both packages and
their examples require Flutter 3.47.1 or newer. Core validation remains active;
Glass validation should be preserved when relevant but is not the current
feature-development target.

From either package directory:

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

See each package README for examples and package-specific requirements.

The internal preview app can be validated from `apps/previews`:

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test
flutter build web --release --base-href /lumen/flutter/
```

## License

The core package is MIT licensed. Lumen Glass is MIT licensed and includes separate third-party notices and license texts for vendored implementation code. See the package-local license files and notices.
