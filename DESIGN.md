# Lumen Design System

> Status: living architecture and engineering specification. Lumen is in active pre-1.0 development; public APIs may change before the first stable release.

## 1. Product direction

Lumen is a Flutter UI library and design system for building polished, adaptive applications without requiring Material or Cupertino widgets. It provides a coherent visual language, composable widgets, and a theme foundation that application teams can extend.

The library is intentionally **Flutter-native, package-first, and dependency-light**:

- Use Flutter's widgets, rendering, painting, foundation, and services layers.
- Do not import or depend on Material or Cupertino in core.
- Keep mandatory runtime dependencies limited to Flutter.
- Prefer composable widgets and explicit configuration over hidden global behavior.
- Treat accessibility, responsive layout, and reduced motion as product requirements, not optional polish.

The package name is `lumen_flutter`; the public Dart import is `package:lumen_flutter/lumen_flutter.dart`.

## 2. Design principles

1. **Consistency over isolated novelty.** Components should share the same semantic colors, spacing rhythm, typography, radii, elevation, motion, and interaction states.
2. **Customizable by design.** Built-in styles are defaults, not constraints. Applications can supply a complete color scheme and tune the other theme tokens.
3. **Accessible by default.** Keyboard interaction, visible focus, semantics, sufficient hit targets, readable contrast, and reduced motion must be considered in every interactive component.
4. **Adaptive, not merely shrinkable.** Components should respond to available constraints, text scaling, keyboard insets, and input modality.
5. **Composable and predictable.** Prefer standard Flutter composition patterns, clear ownership rules, and controlled/uncontrolled APIs with explicit behavior.
6. **Small runtime surface.** Avoid mandatory animation, icon, state-management, or utility packages.
7. **Stable public surface.** Keep internal helpers private to `src/`; export only APIs intended for application developers.

## 3. Visual language

### Built-in styles

Lumen ships seven styles, each available in light and dark brightness:

| Style | Direction |
| --- | --- |
| Lumen | Balanced signature identity; clear, contemporary, expressive |
| Slate | Cool, restrained, professional |
| Mist | Soft, low-chroma, understated |
| Ember | Warm, energetic accent |
| Sage | Natural, calm, muted |
| Mono | Minimal, neutral, high-contrast |
| Aurora | Cool, vibrant, modern |

A style selects a coordinated palette. Brightness is independent of style. A custom `LumenColorScheme` can replace the generated palette without requiring a custom component implementation.

### Token layers

Theme values are grouped by responsibility:

- **Primitive tokens:** raw palette values and foundational measurements.
- **Semantic tokens:** purpose-based colors such as `foreground`, `mutedForeground`, `border`, `accent`, `primary`, `primaryForeground`, `destructive`, and `focus`.
- **Component decisions:** component-specific dimensions and state treatments derived from semantic tokens and shared foundations.

Shared foundations include:

- `LumenColorScheme` — semantic colors.
- `LumenTypography` — text styles.
- `LumenSpacing` — spacing scale.
- `LumenRadius` — corner radii.
- `LumenShadows` — elevation treatments.
- `LumenMotion` — motion curves and reduced-motion resolution.
- `LumenBreakpoints` — responsive layout thresholds.

Components should consume theme tokens rather than introduce unrelated hard-coded visual values. A component-specific constant is acceptable when it expresses intrinsic geometry (for example, an icon glyph size or a minimum touch target) rather than a competing design token.

### Interaction states

Interactive components should define consistent treatments for:

- Resting
- Hovered (where a hover-capable pointer exists)
- Focused (with a clearly visible indicator)
- Pressed
- Selected / checked / expanded
- Disabled
- Invalid / destructive, where relevant

State must remain distinguishable without relying on color alone. Disabled controls must not activate or enter normal keyboard traversal.

## 4. Theme and application architecture

### Theme ownership

`LumenThemeData` is immutable configuration. `LumenTheme` exposes the nearest theme to descendants. `LumenApp` provides application-level theme selection and integrates the platform's reduced-animation preference.

Use `copyWith` to derive a theme without mutating the original. A custom palette should preserve semantic intent: foregrounds must remain legible against their corresponding surfaces, and focus indicators must remain visible against adjacent content.

