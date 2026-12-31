## 0.2.1 - unreleased

Documentation and presentation release. No public API changes.

- Add the static Next.js documentation site and its internal Flutter Web
  preview app for real Lumen widgets; keep the package example as a compact
  consumer application.
- Rewrite the README opening around Lumen's positioning: Flutter-native,
  seven light/dark styles, composable components with caller-owned state,
  and accessibility designed in.
- Clarify the package description and add the `accessibility` topic.
- Correct stale release-status wording left over from before the 0.2.0
  publish.

## 0.2.0 - 2026-12-25
- Align the 0.2.0 release notes, pub.dev installation guidance, and validation coverage.
- Add the transport-neutral `LumenConnection` and opt-in
  `LumenConnectionBinding<T>` for application data and development tooling.
- Add `LumenResponsiveBuilder` and configurable compact breakpoints for
  constraint-driven responsive layouts.
- Add the final core expansion batch: `LumenAutocomplete` and `LumenCallout`,
  `LumenConfirmationAction`, `LumenDataList`, `LumenDrawer`, `LumenFileField`,
  `LumenFilterBar`, `LumenFocusTrap`, `LumenGrid`, `LumenKeyboardShortcut`,
  `LumenLegend`, `LumenPanelGroup`, `LumenTreeView`, and `LumenCommandDialog`.
- Add `LumenSelectionModel` as a small caller-owned selection utility and
  verify the public barrel at 200 unique `Lumen*` declarations.
- Add `LumenLoadingButton`, `LumenStatusIndicator`, and locale-neutral
  `LumenCurrencyField`, `LumenTimeField`, and `LumenDateTimeField` primitives.
- Add `LumenFormController`, `LumenForm`, `LumenPhoneField`, and explicit
  `LumenDataState<T>` contracts for application-owned form and data workflows.
- Add `LumenNumberField` with caller-owned text controllers, parsed numeric
  callbacks, optional decimal input, and non-mutating range validation.
- Add `LumenDateField` with an explicit ISO date contract, parsed callbacks, and
  non-mutating date range validation.
- Add `LumenLink` as a composable link-like action that leaves navigation
  ownership with the application.
- Add `LumenAsyncValue<T>` and `LumenAsyncBuilder<T>` for explicit,
  caller-owned async state rendering.
- Add `LumenResponsiveContainer` and `LumenAspectRatio` for reusable,
  constraint-driven layout composition.
- Add `LumenSplitButton<T>` by composing the core button and dropdown action
  primitives with separate primary and menu callbacks.
- Add controlled `LumenStepper` and composable `LumenStep` workflow navigation
  with keyboard movement and explicit application-owned state.

- Add immutable `LumenValidationResult` support to `LumenField`,
  `LumenTextField`, and `LumenTextArea` with explicit error precedence.

- Add a composable `LumenAlertDialog` with outside-tap protection and standard cancel/action buttons.
- Add `LumenCollapsible` for standalone controlled or locally managed disclosure content.
- Add composable card header, title, description, content, and responsive footer widgets.
- Add the `LumenItem` family for accessible, responsive list-row composition.
- Add a composable `LumenSidebar` navigation layout with pinned regions and controlled menu selection.
- Add accessible `LumenIconButton` and overlapping `LumenAvatarGroup` primitives.
- Add composable dialog header, title, description, and responsive footer widgets.
- Add an accessible `LumenCarousel` with SDK-native paging, page semantics, indicators, and explicit controller ownership.
- Add `LumenPasswordField` with an accessible password visibility toggle.
- Add `LumenOtpField` for accessible, length-limited numeric verification codes.
- Add a controlled `LumenDatePicker` that composes the existing calendar and dialog.
- Add a controlled `LumenSearchField` with a caller-owned query value and clear action.
- Add circular progress, responsive metric cards, chronological timelines, selectable code blocks, and accessible color swatches.

- Keep modal dialogs and sheets visible above the software keyboard with motion-token-aware inset animation.

- Make `LumenTextField` focus across its padded hit area and provide Flutter-native selection handles and an accessible context menu without Material or Cupertino imports.
- Keep select triggers keyboard-operable with visible focus feedback and semantic labels; add contrast regression coverage for default control colors.

- Raise the minimum supported Flutter version to 3.47.1; CI validates the package on Flutter 3.47.1 stable.

- Add renderer-neutral material, surface, renderer, context, and capability contracts so optional rendering extensions can integrate without coupling core to a specific renderer.

- Restore keyboard focus to the hover-card trigger when Escape dismisses an interactive preview.

- Extend `LumenTable` with controlled sorting, row selection, select-page behavior, responsive horizontal overflow, and local pagination.

- Add `LumenScrollArea` with themed scrollbars, vertical and horizontal finite-content scrolling, and configurable thumb visibility.

- Add `LumenMenubar` with top-level menu switching, keyboard navigation, focus restoration, and composable command items.

- Add `LumenHoverCard` for delayed, interactive hover and keyboard-focus previews.

