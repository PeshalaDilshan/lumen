# Lumen Core 200-API Catalog

## Public API audit

Audited on 2026-12-25 from `packages/lumen_flutter/lib/lumen_flutter.dart`
and every file it exports.

| Measure | Current |
| --- | ---: |
| Exported public source files | 104 |
| `Lumen*` declarations reachable through the public barrel | 200 |
| Component declarations | 172 |
| Foundation declarations | 20 |
| Material declarations | 3 |
| Rendering declarations | 5 |
| Net-new declarations needed to reach 200 | 0 |

The declaration count is mechanical and includes public enums and composable
part classes reachable through the public barrel. The current audit found 200
unique declarations and classifies each exported declaration as an intentional
application-facing widget, configuration type, state model, renderer-neutral
contract, or composable part. Enum values, private helpers, and
implementation-only types are not counted. The count was verified with the
barrel-driven declaration script used during development.

### Delivered expansion additions

The final expansion added the following 22 declarations to the previous
checkpoint:

`LumenAutocompleteOption`, `LumenAutocomplete`, `LumenCalloutVariant`,
`LumenCallout`, `LumenConfirmationAction`, `LumenDataList`,
`LumenDrawerController`, `LumenDrawer`, `LumenFileField`, `LumenFilter`,
`LumenFilterBar`, `LumenFocusTrap`, `LumenGrid`, `LumenKeyboardShortcut`,
`LumenLegendItem`, `LumenLegend`, `LumenPanel`, `LumenPanelGroup`,
`LumenTreeNode`, `LumenTreeView`, `LumenCommandDialog`, and
`LumenSelectionModel`.

The current breakdown is 172 component declarations, 20 foundation
declarations, 3 material-contract declarations, and 5 rendering-contract
declarations. `LumenDrawerController` is included in the component total
because it is the caller-owned controller for the drawer widget; no generic
registry or global state layer was added.

## Current public inventory

### Foundation and application

`LumenApp`, `LumenTheme`, `LumenThemeMode`, `LumenThemeData`, `LumenStyle`,
`LumenBrightness`, `LumenColorScheme`, `LumenTypography`, `LumenSpacing`,
`LumenRadius`, `LumenShadows`, `LumenMotion`, `LumenBreakpoints`,
`LumenWindowSize`, `LumenAsyncValue`, and `LumenAsyncStatus`.

`LumenResponsiveContainer` and `LumenAspectRatio` are now available as
constraint-driven layout primitives for bounded content and media surfaces.

### Renderer-neutral materials and surfaces

`LumenMaterialDefinition`, `LumenMaterialType`, `LumenSurface`,
`LumenRenderingCapabilities`, `LumenRenderingFeature`, and
`LumenRenderingContext`.

### Actions and primitives

`LumenButton`, `LumenButtonVariant`, `LumenButtonSize`, `LumenIconButton`,
`LumenLink`,
`LumenSplitButton`,
`LumenButtonGroup`, `LumenButtonGroupOrientation`, `LumenToggle`,
`LumenToggleVariant`, `LumenToggleGroup`, `LumenToggleGroupOrientation`,
`LumenLabel`, `LumenBadge`, `LumenBadgeVariant`, `LumenCard`,
`LumenCardElevation`, `LumenCardHeader`, `LumenCardTitle`,
`LumenCardDescription`, `LumenCardContent`, `LumenCardFooter`,
`LumenSeparator`, `LumenSeparatorOrientation`, `LumenAvatar`,
`LumenAvatarShape`, `LumenAvatarGroup`, `LumenAvatarGroupOverflow`,
`LumenSkeleton`, `LumenSpinner`, `LumenEmpty`, `LumenKbd`, `LumenAlert`,
`LumenAsyncBuilder`,
`LumenAlertVariant`, `LumenProgress`, `LumenProgressRing`, `LumenToast`,
`LumenToastVariant`, and `LumenToastRegion`.

### Forms and selection

`LumenField`, `LumenFieldOrientation`, `LumenFieldGroup`, `LumenInputGroup`,
`LumenInputGroupAddon`, `LumenTextField`, `LumenTextArea`,
`LumenPasswordField`, `LumenOtpField`, `LumenSearchField`, `LumenCheckbox`,
`LumenRadio`, `LumenSwitch`, `LumenSlider`, `LumenSelect`,
`LumenSelectOption`, `LumenCombobox`, `LumenDropdownMenu`,
`LumenDropdownMenuItem`, `LumenColorSwatchGroup`, `LumenColorSwatchOption`,
`LumenColorSwatch`, and `LumenDatePicker`.

The first form expansion adds `LumenNumberField` and `LumenDateField`. Both
reuse `LumenTextField`, preserve caller-owned controller semantics, and report
parsed values without mutating invalid input.

### Navigation and layout

`LumenBreadcrumb`, `LumenBreadcrumbItem`, `LumenPagination`,
`LumenNavigationMenu`, `LumenNavigationMenuItem`, `LumenMenubar`,
`LumenMenubarMenu`, `LumenMenubarItem`, `LumenSidebar`,
`LumenSidebarHeader`, `LumenSidebarContent`, `LumenSidebarFooter`,
`LumenSidebarGroup`, `LumenSidebarGroupLabel`, `LumenSidebarMenu`,
`LumenSidebarItem`, `LumenSidebarSeparator`, `LumenItem`, `LumenItemSize`,
`LumenItemGroup`, `LumenItemMedia`, `LumenItemContent`, `LumenItemTitle`,
`LumenItemDescription`, `LumenItemActions`, `LumenItemHeader`,
`LumenItemFooter`, `LumenItemSeparator`, `LumenResizable`,
`LumenResizableAxis`, `LumenScrollArea`, `LumenScrollbarVisibility`,
`LumenStepper`, `LumenStep`, and `LumenStepState`.

