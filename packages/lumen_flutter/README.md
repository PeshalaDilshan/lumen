# lumen_flutter

A modern Flutter UI library with a custom design system. Lumen is built on Flutter's widget and rendering foundations without depending on Material or Cupertino widgets.

> **Development status:** Active pre-1.0 development. CI currently validates analysis, tests, and the package publish archive. The package has not been published; public APIs may change before 1.0.

## Installation

The package is being developed in this repository and is not yet presented as a stable pub.dev release. Add it as a local path dependency while developing:

```yaml
dependencies:
  lumen_flutter:
    path: ../packages/lumen_flutter
```

## Quick start

```dart
import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  runApp(
    LumenApp(
      theme: LumenThemeData.light(),
      darkTheme: LumenThemeData.dark(),
      home: const ExampleScreen(),
    ),
  );
}

class ExampleScreen extends StatelessWidget {
  const ExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: LumenButton(
        onPressed: () {},
        child: const Text('Get started'),
      ),
    );
  }
}
```

## Design system

Seven built-in styles are available: `Lumen`, `Slate`, `Mist`, `Ember`, `Sage`, `Mono`, and `Aurora`. Each style supports light and dark brightness.

```dart
final theme = LumenThemeData.fromStyle(
  style: LumenStyle.aurora,
  brightness: LumenBrightness.dark,
);
```

Use `LumenThemeData.light(colors: ...)` or `LumenThemeData.dark(colors: ...)` to provide a custom `LumenColorScheme`.

## Surface rendering

Lumen components can share a renderer-neutral `LumenMaterialDefinition`. The
core package supports solid surfaces and translucent surfaces with optional
backdrop blur. A specialized material such as glass can be handled by an
optional renderer; when no renderer is installed or it declines a material,
Lumen keeps the content usable with a core fallback.

```dart
LumenSurface(
  material: const LumenMaterialDefinition(
    type: LumenMaterialType.translucent,
    opacity: 0.72,
    blurSigma: 12,
    elevation: 1,
    borderRadius: BorderRadius.all(Radius.circular(16)),
  ),
  child: const Padding(
    padding: EdgeInsets.all(16),
    child: Text('Translucent surface'),
  ),
)
```

Set `surfaceRenderer` and `surfaceMaterial` on `LumenThemeData` to configure
the optional renderer and default material for components that expose a
surface. A component-level material overrides the theme default. Explicit
material shadows take priority over the theme elevation tier. Nullable
configuration can be removed with the corresponding `clear...` flags on
`copyWith` (for example, `clearSurfaceMaterial: true`).

## Component catalogue

### Foundations and primitives

- `LumenApp`, `LumenTheme`, `LumenThemeData`
- `LumenButton` — primary, secondary, outline, ghost and destructive variants
- `LumenButtonGroup` — responsive grouping for related actions
- `LumenLabel`, `LumenBadge`, `LumenCard`, `LumenSeparator`
- `LumenAvatar`, `LumenSkeleton`, `LumenSpinner`
- `LumenEmpty` — reusable no-results and empty-state composition
- `LumenResizable` — accessible horizontal or vertical split panes with draggable and keyboard-adjustable dividers
- `LumenScrollArea` — themed single-child scrolling with configurable scrollbar visibility and interaction
- `LumenKbd` — accessible keyboard keycap for shortcut hints
- `LumenCommand` — searchable, grouped command palette with keyboard navigation
- `LumenBreadcrumb` — responsive hierarchy navigation
- `LumenNavigationMenu` — composable horizontal or vertical navigation destinations
- `LumenMenubar` — application menu bar with keyboard navigation and focus restoration
- `LumenContextMenu` — secondary-click, long-press, and keyboard context actions

```dart
LumenMenubar(
  menus: [
    LumenMenubarMenu(
      label: const Text('File'),
      items: [
        LumenMenubarItem(
          label: const Text('New project'),
          shortcut: const Text('Ctrl+N'),
          onSelected: createProject,
        ),
        LumenMenubarItem(
          label: const Text('Delete project'),
          destructive: true,
          onSelected: deleteProject,
        ),
      ],
    ),
    LumenMenubarMenu(
      label: const Text('Edit'),
      items: [
        LumenMenubarItem(label: const Text('Undo'), onSelected: undo),
        LumenMenubarItem(label: const Text('Redo'), onSelected: redo),
      ],
    ),
  ],
)
```

Use Left/Right to move between top-level menus, Down/Enter/Space to open a menu, Up/Down to move through its actions, and Escape to close and restore focus. Disabled menu actions are skipped. The menubar does not own application commands or routing.