### Application entry point

`LumenApp` is built on `WidgetsApp`, not `MaterialApp`. The package should not require an application to adopt a Material theme, navigator, or component implementation to use Lumen widgets.

### Internal layers

The package is organized around two layers:

- `src/foundation/`: theme data, tokens, breakpoints, shared focus behavior, and overlay surface primitives.
- `src/components/<component>/`: public component implementations grouped by responsibility.

`LumenContextMenu` composes contextual actions over the shared anchored menu infrastructure. `LumenMenubar` provides top-level application menus with one active dropdown, pointer hover switching, keyboard navigation, and caller-owned command callbacks. `LumenNavigationMenu` is a layout primitive that exposes active destination state without owning route state. `LumenResizable` provides a two-panel split layout with pointer, keyboard, and semantic resizing while leaving panel content and persistence to the application. `LumenScrollArea` provides themed scrolling for finite content while leaving lazy collection construction to standard Flutter scrollables. `LumenTable` keeps sorting and selection controlled by the application, provides optional local page slicing, and handles its own horizontal overflow. `LumenCommand` provides a searchable, grouped action surface with keyboard focus navigation; it intentionally leaves route presentation, global shortcuts, and dismissal ownership to the application. `LumenToast` and `LumenToastRegion` provide accessible notification presentation and stacking without owning application queue or timeout policy. Shared utility components include `LumenSpinner` for reduced-motion-aware activity feedback, `LumenEmpty` for reusable empty-state layout, and `LumenKbd` for keyboard shortcut presentation. These remain independent presentation primitives rather than introducing global loading or navigation state.

Form and action composition follows the open-code, composable approach used by shadcn/ui: `LumenField` owns label/description/control/error layout while the control owns its input behavior and accessible name. `LumenFieldGroup` provides consistent grouping rhythm. `LumenInputGroup` owns a shared control surface and provides leading, trailing, header and footer slots; embedded controls can disable their own decoration to avoid nested surfaces. `LumenButtonGroup` owns only action layout and group semantics, leaving activation and focus behavior to each button. `LumenToggle` provides a two-state button primitive, while `LumenToggleGroup` remains layout-only and leaves selection policy to the application. `LumenSlider` is a controlled range input with keyboard and semantic adjustment. Keep layout primitives independent from specific input implementations so custom controls can participate without adapters.

Shared behavior belongs in foundation only when multiple components genuinely need it. Avoid speculative abstractions and avoid coupling unrelated components through broad helper APIs.

## 5. Component API conventions

- Prefix public types with `Lumen`; use generic types where they improve type safety (for example, `LumenSelect<T>`).
- Use immutable widget configuration and `const` constructors wherever practical.
- Prefer `Widget` slots for caller-provided content and `WidgetBuilder` where the build context is needed.
- Use callbacks with clear payloads; avoid hidden side effects.
- For stateful selection/expansion, support controlled state with a value plus callback and uncontrolled state with an initial value. Document precedence and null semantics explicitly.
- Never mutate caller-owned controllers, focus nodes, or collections. Dispose only resources created by the component.
- Disabled state must be enforced in both pointer and keyboard paths.
- Keep internal layout/focus/overlay helpers out of the public export barrel unless there is a compelling application-level use case.
- Avoid breaking API churn once a component is documented as stable; before 1.0, record intentional changes in the changelog.

## 6. Accessibility and input

Accessibility is part of component correctness.

### Keyboard and focus

- Every interactive control must be reachable and operable with the keyboard. Context menus must also support secondary pointer activation and touch long-press.
- Provide visible focus feedback that is not clipped by the component's own decoration.
- Disabled controls must be skipped by traversal and ignore activation.
- Use conventional key behavior: Enter/Space for activation, arrow keys for related options and tabs, and Escape for dismissible overlays.
- Modal surfaces must keep focus within the active modal while open and restore focus to the invoking control when dismissed.
- Shared key-event observer nodes must not introduce additional keyboard-traversal stops around the actual interactive control.
- Do not create redundant nested focus targets or duplicate semantic actions.