- Add configurable route labels to dialog and sheet semantics for clearer assistive-technology announcements.
- Add `LumenResizable` split panels with horizontal/vertical layout, pointer dragging, keyboard adjustment, and semantics.
- Add `LumenContextMenu` with secondary-click, long-press, keyboard activation, and shared menu focus behavior.
- Add controlled-state `LumenNavigationMenu` layout for horizontal and vertical destination lists.
- Correct the pagination edge-window calculation and keep numeric page ranges typed as integers.
- Disable command entries that have no effective selection callback.
- Add `LumenToast` notification surfaces and `LumenToastRegion` stacking layout with live-region semantics; notification queue and timeout ownership remain with the application.
- Add searchable `LumenCommand` palette with grouped actions, keyword filtering, keyboard focus navigation, and caller-owned dismissal.
- Add controlled `LumenPagination` with compact page windows, optional first/last actions, and semantic current-page state.
- Add horizontally scrollable `LumenBreadcrumb` navigation with keyboard-operable destinations and current-page semantics.
- Add reusable `LumenSpinner`, `LumenEmpty`, and `LumenKbd` shared utility components.
- Constrain anchored popovers to the visible viewport, flip above triggers when needed, and align to available horizontal space.
- Keep the shared menu keyboard observer out of normal focus traversal.
- Add accessible `LumenSlider` with discrete steps, keyboard adjustment, and semantic increase/decrease actions.
- Add composable `LumenToggle` and layout-only `LumenToggleGroup` primitives.
- Extend `LumenProgress` to support indeterminate activity without exposing a misleading percentage, and respect reduced-motion settings.

- Add composable `LumenAlert` with standard and destructive variants, independent content slots, and opt-in live-region announcements.
- Add accessible determinate `LumenProgress` with theme-aware track/fill styling and percentage semantics.

- Add composable `LumenInputGroup` and `LumenInputGroupAddon` with shared focus styling and leading, trailing, header, and footer slots.
- Add responsive `LumenButtonGroup` with horizontal wrapping, vertical orientation, and optional group semantics label.
- Allow text fields and text areas to disable their own surface decoration when embedded in a shared input group.

- Add composable `LumenField` and `LumenFieldGroup` layouts with vertical, horizontal, and constraint-responsive orientations, supporting descriptions, required markers, and live validation messages.

- Expose sheet surfaces as modal routes in the accessibility semantics tree.
- Increase light-theme muted text contrast against muted surfaces to meet the 4.5:1 normal-text target.
- Preserve calendar day hit-target width on narrow layouts with horizontal scrolling.
- Allow non-scrollable tab labels to wrap within their allocated width; document the scrollable option for dense tab bars.
- Keep the popover keyboard-event observer out of normal focus traversal.
- Prevent the shared keyboard-event observer from becoming an extra focus-traversal target.
- Respect the platform reduced-animation accessibility preference automatically through `LumenApp`.
- Use the shared theme motion curve for accordion expansion and skeleton transitions.

- Keep dialogs, sheets, and popovers within the visible viewport when the on-screen keyboard is open.
- Correct the lower corner radii for left- and right-edge sheets.

- Refine button focus borders, disabled ghost styling, and motion curves for more consistent interaction feedback.
- Add subtle hover elevation to interactive cards and align card motion with theme curves.
- Improve disabled-state contrast for checkbox, switch, and radio controls.

- Improve light and dark primary palette contrast with brightness-aware colors and automatically selected foreground colors.
- Move keyboard focus with tab arrow, Home, and End navigation while skipping disabled tabs.
- Make the example gallery header adapt to narrow layouts.

- Add visible focus feedback to tabs, accordion headers, and interactive table rows, with 44-point minimum row and accordion hit targets.
- Add arrow-key focus movement to radio options and improve text-field screen-reader labels, hints, and live error announcements.
- Improve calendar date announcements, focus feedback, and 44-point-high date/navigation targets.
- Constrain anchored menus to available viewport space and account for the on-screen keyboard and viewport changes.

- Add keyboard activation, visible focus indicators, and 44-point minimum hit targets to checkbox, radio, and switch controls.
- Preserve mixed-state semantics and complete the tristate checkbox cycle.
- Add keyboard activation and semantic tap actions to accordion headers, calendar controls, and interactive table rows.
- Prevent disabled select, combobox, and dropdown-menu triggers from opening through keyboard navigation.
- Make calendar controlled selection explicit through `onChanged`, allowing callers to clear a selected date.
- Expose the motion duration override through `LumenThemeData.fromStyle`.
- Make the third shadow elevation token available to shared overlay surfaces.
- Keep long sheet and dialog content scrollable within viewport height constraints.
- Include the MIT license inside the publishable package directory.
- Handle runtime replacement of externally supplied text-field controllers and focus nodes without leaking internally owned objects.
- Document controller and focus-node ownership, calendar selection behaviour, and table overflow guidance.

## 0.1.0 - internal, not published

Initial internal release used to develop the core design system. First public release was 0.2.0.

<!-- Historical internal implementation notes retained below for contributors. -->
- Add the transport-neutral `LumenConnection` protocol for application data
  and development-tool channels with request/reply, lifecycle state,
  bounded reconnects, and timeout handling.
- Add opt-in `LumenConnectionBinding<T>` for mapping targeted messages to
  controlled component values without making widgets network-aware.

- Add LumenSelect, LumenDropdownMenu, and LumenCombobox selection controls.
- Add shared anchored overlay, keyboard dismissal, focus traversal, and focus restoration.
- Add reusable accessible menu-item interaction and keyboard activation.
- Add Label, Badge, Card, Separator, Avatar, and Skeleton components.
- Add TextField, TextArea, Checkbox, Radio, and Switch form controls.
- Add shared overlay surface styling for menus, dialogs, sheets, popovers, and tooltips.
- Add LumenDialog and LumenSheet modal presentation APIs.
- Add anchored LumenPopover and hover/focus/long-press LumenTooltip.
- Add LumenTabs with controlled/uncontrolled selection and keyboard navigation.
- Add LumenAccordion with single- or multiple-section expansion.
- Add LumenCalendar with date constraints and custom date availability.
- Add LumenTable with configurable columns, row interactions, and alternating rows.
- Add the initial custom theme foundation and Lumen button.