`LumenPagination` — controlled page navigation with compact page windows
- `LumenAlert` — standard and destructive contextual callouts
- `LumenProgress` — accessible determinate and indeterminate linear progress
- `LumenToast`, `LumenToastRegion` — caller-managed notification surfaces and stacking layout

### Shared utility components

Use `LumenSpinner` for short-running indeterminate operations, `LumenEmpty` for no-content and no-results states, and `LumenKbd` to document keyboard shortcuts. The spinner respects reduced-motion preferences; keycaps are display-only and do not create keyboard focus stops.

```dart
LumenEmpty(
  icon: const Text('✉'),
  title: const Text('No messages yet'),
  description: const Text('New conversations will appear here.'),
  action: LumenButton(onPressed: startMessage, child: const Text('New message')),
)

Row(children: const [Text('Open search'), LumenKbd(label: '⌘'), LumenKbd(label: 'K')])
```

### Command palette

`LumenCommand` is a searchable command surface that can be embedded inline or placed inside `LumenDialog` for modal presentation. It filters item labels and keywords, preserves group headings, skips disabled actions, and supports arrow-key focus movement. The caller owns route presentation and dismissal; provide `onEscape` when the surrounding surface should close on Escape.

```dart
LumenCommand(
  groups: [
    LumenCommandGroup(
      heading: 'Workspace',
      items: [
        LumenCommandItem(
          label: 'Create project',
          keywords: ['new', 'workspace'],
          shortcut: Row(children: const [LumenKbd(label: '⌘'), LumenKbd(label: 'N')]),
          onSelected: createProject,
        ),
        LumenCommandItem(label: 'Open settings', onSelected: openSettings),
      ],
    ),
  ],
  onEscape: closeCommandSurface,
)
```

### Navigation

`LumenBreadcrumb` displays a hierarchy of destinations. Each item accepts a widget label and an optional callback; mark the current destination with `current: true`. The trail scrolls horizontally when it cannot fit. `LumenPagination` is controlled by the parent and reports the requested page through `onPageChanged`; it does not fetch data or mutate application state. `LumenNavigationMenu` provides a layout for application destinations without owning routing or selection state. Set `selected: true` on the active item and handle navigation in `onPressed`.

```dart
LumenBreadcrumb(
  items: [
    LumenBreadcrumbItem(label: const Text('Projects'), onPressed: openProjects),
    LumenBreadcrumbItem(label: const Text('Design system'), onPressed: openDesignSystem),
    LumenBreadcrumbItem(label: const Text('Components'), current: true),
  ],
)

LumenPagination(
  page: currentPage,
  pageCount: totalPages,
  onPageChanged: (page) => setState(() => currentPage = page),
  showFirstLast: true,
)
```



```dart
LumenNavigationMenu(
  items: [
    LumenNavigationMenuItem(label: const Text('Overview'), selected: true, onPressed: openOverview),
    LumenNavigationMenuItem(label: const Text('Projects'), onPressed: openProjects),
    LumenNavigationMenuItem(label: const Text('Settings'), onPressed: openSettings),
  ],
)
```

`LumenContextMenu` opens on secondary click or long press and can also be opened from its keyboard-focusable trigger. It reuses the shared menu surface and focus behavior. The menu is anchored to the trigger (not the exact pointer location); disabled items are excluded from activation and traversal.

```dart
LumenContextMenu(
  child: const Text('Right-click or long-press this item'),
  items: [
    LumenContextMenuItem(
      label: const Text('Rename'),
      leading: const Text('✎'),
      onSelected: renameItem,
    ),
    LumenContextMenuItem(
      label: const Text('Delete'),
      destructive: true,
      onSelected: deleteItem,
    ),
  ],
)
```

### Modal overlays

`LumenDialog` and `LumenSheet` expose route-scoped semantics with configurable `semanticLabel` values. Supply a concise label that describes the purpose of the modal (for example, `Delete project` or `Account settings`) rather than relying on a generic route name. Both components keep long content scrollable and account for software-keyboard insets.

### Feedback and status

`LumenToast` provides a compact notification with optional description, leading content, action, and dismissal. `LumenToastRegion` stacks caller-provided toasts in an overlay `Stack`. These are presentation primitives: the application owns the queue, timeout policy, and removal of dismissed entries. Toasts announce through a live region by default; set `liveRegion: false` when the notification should not interrupt assistive technology.