### Semantics

- Expose meaningful labels, roles, enabled/selected/checked/expanded state, and actions.
- Decorative icons and visual-only content should not create noisy announcements.
- Errors and important asynchronous status changes should be announced appropriately.
- Do not rely on visual position or color as the only way to communicate state.

### Sizing, contrast, and motion

- Aim for a minimum 44 × 44 logical-pixel interactive target unless the platform or component context requires a documented exception.
- Support text scaling without clipping or hiding essential controls.
- Target WCAG AA contrast: at least 4.5:1 for normal text and 3:1 for large text and meaningful non-text UI indicators.
- Validate semantic foreground/background pairings for all built-in styles in both brightness modes and for custom palettes; custom palettes remain the application's responsibility to verify.
- Respect the platform reduced-animation preference through `LumenApp`; also allow applications to opt into reduced motion through theme configuration.
- Reduced motion should remove or minimize nonessential movement, not remove state feedback.

## 7. Responsive behavior

Components should work from narrow mobile widths through desktop layouts.

- Use incoming constraints rather than assuming the device's full screen size.
- Menus, popovers, dialogs, and sheets must remain inside the visible viewport and account for keyboard insets.
- Long overlay content must remain scrollable.
- Horizontal collections such as tabs and tables should provide an intentional overflow strategy (scrolling or caller-controlled layout), never accidental clipping.
- Resizable split layouts require bounded constraints along their split axis and must preserve configured minimum panel extents when space permits.
- Form controls must allow labels, helper text, prefixes, and suffixes to wrap or adapt without forcing overflow.
- `LumenField` defaults to vertical layout; responsive orientation switches at the theme's compact breakpoint using incoming constraints, not device size.
- Calendar day targets retain a 44 × 44 logical-pixel minimum; narrow viewports may scroll horizontally rather than compressing the seven-day grid.
- Tab labels may wrap when tabs share available width; dense tab bars should opt into horizontal scrolling.
- Do not use a breakpoint when normal Flutter constraints can solve the layout more robustly.

## 8. Overlays and navigation

Dialog, sheet, popover, tooltip, and menu components share visual surface primitives but retain behavior appropriate to their interaction model.

- Modal overlays must have a clear dismissal policy, accessible barrier labeling, and route-scoped semantics with a meaningful, configurable route label.
- Dialogs and sheets should handle short viewports and the software keyboard.
- Anchored overlays should position relative to their trigger, flip when vertical space is limited, align within horizontal viewport bounds, constrain to available space, and respond to viewport changes.
- Dismissal should restore focus when a meaningful trigger exists. Escape from an interactive hover-card preview returns focus to its trigger.
- Breadcrumbs communicate hierarchy and current location; pagination is controlled by the application and must not own data-fetching or routing state. Both should expose navigation semantics and remain usable on narrow layouts.
- Overlay transitions must use shared motion tokens and honor reduced motion.
- Avoid implementing separate, subtly incompatible focus and dismissal systems for each overlay.

## 9. Current component scope

The current package includes:

- **Foundations:** `LumenApp`, `LumenTheme`, `LumenThemeData`, color scheme, typography, spacing, radius, shadows, motion, and breakpoints.
- **Primitives:** Button, ButtonGroup, Toggle, ToggleGroup, Label, Badge, Card, Separator, Avatar, Skeleton, Spinner, Empty, Kbd, Alert, Progress, Toast, ToastRegion.
- **Forms:** Field, FieldGroup, InputGroup, TextField, TextArea, Checkbox, Radio, Switch, Slider.
- **Selection:** Select, Combobox, DropdownMenu.
- **Navigation:** Breadcrumb, Pagination, NavigationMenu, Menubar, ContextMenu, Command.
- **Overlays:** Dialog, Sheet, Popover, Tooltip, HoverCard.
- **Advanced:** Tabs, Accordion, Calendar, Table (controlled sorting, selection and pagination), Resizable, ScrollArea.

The example application is the visual and interaction reference for the current component set. Documentation must describe actual behavior and known limitations; do not document planned functionality as shipped.

## 10. Optional rendering extensions

