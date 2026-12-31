# lumen_flutter

**Build Flutter interfaces that feel like your product — not like Material.**

Lumen is a Flutter-native design system: composable components, semantic
theme tokens, and accessible interactions, built on Flutter's widget and
rendering foundations without depending on Material or Cupertino widgets.
Pick one of seven built-in styles, or define your own color scheme, and
every component follows.

[**Live gallery**](https://peshaladilshan.github.io/lumen/) ·
[pub.dev](https://pub.dev/packages/lumen_flutter) ·
[API reference](https://pub.dev/documentation/lumen_flutter/latest/) ·
[GitHub](https://github.com/PeshalaDilshan/lumen)

## Install

```sh
flutter pub add lumen_flutter
```

## Why Lumen

- **Your design language, not a platform costume.** Seven complete styles —
  Lumen, Slate, Mist, Ember, Sage, Mono and Aurora — each in light and dark,
  plus custom color schemes through semantic tokens.
- **Flutter-native, dependency-light.** No Material or Cupertino widget
  dependencies, and no mandatory runtime dependencies beyond Flutter.
- **Composable, caller-owned state.** Components expose explicit state and
  callbacks; your app keeps routing, data and persistence.
- **Accessibility designed in.** Keyboard navigation, visible focus,
  semantics, live regions and reduced-motion handling are part of the
  components, not an afterthought.
- **Surfaces beyond flat cards.** Solid and translucent surfaces with
  optional backdrop blur through a renderer-neutral material definition.
- **The full app surface.** Forms, overlays, navigation, command palette,
  data table, calendar, carousel, tabs, toasts and more — see the
  [live gallery](https://peshaladilshan.github.io/lumen/).

> **Status:** `0.2.1`, active pre-1.0 development. Public APIs may evolve
> before 1.0. Requires Flutter `>=3.47.1` and Dart `>=3.4.0 <4.0.0`.
> Supports Android, iOS, Linux, macOS, Web and Windows.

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
- `LumenSplitButton<T>` — primary action with related menu actions
- `LumenStepper`, `LumenStep` — controlled, keyboard-operable workflow steps
- `LumenLink` — theme-aware link-like action with caller-owned activation and link semantics
- `LumenIconButton` — icon-only action requiring an explicit semantic label
- `LumenButtonGroup` — responsive grouping for related actions
- `LumenCollapsible` — a keyboard-operable standalone disclosure with controlled or local expansion state
- `LumenItem` and composable media/content/action slots for responsive list rows
- `LumenLabel`, `LumenBadge`, `LumenCard`, `LumenSeparator`
- `LumenAvatar`, `LumenSkeleton`, `LumenSpinner`
- `LumenAvatarGroup` — overlapping avatars with an accessible overflow count
- `LumenEmpty` — reusable no-results and empty-state composition
- `LumenResizable` — accessible horizontal or vertical split panes with draggable and keyboard-adjustable dividers
- `LumenResponsiveContainer`, `LumenAspectRatio` — constraint-driven layout primitives for bounded content and media surfaces
- `LumenResponsiveBuilder` — constraint-driven replacement for viewport media-query hooks; configure `LumenBreakpoints(compact: 768)` for a 768-pixel mobile boundary
- `LumenConnection` — transport-neutral connection coordinator with named channels, request/reply messages, lifecycle state, timeout handling, and bounded reconnects for application data and development tooling
- `LumenConnectionBinding<T>` — opt-in `ValueListenable<T?>` bridge for mapping targeted connection messages to controlled component values and optionally publishing user changes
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
- `LumenAsyncValue<T>`, `LumenAsyncBuilder<T>` — caller-owned async state with composable idle, loading, data, and error UI
- `LumenProgress` — accessible determinate linear progress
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

### Core composition additions

The core package also includes source-owned primitives for common application
workflows:

- `LumenAutocomplete<T>` filters caller-provided options and reports the
  selected value without owning application data.
- `LumenCallout` and `LumenConfirmationAction` cover inline feedback and
  explicit destructive confirmation using existing semantic tokens and dialog
  primitives.
- `LumenDataList<T>` renders explicit loading, ready, empty, and error states
  from `LumenDataState<List<T>>`; it does not fetch or cache data.
- `LumenDrawer` with `LumenDrawerController` provides caller-owned side-panel
  state, modal dismissal, Escape handling, and focus containment.
- `LumenFileField` is renderer-neutral: applications supply the platform file
  picker callback and retain ownership of the selected file representation.
- `LumenFilterBar<T>`, `LumenLegend`, `LumenGrid`, `LumenPanelGroup`, and
  `LumenTreeView<T>` provide controlled filtering, visualization labels,
  constraint-aware layout, panel composition, and hierarchical selection.
- `LumenFocusTrap`, `LumenKeyboardShortcut`, `LumenCommandDialog`, and
  `LumenSelectionModel<T>` provide reusable interaction contracts without
  installing global shortcuts, routing, or a state-management framework.

These APIs are intentionally composable and open-code: application state,
navigation, persistence, data fetching, and platform integrations remain
outside the components.

### Metrics and content

- `LumenProgressRing` — determinate circular progress with an accessible label and percentage
- `LumenStat`, `LumenStatGroup`, `LumenStatChange` — theme-token metric cards and explicit trend semantics
- `LumenTimeline`, `LumenTimelineItem` — chronological content with optional timestamps and indicators
- `LumenCodeBlock`, `LumenCodeBlockHeader` — selectable code with optional language and action slots
- `LumenColorSwatchGroup<T>` — controlled color choice with named options, semantics, and arrow-key navigation

```dart
LumenStatGroup(
  children: [
    LumenStat(
      label: const Text('Active users'),
      value: const Text('1,284'),
      change: const LumenStatChange(
        direction: LumenStatChangeDirection.increase,
        semanticLabel: 'Increased by 8 percent',
        child: Text('8%'),
      ),
      description: const Text('compared with last month'),
    ),
  ],
)

LumenTimeline(
  children: const [
    LumenTimelineItem(
      title: Text('Project created'),
      timestamp: Text('Today'),
      description: Text('Workspace setup started.'),
    ),
    LumenTimelineItem(
      title: Text('First release'),
      timestamp: Text('Yesterday'),
      isLast: true,
    ),
  ],
)

const LumenCodeBlock(
  language: 'dart',
  code: 'final greeting = "Hello, Lumen";',
)

LumenColorSwatchGroup<String>(
  semanticLabel: 'Accent color',
  options: const [
    LumenColorSwatchOption(
      value: 'blue',
      color: Color(0xFF2563EB),
      label: 'Blue',
    ),
    LumenColorSwatchOption(
      value: 'green',
      color: Color(0xFF15803D),
      label: 'Green',
    ),
  ],
  value: selectedColor,
  onChanged: (value) => setState(() => selectedColor = value),
)
```

`LumenColorSwatchGroup` keeps selection controlled by its parent; arrow keys move between enabled options. `LumenCodeBlock` uses Flutter's selectable-text interaction, and callers own any action widgets supplied in its header.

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

`LumenCollapsible` is intended for a single disclosure outside a grouped `LumenAccordion`. Set `expanded` to control it from the parent; omit it to use `initiallyExpanded` and local state. In controlled mode, `onChanged` reports a requested value and the parent must update `expanded`. It adapts the standalone disclosure pattern from [shadcn/ui](https://github.com/shadcn-ui/ui/blob/main/apps/v4/registry/new-york-v4/ui/collapsible.tsx) to Lumen focus, spacing, and motion tokens.

`LumenItemGroup` composes responsive `LumenItem` rows from media, content, title, description, and action slots. An item can be activated as a whole; when its actions need independent focus, keep the item itself non-interactive. The composition follows [shadcn/ui's Item family](https://github.com/shadcn-ui/ui/blob/main/apps/v4/registry/new-york-v4/ui/item.tsx) with Lumen-owned surfaces, semantics, and spacing.

```dart
LumenItemGroup(
  children: [
    LumenItem(
      onPressed: openAccount,
      child: Row(
        children: [
          const LumenItemMedia(child: Text('A')),
          const Expanded(
            child: LumenItemContent(
              children: [
                LumenItemTitle(child: Text('Account')),
                LumenItemDescription(
                  child: Text('Manage profile settings.'),
                ),
              ],
            ),
          ),
          const LumenItemActions(
            children: [LumenBadge(child: Text('Active'))],
          ),
        ],
      ),
    ),
    const LumenItemSeparator(indent: 52),
  ],
)
```

`LumenAvatarGroup` constrains each avatar to a consistent size, overlaps the visible members, and replaces excess members with a labeled count.

```dart
LumenAvatarGroup(
  avatars: const [
    LumenAvatar(child: Text('AL')),
    LumenAvatar(child: Text('BK')),
    LumenAvatar(child: Text('CM')),
    LumenAvatar(child: Text('DN')),
    LumenAvatar(child: Text('ET')),
  ],
  maxVisible: 3,
  semanticLabel: 'Project contributors',
)
```

`LumenCard` can be composed from `LumenCardHeader`, `LumenCardTitle`, `LumenCardDescription`, `LumenCardContent`, and `LumenCardFooter`. Set the outer card's `padding` to zero when using the inset slots. The footer wraps actions when space is constrained. This follows the composable [shadcn/ui card pattern](https://ui.shadcn.com/docs/components/card) while retaining Lumen theme tokens.

```dart
LumenCard(
  padding: EdgeInsets.zero,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      LumenCardHeader(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            LumenCardTitle(child: Text('Project settings')),
            LumenCardDescription(
              child: Text('Manage your workspace preferences.'),
            ),
          ],
        ),
        action: LumenButton(
          onPressed: openProjectMenu,
          variant: LumenButtonVariant.ghost,
          child: const Text('More'),
        ),
      ),
      const LumenCardContent(child: Text('Card content')),
      LumenCardFooter(
        actions: [
          LumenButton(
            onPressed: cancel,
            variant: LumenButtonVariant.outline,
            child: const Text('Cancel'),
          ),
          LumenButton(onPressed: save, child: const Text('Save')),
        ],
      ),
    ],
  ),
)
```

`LumenSidebar` is a bounded navigation layout with independently scrollable content and pinned header/footer slots. The application owns responsive presentation and collapse state; `LumenSidebarItem` keeps selection controlled and exposes disabled/selected semantics. This adapts the [shadcn/ui sidebar composition](https://github.com/shadcn-ui/ui/blob/main/apps/v4/registry/new-york-v4/ui/sidebar.tsx) without browser persistence or global shortcut side effects.

```dart
Row(
  children: [
    LumenSidebar(
      header: const LumenSidebarHeader(child: Text('Workspace')),
      content: LumenSidebarContent(
        child: LumenSidebarGroup(
          children: [
            const LumenSidebarGroupLabel(child: Text('Projects')),
            LumenSidebarMenu(
              children: [
                LumenSidebarItem(
                  label: const Text('Overview'),
                  selected: true,
                  onPressed: openOverview,
                ),
                LumenSidebarItem(
                  label: const Text('Settings'),
                  onPressed: openSettings,
                ),
              ],
            ),
          ],
        ),
      ),
      footer: const LumenSidebarFooter(child: Text('Signed in')),
    ),
    const Expanded(child: YourPageContent()),
  ],
)
```

### Modal overlays

`LumenDialog` and `LumenSheet` expose route-scoped semantics with configurable `semanticLabel` values. Supply a concise label that describes the purpose of the modal (for example, `Delete project` or `Account settings`) rather than relying on a generic route name. Both components keep long content scrollable and account for software-keyboard insets.

For custom dialog content, use `LumenDialogHeader`, `LumenDialogTitle`, `LumenDialogDescription`, and `LumenDialogFooter` to keep heading, supporting text, and wrapping action layouts consistent with the [shadcn/ui dialog composition](https://github.com/shadcn-ui/ui/blob/main/apps/v4/registry/new-york-v4/ui/dialog.tsx).

`LumenAlertDialog.show` presents a response-oriented dialog that cannot be dismissed by tapping outside it. Compose its title, description, optional media/content, and action buttons; action callbacks own the operation and closing the route. Its composition follows the [shadcn/ui Alert Dialog pattern](https://ui.shadcn.com/docs/components/alert-dialog) and [upstream source](https://github.com/shadcn-ui/ui/blob/main/apps/v4/registry/new-york-v4/ui/alert-dialog.tsx), reimplemented with Flutter-native widgets and Lumen tokens.

```dart
LumenAlertDialog.show<void>(
  context: context,
  builder: (dialogContext) => LumenAlertDialog(
    title: const Text('Delete project?'),
    description: const Text('This action cannot be undone.'),
    actions: [
      LumenAlertDialogCancel(
        onPressed: () => Navigator.of(dialogContext).pop(),
        child: const Text('Cancel'),
      ),
      LumenAlertDialogAction(
        onPressed: deleteProject,
        variant: LumenButtonVariant.destructive,
        child: const Text('Delete'),
      ),
    ],
  ),
);
```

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
```

### Form and selection

- `LumenField`, `LumenFieldGroup` — composable field layout with vertical, horizontal and responsive orientations
- `LumenValidationResult` — immutable valid/invalid state with an optional application-owned error code
- `LumenTextField`, `LumenTextArea`, `LumenPasswordField`
- `LumenNumberField` — parsed numeric input with optional decimal and range constraints
- `LumenDateField` — ISO `yyyy-MM-dd` input with parsed dates and optional range constraints
- `LumenCurrencyField`, `LumenTimeField`, `LumenDateTimeField` — parsed formatted-value inputs with caller-owned formatting policy
- `LumenPhoneField` — locale-neutral phone input with normalized callback values
- `LumenForm`, `LumenFormController` — application-owned form boundary and field-result store
- `LumenOtpField` — digit-only one-time codes with configurable length
- `LumenSearchField` — controlled search query with an accessible clear action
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

`LumenPasswordField` composes `LumenTextField` with a keyboard-operable visibility control. It forwards controller/focus-node ownership and validation callbacks to the underlying field.

`LumenOtpField` composes the standard text field with digit-only input and a
configurable maximum code length. `LumenSearchField` is controlled: provide the
current `value` and update it from `onChanged`; it owns its internal editing
controller and exposes semantic labels for both the field and clear action.

```dart
LumenOtpField(
  codeLength: 6,
  label: 'Verification code',
  onChanged: (code) => setState(() => verificationCode = code),
)

LumenSearchField(
  value: query,
  semanticLabel: 'Search projects',
  clearSemanticLabel: 'Clear project search',
  onChanged: (value) => setState(() => query = value),
  onSubmitted: (value) => searchProjects(value),
)
```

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

Use `LumenValidationResult.invalid('Message', code: 'optional-code')` for
structured validation on `LumenField`, `LumenTextField`, and `LumenTextArea`.
An explicit `error` or `errorText` remains higher priority when both are
provided; a valid result renders no error message.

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

#### Carousel

`LumenCarousel` uses Flutter's `PageView`, requires a finite `height`, and announces the current slide through semantics. It owns a `PageController` when omitted; a supplied controller remains caller-owned and can drive `LumenCarouselControl` and `LumenCarouselIndicator`. The pattern follows [shadcn/ui's carousel](https://github.com/shadcn-ui/ui/blob/main/apps/v4/registry/new-york-v4/ui/carousel.tsx), using SDK-native paging instead of a runtime carousel dependency.

```dart
LumenCarousel(
  height: 220,
  semanticLabel: 'Featured projects',
  onPageChanged: (page) => setState(() => currentPage = page),
  children: [
    LumenCarouselSlide(
      position: 1,
      total: 2,
      child: const LumenCard(child: Text('Project one')),
    ),
    LumenCarouselSlide(
      position: 2,
      total: 2,
      child: const LumenCard(child: Text('Project two')),
    ),
  ],
)
```

`LumenCarouselIndicator` expects a valid zero-based `page`, a non-negative `pageCount`, and an `onPageChanged` callback. Use the `PageController` to synchronize its page changes and to build previous/next controls with `LumenCarouselControl`.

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

`LumenDatePicker` presents the calendar in a dialog and is controlled through
`selectedDate` and `onChanged`; a null selection is valid. Supply
`dateLabelBuilder` to format the trigger label for the application's locale.

```dart
LumenDatePicker(
  selectedDate: selectedDate,
  initialDate: DateTime.now(),
  minimumDate: DateTime(2025),
  maximumDate: DateTime(2030),
  dateLabelBuilder: (date) => date == null
      ? 'Choose a date'
      : '${date.month}/${date.day}/${date.year}',
  onChanged: (date) => setState(() => selectedDate = date),
)
```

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
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
dart pub publish --dry-run
```

The repository root pins Flutter 3.47.1 stable in `.fvmrc`. When FVM is
installed, run these commands through `fvm` so the package and its example use
the project SDK. See the [repository SDK setup](../../README.md#flutter-sdk-setup)
for VS Code, Android Studio, and existing global SDK guidance.

### Porting semantic web tokens

For a semantic shadcn-style token system with a mobile boundary at 768 CSS
pixels, provide the values through `LumenThemeData` and use
`LumenResponsiveBuilder` instead of a React viewport subscription:

```dart
final lightTheme = LumenThemeData.light(
  breakpoints: const LumenBreakpoints(compact: 768),
  colors: const LumenColorScheme(
    background: Color(0xFFF8F7FB),
    foreground: Color(0xFF18181B),
    surface: Color(0xFFFFFFFF),
    surfaceForeground: Color(0xFF18181B),
    primary: Color(0xFF6D49D8),
    primaryForeground: Color(0xFFFFFFFF),
    secondary: Color(0xFFF1F0F5),
    secondaryForeground: Color(0xFF30303A),
    muted: Color(0xFFF4F3F6),
    mutedForeground: Color(0xFF6F6D76),
    accent: Color(0xFFEAF8F5),
    accentForeground: Color(0xFF28695F),
    destructive: Color(0xFFE5484D),
    destructiveForeground: Color(0xFFFFFFFF),
    border: Color(0xFFE5E2EA),
    input: Color(0xFF8C8994),
    focus: Color(0xFF8B68E8),
  ),
);

LumenResponsiveBuilder(
  builder: (context, size) {
    final isMobile = size == LumenWindowSize.compact;
    return isMobile ? const MobileNavigation() : const DesktopNavigation();
  },
)
```

The CSS `@import`, Tailwind directives, selectors, browser transitions, and
OKLCH declarations remain web implementation details. Keep application-only
tokens such as chart series and sidebar variants in the application theme until
multiple Lumen components have a real shared consumer for them.

### Connection channels

`LumenConnection` keeps networking outside individual widgets. Supply a
platform-appropriate `LumenConnectionTransport` from the application or an
optional tooling package, then use separate channel names for each concern:

```dart
await connection.connect();

final response = await connection.request(
  channel: 'data',
  type: 'students.list',
  payload: const {'schoolId': 'primary'},
);

connection.messages
    .where((message) => message.channel == 'tooling')
    .listen(handleToolingMessage);
```

Recommended channel ownership is `data` for application synchronization and
`tooling` for inspectors or development servers. The core package intentionally does not
choose `dart:io`, browser WebSocket APIs, or a third-party transport package;
those adapters can target the platform where the application runs while the
same envelopes and lifecycle behavior remain shared.

Bindings are opt-in and remain outside component implementations:

```dart
final selectedPage = LumenConnectionBinding<int>(
  connection: connection,
  channel: 'data',
  target: 'students-pagination',
  decode: (message) => message.payload['page']! as int,
  encode: (page) => {'page': page},
  messageType: 'page.changed',
  initialValue: 1,
);

selectedPage.start();
// Pass selectedPage.value and selectedPage.setValue to the controlled UI.
```

The binding does not connect the transport or persist data. Dispose or stop it
with the same lifecycle as the screen or controller that owns it.

## Principles

- No Material or Cupertino widget dependencies in core.
- No mandatory runtime dependencies beyond Flutter.
- Theme tokens and custom palettes are first-class.
- Keyboard, focus and screen-reader support are designed into components.
- Motion respects both the platform's reduced-animation preference and the theme's reduced-motion setting.

## Package requirements and validation

The package declares Dart `>=3.4.0 <4.0.0` and Flutter `>=3.47.1`. It has no mandatory runtime dependencies beyond Flutter. CI validates it with Flutter 3.47.1 on the stable channel.

## Publishing

Version `0.2.0` is the current release candidate; the package has not yet
been published to pub.dev. Review [PUBLISHING.md](PUBLISHING.md) for the
remaining release gates and the exact validation steps. A successful archive
dry-run is necessary but does not replace API, accessibility, platform,
compatibility, or maintainer release review.

## License

MIT. See [LICENSE](LICENSE). The package includes its own license file so the published archive carries the license alongside the package sources.