```dart
Stack(
  children: [
    const Positioned.fill(child: YourPageContent()),
    LumenToastRegion(
      toasts: [
        LumenToast(
          title: const Text('Changes saved'),
          description: const Text('Your settings are up to date.'),
          leading: const Text('✓'),
          onDismiss: dismissToast,
        ),
      ],
    ),
  ],
)
```

`LumenAlert` accepts independent title, description, leading and custom-content slots. Set `liveRegion: true` only when an alert is inserted or updated in response to an event that should be announced. `LumenProgress` accepts a value from `0.0` to `1.0` for determinate work, or `null` when completion is unknown. Determinate progress exposes its percentage through semantics; indeterminate progress does not expose a fabricated percentage.

```dart
LumenAlert(
  title: const Text('Changes saved'),
  description: const Text('Your profile has been updated.'),
)

LumenProgress(
  value: 0.68,
  semanticLabel: 'Upload progress',
)

LumenProgress(
  value: null,
  semanticLabel: 'Loading account data',
)
```

### Form and selection

- `LumenField`, `LumenFieldGroup` — composable field layout with vertical, horizontal and responsive orientations
- `LumenTextField`, `LumenTextArea`
- `LumenInputGroup`, `LumenInputGroupAddon` — shared input surface with leading, trailing, header and footer slots
- `LumenCheckbox`, `LumenRadio<T>`, `LumenSwitch`, `LumenToggle`
- `LumenToggleGroup` — layout for related toggle controls
- `LumenSlider` — keyboard- and screen-reader-accessible range input
- `LumenSelect<T>`, `LumenCombobox<T>`, `LumenDropdownMenu<T>`
- `LumenBreadcrumb`, `LumenPagination`, `LumenNavigationMenu`, `LumenMenubar`, `LumenContextMenu`, `LumenResizable`


A toggle is a two-state button rather than a switch: use it for toolbar actions and view modes. A toggle group only arranges its children; it does not own selection state or impose a single-/multi-select policy. `LumenSlider` is controlled through `value` and `onChanged`, supports optional discrete `divisions`, arrow-key increments, and Home/End boundaries.

```dart
LumenToggle(
  value: isGridView,
  onChanged: (value) => setState(() => isGridView = value),
  variant: LumenToggleVariant.outline,
  child: const Text('Grid view'),
)

LumenToggleGroup(
  semanticLabel: 'Text formatting',
  children: [
    LumenToggle(value: isBold, onChanged: onBoldChanged,
      child: const Text('Bold')),
    LumenToggle(value: isItalic, onChanged: onItalicChanged,
      child: const Text('Italic')),
  ],
)

LumenSlider(
  value: volume,
  min: 0,
  max: 100,
  divisions: 20,
  semanticLabel: 'Volume',
  valueLabelBuilder: (value) => '${value.round()} percent',
  onChanged: (value) => setState(() => volume = value),
)
```

Text fields accept optional external controllers and focus nodes. When either is replaced during the widget's lifetime, Lumen detaches from the previous object and uses the new one. Internally created objects are disposed by the field; externally supplied objects remain owned by the caller.

### Input and action composition

`LumenInputGroup` owns a shared border and focus treatment around one primary control. Use `showDecoration: false` on the embedded `LumenTextField` or `LumenTextArea` to avoid nested borders. Addons are independent widgets, so they can contain text, icons or custom actions.

```dart
LumenInputGroup(
  leading: const LumenInputGroupAddon(child: Text('https://')),
  trailing: const LumenInputGroupAddon(child: Text('.com')),
  child: const LumenTextField(
    label: 'Website address',
    showLabel: false,
    showDecoration: false,
    placeholder: 'example',
  ),
)

LumenButtonGroup(
  semanticLabel: 'Document actions',
  children: [
    LumenButton(onPressed: () {}, child: const Text('Save')),
    LumenButton(
      variant: LumenButtonVariant.outline,
      onPressed: () {},
      child: const Text('Preview'),
    ),
  ],
)
```

Horizontal button groups wrap when space is constrained. Use `LumenButtonGroupOrientation.vertical` for stacked actions. The group controls layout only; each button retains its own focus, semantics and activation behavior. Disabling an input group's visual state does not disable its child; disable the child control through its own API as well.

### Form composition

Use `LumenField` to compose a visible label, supporting description, control and validation message without forcing the control implementation to own the surrounding layout. The control remains responsible for its own accessible name.