Lumen's core package owns renderer-neutral material and surface contracts. Optional packages may implement those contracts without introducing reverse dependencies into core. `lumen_glass` is the first extension: it owns glass-specific settings and rendering while `lumen_flutter` remains usable on its own with its core surface fallback. See [the Glass engine architecture](packages/lumen_glass/ENGINE_ARCHITECTURE.md) for dependency direction, capability reporting, adapter boundaries, and fallback requirements.

## 11. Development and release strategy

Development proceeds in deliberate stages. The current active stage is core
package stabilization; `lumen_glass` development is temporarily paused until
that baseline is achieved.

1. **Core foundation and component quality:** maintain theme/token consistency, interaction behavior, accessibility, and responsive layouts in `lumen_flutter`.
2. **Core package readiness:** keep core metadata, exports, SDK constraints, archive contents, examples, tests, and documentation aligned.
3. **Core public API stabilization:** review migration-sensitive decisions and avoid speculative abstractions before 1.0.
4. **Optional extension continuation:** resume new `lumen_glass` feature work only after the core package reaches a stable baseline; preserve its existing dependency boundary and fallback behavior in the meantime.
5. **Platform qualification and tooling:** perform broader native qualification and consider optional developer tooling after core APIs and source organization are stable.

The CLI, additional runtime dependencies, and pub.dev publication are not prerequisites for the current component work.

### Maintainer validation checklist

Before a release, manually and automatically validate:

- Keyboard-only navigation and focus restoration.
- TalkBack and VoiceOver labels, roles, state, and announcements.
- Large text, narrow layouts, and software-keyboard interactions.
- Light/dark contrast across all seven styles and custom palettes.
- Reduced-motion behavior.
- Supported Flutter platforms and package archive contents.
- Public examples against the actual exported API.

The repository pins Flutter 3.47.1 stable in the root `.fvmrc`. FVM is the
supported project-level workflow and exposes `.fvm/flutter_sdk` for IDEs;
`.fvm/` remains machine-local. Developers with an existing Flutter 3.47.1
installation may use it directly after verifying `flutter --version`, without
adding a machine-specific path or symlink to source control. The active
development priority remains `lumen_flutter`; Glass validation is retained for
regression protection while new Glass feature work is paused.

Automated validation is configured for both packages and the Lumen Glass examples. Treat workflow results as a development quality gate, not as a substitute for native-device visual, accessibility, and performance qualification. Neither package has been published.

## 12. Non-goals for the current phase

- Recreating the Material or Cupertino design systems.
- Requiring a particular state-management solution.
- Shipping a mandatory animation or icon package.
- Providing a global singleton theme or hidden global component state.
- Building a CLI before the source-copy contract and component APIs are stable.
- Publishing a stable package before accessibility, compatibility, and archive review are complete.

## 13. Website and preview applications

The repository keeps application code separate from publishable packages:

- `apps/docs` owns the public Next.js App Router site, Fumadocs MDX content, shadcn/ui source primitives, navigation, component catalog, code examples, and static search data.
- `apps/previews` owns the internal Flutter Web preview runtime and depends on `lumen_flutter` through `../../packages/lumen_flutter`.
- `packages/lumen_flutter` remains independently publishable and has no website or preview runtime dependency.
- `packages/lumen_glass` and its feature work remain paused.

The docs site does not recreate Lumen widgets in React. Its preview hosts mount allowlisted Flutter scenes in one multi-view Flutter engine. The host passes versioned JSON-safe initial data; Dart validates it and renders each attached view with `View` and `ViewCollection`. Style and brightness updates use a typed browser event and retain scene-local interaction state.

The combined site is a static export under `/lumen/`, preserving `https://peshaladilshan.github.io/lumen/`. Flutter assets use `/lumen/flutter/`. The Pages workflow builds and validates pushes to `beta` and `main` and pull requests targeting those branches. Only a successful push build on `main` can deploy. Core validation remains a separate workflow.

Use pnpm from the repository root for docs tooling and the combined build. Flutter preview development and package validation remain ordinary Flutter projects with their own pubspecs. Generated output stays out of both publishable package archives.