### Overlays, commands, and interaction

`LumenDialog`, `LumenDialogHeader`, `LumenDialogTitle`,
`LumenDialogDescription`, `LumenDialogFooter`, `LumenAlertDialog`,
`LumenAlertDialogAction`, `LumenAlertDialogCancel`, `LumenSheet`,
`LumenSheetSide`, `LumenPopover`, `LumenTooltip`, `LumenHoverCard`,
`LumenContextMenu`, `LumenContextMenuItem`, `LumenCommand`,
`LumenCommandGroup`, and `LumenCommandItem`.

### Data, content, and advanced surfaces

`LumenAccordion`, `LumenAccordionItem`, `LumenCalendar`, `LumenTabs`,
`LumenTabItem`, `LumenTable`, `LumenTableColumn`, `LumenTableSort`,
`LumenCarousel`, `LumenCarouselSlide`, `LumenCarouselControl`,
`LumenCarouselIndicator`, `LumenTimeline`, `LumenTimelineItem`,
`LumenStat`, `LumenStatGroup`, `LumenStatChange`,
`LumenStatChangeDirection`, `LumenCodeBlock`, `LumenCodeBlockHeader`, and
`LumenColorSwatchGroup`'s related option types.

The final audit will remove the duplicated `LumenColorSwatchGroup` reference
from this human-readable grouping and keep the machine-readable declaration
inventory as the source of truth. `LumenControlFocus`, `LumenOverlaySurface`,
`LumenMenuAnchor`, and `LumenMenuItem` remain internal implementation
declarations until an intentional public export decision is made.

## Deferred candidate backlog

These remain intentionally deferred. They are not required to reach the 200
declaration target and must pass the duplicate, ownership, and multi-consumer
review before any future implementation.

### Foundation, engine, and utilities

`LumenValidationResult`,
`LumenValidationMessage`, `LumenSelectionModel`, `LumenFocusScope`,
`LumenKeyboardScope`, `LumenSemanticsBuilder`, `LumenResponsive`,
`LumenAnchor`, `LumenOverlayController`, and `LumenMotionBuilder`.

### Actions and feedback

`LumenLoadingButton`, `LumenStatusIndicator`,
`LumenConfirmationAction`, and `LumenCallout`.

### Forms and input

`LumenCurrencyField`, `LumenTimeField`,
`LumenDateTimeField`, `LumenPhoneField`, `LumenAutocomplete`,
`LumenFileField`, `LumenForm`, `LumenFormController`, and
`LumenFieldValidation`.

### Navigation and layout

`LumenDrawer`, `LumenTreeView`, `LumenTreeNode`,
`LumenGrid`,
`LumenMasonry`, `LumenPanelGroup`, and `LumenPanel`.

### Data display and visualization

`LumenDataGrid`, `LumenDataGridColumn`, `LumenDataList`, `LumenTreeTable`,
`LumenFilterBar`, `LumenFilter`, `LumenChart`, `LumenChartSeries`,
`LumenLegend`, `LumenCalendarView`, `LumenDataState`, and
`LumenVirtualCollection`.

### Overlays and advanced interaction

`LumenCommandDialog`, `LumenDrawerController`, `LumenDragTarget`,
`LumenDraggable`, `LumenDragOverlay`, `LumenContextualToolbar`,
`LumenFocusTrap`, and `LumenKeyboardShortcut`.

The candidate list intentionally exceeds the remaining capacity so the review
can select the most valuable APIs rather than treating the number as a quota.

## Shared dependency map

| Shared capability | First consumers | Owner |
| --- | --- | --- |
| Focus, activation, disabled traversal | buttons, fields, menus, tabs, tree, overlays | `src/foundation/` |
| Semantics and state descriptions | controls, selection, data states, async feedback | `src/foundation/` |
| Responsive constraints and sizing | fields, grids, panels, data surfaces, overlays | `src/foundation/` |
| Anchor positioning and viewport collision | popover, menu, tooltip, drawer, command dialog | `src/foundation/` |
| Overlay dismissal and focus restoration | dialog, sheet, popover, menus, hover card | `src/foundation/` |
| Motion and reduced-motion policy | all animated controls and overlays | `src/foundation/` |
| Validation and async state | forms, upload, data surfaces, feedback | `src/foundation/` |
| Controlled selection models | select, tabs, tree, data grid, calendar | `src/foundation/` |
| Renderer-neutral material contracts | card, button, dialog, panels, data surfaces | `src/rendering/` |

No shared capability should become public until its first consumers are
identified and its application-facing contract is clearer than the private
implementation it replaces.

## Completed implementation slice

The delivered implementation slice established the shared foundation needed by
existing and immediately planned components:

1. Audit `LumenControlFocus` and overlay behavior for reusable focus,
   activation, disabled traversal, and restoration contracts.
2. Define the smallest async and validation state contracts required by the
   existing form/feedback components and the first new form slice.
3. Add tests for keyboard activation, semantics, reduced motion, narrow
   constraints, and focus restoration before exposing new public utilities.
4. Deliver the vertical `LumenForm` plus numeric/date fields slice, followed by
   the remaining source-owned component batch, only after the shared contracts
   had concrete consumers.

Completion evidence is tracked in the package validation commands and the
expansion regression tests. The final audit still requires those commands to
be rerun after documentation changes.