```dart
LumenFieldGroup(
  children: [
    LumenField(
      label: const Text('Email address'),
      description: const Text('Used for account notifications.'),
      isRequired: true,
      child: LumenTextField(
        label: 'Email address',
        showLabel: false,
        placeholder: 'you@example.com',
        keyboardType: TextInputType.emailAddress,
      ),
    ),
    LumenField(
      label: const Text('Display name'),
      orientation: LumenFieldOrientation.responsive,
      error: const Text('Choose a name with at least 3 characters.'),
      child: LumenTextField(
        label: 'Display name',
        showLabel: false,
        placeholder: 'Your name',
      ),
    ),
  ],
)
```

`LumenFieldOrientation.vertical` is the default. Use `horizontal` for a fixed side-by-side layout, or `responsive` to switch to horizontal when the available width reaches the theme's compact breakpoint (600 logical pixels by default). For controls such as `LumenTextField` that render their own label, keep the label for semantics and set `showLabel: false` to avoid displaying it twice. Set `isDisabled` for the label treatment and disable the child control through its own API.

### Overlays

- `LumenDialog.show<T>()`
- `LumenSheet.show<T>()` with bottom, left and right presentation
- `LumenPopover` — anchored panel that flips above its trigger and aligns within viewport bounds
- `LumenTooltip`, `LumenHoverCard` — compact, non-interactive contextual hints
- `LumenHoverCard` — delayed rich previews with interactive content

`LumenHoverCard` opens after a short hover or keyboard-focus delay. The preview stays open while the pointer moves from its trigger into the panel, and Escape dismisses it. Use `LumenTooltip` for short, non-interactive labels.

```dart
LumenHoverCard(
  trigger: const Text('View project details'),
  content: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: const [
      Text('Project Atlas'),
      SizedBox(height: 8),
      Text('A collaborative workspace for product teams.'),
    ],
  ),
)
```

### Scroll areas

`LumenScrollArea` provides a themed scrollbar around finite content. It owns a scroll controller when one is not supplied and supports vertical or horizontal scrolling, content padding, custom physics, and automatic, always-visible, or hidden scrollbar thumbs.

```dart
SizedBox(
  height: 180,
  child: LumenScrollArea(
    padding: const EdgeInsets.all(12),
    scrollbarVisibility: LumenScrollbarVisibility.always,
    showTrack: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < 20; index++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Scrollable item ${index + 1}'),
          ),
      ],
    ),
  ),
)
```

This component uses a `SingleChildScrollView` and is intended for finite content. For large or lazily built collections, use Flutter's `ListView` or `CustomScrollView` with `RawScrollbar` instead.

### Resizable layouts

`LumenResizable` lays out two panels along a horizontal or vertical axis. Use `ratio` with `onChanged` for controlled sizing, or `initialRatio` for internal sizing. Minimum extents are measured in logical pixels and the parent must provide a finite size along the split axis. The divider supports pointer dragging, arrow-key adjustment, Home/End boundaries, and semantic increase/decrease actions.

```dart
LumenResizable(
  first: const Center(child: Text('Navigation panel')),
  second: const Center(child: Text('Main workspace')),
  initialRatio: 0.28,
  minFirstExtent: 180,
  minSecondExtent: 320,
)
```

### Advanced components

#### Tabs

```dart
LumenTabs(
  tabs: [
    LumenTabItem(
      label: const Text('Overview'),
      content: const Text('Overview content'),
    ),
    LumenTabItem(
      label: const Text('Activity'),
      content: const Text('Activity content'),
    ),
  ],
  onChanged: (index) {},
)
```

Use `selectedIndex` with `onChanged` for controlled selection, or `initialIndex` for internal state. Disabled tabs are skipped by keyboard navigation. Tab headers support visible focus feedback, arrow-key movement, and Home/End navigation. Set `isScrollable: true` when labels cannot comfortably fit the available width; labels can wrap when tabs share the available space.

#### Accordion

```dart
LumenAccordion(
  items: [
    LumenAccordionItem(
      title: const Text('Section title'),
      content: const Text('Expanded content'),
    ),
  ],
  allowMultiple: false,
)
```

Set `allowMultiple: true` to permit several expanded sections. `expandedIndexes` and `onChanged` provide controlled expansion. Accordion headers support keyboard activation and visible focus feedback.

#### Calendar

```dart
LumenCalendar(
  selectedDate: selectedDate,
  minimumDate: DateTime(2025),
  maximumDate: DateTime(2030),
  onChanged: (date) => setState(() => selectedDate = date),
)
```

The calendar supports date bounds, configurable first weekday, a custom `isDateEnabled` predicate, keyboard activation, visible focus feedback, and 44 × 44 logical-pixel date targets. On narrow layouts it scrolls horizontally rather than shrinking day targets below the minimum size. Date semantics expose a full spoken date and identify today. A non-null `selectedDate` or a supplied `onChanged` opts into controlled selection. To represent an explicitly empty controlled value, set `isControlled: true` with `selectedDate: null`. In uncontrolled mode (no selected date, callback, or explicit controlled flag), the calendar manages its own selection and uses `initialDate` as its starting value.

#### Table

```dart
LumenTable(
  columns: const [
    LumenTableColumn(label: Text('Name'), sortable: true),
    LumenTableColumn(
      label: Text('Amount'),
      numeric: true,
      sortable: true,
    ),
  ],
  rows: rows,
  sortColumnIndex: sortColumnIndex,
  sortAscending: sortAscending,
  onSort: (sort) {
    setState(() {
      sortColumnIndex = sort.columnIndex;
      sortAscending = sort.ascending;
      // Reorder your source data using your own data model.
    });
  },
  selectedRows: selectedRows,
  onSelectionChanged: (value) => setState(() => selectedRows = value),
  page: page,
  rowsPerPage: 10,
  onPageChanged: (value) => setState(() => page = value),
)
```

Sorting is controlled: mark sortable columns and handle `onSort` by reordering your source data, then update the sort indicator state. Selection is also controlled and uses indexes from the complete `rows` list, even when pagination is active. Pagination slices the supplied rows locally and reports page changes; it does not fetch data. Interactive rows retain keyboard activation and visible focus. Each row must provide one cell per column. Fixed-width and flexible columns are supported; the table scrolls horizontally when its minimum content width exceeds its constraints.

## Accessibility and input

- Buttons, interactive cards, menu items, breadcrumb destinations, and pagination controls support keyboard focus and activation with visible focus feedback.
- Dialog and sheet content is placed in a scroll view to remain usable in short viewports. Their route semantics expose a configurable label; provide a task-specific `semanticLabel` when presenting either modal. Prefer content that sizes itself naturally; avoid placing vertical `Expanded` or `Flexible` children directly inside their scrollable content.
- Checkbox, radio, switch, and toggle controls support keyboard activation, visible focus feedback, and a minimum 44 × 44 logical-pixel hit area. Sliders support arrow-key adjustment, Home/End boundaries, and semantic increase/decrease actions. Radio controls also move focus with arrow keys; keep related radio options together in focus traversal order.
- Text fields expose their label, helper/error hint, enabled, read-only, and obscured state through semantics. Error messages are announced as live-region updates.
- Selection menus constrain their width and height to the available viewport, account for the on-screen keyboard, and restore focus to the trigger when dismissed.
- Buttons, menu items, and form controls expose enabled and selected state through Flutter semantics; text labels are merged with their control.
- Calendar, tabs, accordion, interactive table rows, navigation menus, context menus, and resizable split dividers provide keyboard interaction appropriate to each component.
- Use meaningful labels for icon-only actions and verify contrast when supplying custom color schemes.
- `LumenApp` respects the platform's reduced-animation accessibility preference. Set `reduceMotion: true` in `LumenThemeData` to disable theme-driven transitions explicitly.

Accessibility support is an ongoing part of development. Validate the actual experience with keyboard-only navigation, TalkBack/VoiceOver, large text, and high-contrast custom palettes before shipping an application.

## Interactive gallery

Run the example application from `packages/lumen_flutter/example` to explore component states, styles, brightness modes, overlays and advanced components.

```sh
cd packages/lumen_flutter/example
flutter pub get
flutter run
```

## Development

From the package directory:

```sh
flutter pub get
flutter analyze
flutter test
```

## Principles

- No Material or Cupertino widget dependencies in core.
- No mandatory runtime dependencies beyond Flutter.
- Theme tokens and custom palettes are first-class.
- Keyboard, focus and screen-reader support are designed into components.
- Motion respects both the platform's reduced-animation preference and the theme's reduced-motion setting.

## Package requirements and validation

The package declares Dart `>=3.4.0 <4.0.0` and Flutter `>=3.22.0`. It has no mandatory runtime dependencies beyond Flutter. The repository workflow uses Flutter 3.47.1 for automated package validation.

## Publishing

The package has not been published. Review [PUBLISHING.md](PUBLISHING.md) before preparing a pub.dev release. A successful archive dry-run is a validation step, not authorization to publish; API, accessibility, compatibility, and release review are still required.

## License

MIT. See [LICENSE](LICENSE). The package includes its own license file so the published archive carries the license alongside the package sources.
