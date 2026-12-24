# Lumen Core 200-API Expansion Plan

## Status

Planned. This plan defines the next core-only development program. No new
component implementation is authorized by this document alone; each delivery
slice must preserve the repository's package boundaries and pass its own
validation before the next slice begins.

`lumen_flutter` is the active package. `lumen_glass` remains temporarily paused
except for maintenance required to preserve its existing integration boundary.

## Objective

Expand `lumen_flutter` into a shadcn-inspired, Flutter-native component system
with 200 public APIs. The target includes application-facing widgets,
composable parts, controllers where ownership is explicit, renderer-neutral
engine contracts, and reusable utilities.

The result should feel like a coherent source-owned toolkit rather than a
collection of unrelated widgets. Applications should be able to inspect,
compose, customize, and replace pieces without adopting Material, Cupertino, a
state-management framework, a router, an icon package, or a global component
registry.

## Counting rules

An API counts toward the 200 target only when it is:

1. Publicly exported from `package:lumen_flutter/lumen_flutter.dart`.
2. Documented with a stable application-facing responsibility.
3. Covered by meaningful tests and an example where visual or interactive.
4. Independent enough to be useful in composition rather than being a private
   implementation detail or a renamed alias.

The count includes existing APIs that meet these rules. It does not include
private helpers, generated classes, theme token fields, enum values, aliases,
or test-only fixtures. The first milestone must produce the authoritative
inventory and reconcile the target against the current public barrel before
new API names are added.

## Target distribution

| Area | Target APIs | Responsibility |
| --- | ---: | --- |
| Foundation, tokens, and engine contracts | 30 | Theme, semantics, focus, motion, responsive constraints, materials, renderer-neutral contracts, and shared state primitives |
| Actions and feedback | 30 | Buttons, action groups, status, loading, progress, alerts, notifications, and confirmation primitives |
| Forms and input controls | 40 | Field composition, text and numeric input, selection, date/time, upload, validation, and input affordances |
| Navigation and layout | 35 | Application navigation, disclosure, tabs, panes, grids, responsive containers, and structural composition |
| Data display and visualization | 30 | Lists, tables, trees, calendars, metrics, charts, code, filtering, and empty/loading/error states |
| Overlays and interaction | 20 | Dialogs, sheets, popovers, menus, tooltips, hover surfaces, drag/drop, and focus restoration |
| Advanced utilities and controllers | 15 | Controllers, async state, anchoring, keyboard commands, selection models, validation, and reusable behavior utilities |
| **Total** | **200** | |

These are allocation targets, not permission to fill quotas with redundant
components. If an area reaches its user-facing needs with fewer APIs, unused
capacity must move to a more valuable area rather than create speculative
variants.

## Design and architecture decisions

### Shadcn-inspired source ownership

- Keep component implementations in the repository and make composition the
  primary customization mechanism.
- Prefer caller-provided `Widget` slots and `WidgetBuilder`s over opaque
  configuration registries.
- Keep public parts small and composable; do not hide application state,
  routing, persistence, networking, queues, or data fetching inside widgets.
- Provide clear controlled APIs where the application owns state and local
  state only where it is useful and explicitly documented.
- Treat built-in styles as defaults, not constraints. Components consume
  semantic Lumen tokens and remain usable with custom themes.

### Advanced core engine

The engine work stays renderer-neutral in `lumen_flutter`:

- Shared focus and keyboard interaction primitives.
- Semantics and state-description helpers.
- Constraint-aware responsive layout utilities.
- Anchored overlay placement, viewport collision handling, keyboard-inset
  handling, dismissal, and focus restoration.
- Reduced-motion-aware transition policy.
- Controlled selection, pagination, sorting, validation, and async state
  models where multiple real components share the behavior.
- Surface/material contracts that describe requested appearance without
  exposing blur, shader, GPU, or vendor implementation types.

Implementation-specific rendering remains outside core. `lumen_glass` may
consume the contracts later, but this expansion must not add Glass imports,
GPU dependencies, shaders, or vendor types to `lumen_flutter`.

### Accessibility and quality bar

Every interactive API must address keyboard operation, visible focus,
semantics, disabled behavior, target size, text scaling, reduced motion, and
responsive constraints. Overlay APIs must define dismissal, focus containment,
and restoration. Data APIs must define loading, empty, error, and overflow
behavior where relevant.

Every slice must include:

- Unit or widget tests for observable behavior.
- Accessibility and keyboard coverage for interactive components.
- Narrow-constraint and text-scaling coverage where layout can adapt.
- Example usage through public exports.
- Package README/catalog documentation and a concise changelog entry for
  user-visible additions.
- Formatting, analysis, tests, and archive validation for the affected package.

## Delivery phases

### Phase 1 — authoritative catalog and dependency map

Create the 200-API catalog before implementation. For every candidate record:

- Public name and category.
- Existing equivalent, if any.
- User problem and intended composition boundary.
- State ownership model.
- Required shared primitive or engine dependency.
- Accessibility and responsive acceptance criteria.
- Example and test location.

Also map the current public barrel, internal component directories, existing
tests, examples, theme tokens, overlay infrastructure, and renderer contracts.
Remove duplicates from the proposed catalog before coding.

Deliverable: an approved catalog and a dependency graph that identifies the
minimum shared foundation needed by each component group.

### Phase 2 — shared foundation and engine utilities

Implement only the shared behavior proven by the catalog. Priorities are focus
and activation, semantic state, motion policy, responsive constraints,
anchored overlays, validation state, async state, selection models, and
renderer-neutral surface contracts.

Each utility must have at least two concrete consumers planned or already
implemented. Do not build a generic framework layer for hypothetical future
components.

### Phase 3 — primitives, actions, and feedback

Complete the primitive layer and action/feedback families first. These APIs
become the composition vocabulary for later form, navigation, and data
components. Establish consistent button, icon, link, badge, status, spinner,
progress, alert, toast, skeleton, empty, and confirmation behavior.

### Phase 4 — forms and input controls

Expand forms around `LumenField`, `LumenTextField`, and existing selection
controls. Add controls in vertical slices with validation, focus, keyboard,
semantics, input formatting, and text-scaling coverage. Keep controllers and
values caller-owned unless a local state contract is explicitly documented.

### Phase 5 — navigation and layout

Build responsive structural composition: application navigation, drawers,
stepper flows, tabs, tree navigation, split panes, grids, responsive stacks,
and layout primitives. Keep routing and persistence outside the components.

### Phase 6 — data display and visualization

Add controlled data surfaces with explicit sorting, filtering, selection,
pagination, virtualization boundaries, loading/error/empty states, and
intentional overflow. Components must not fetch data or own application data
stores.

### Phase 7 — overlays, interaction, and completion audit

Finish overlay families and advanced interactions, then perform a complete
public API audit. Remove duplicate concepts, verify all exports and examples,
check dependency direction, run package archive validation, and document known
limitations before declaring the 200-API target complete.

## First executable milestone

The next change should be the catalog and baseline audit, not a batch of new
widgets. It must:

1. Enumerate the current public APIs from the barrel and source.
2. Classify each as counted, internal, duplicate, or missing documentation.
3. Produce the proposed additions required to reach 200.
4. Identify shared engine work and its concrete consumers.
5. Define the first implementation slice with tests and examples.

The milestone is complete only when the catalog is internally consistent and
the first slice can be implemented without guessing at API ownership or
component state semantics.

## Definition of done

The 200-API expansion is complete when:

- The authoritative catalog contains 200 qualifying public APIs.
- Every API is exported intentionally from the public barrel.
- Core has no Material, Cupertino, Glass, GPU, shader, or vendor runtime
  dependency.
- Every interactive family has keyboard, semantics, disabled, focus,
  responsive, and reduced-motion coverage appropriate to its behavior.
- Examples compile against public imports and demonstrate composition.
- Core formatting, analysis, tests, publish dry-run archive validation, and
  example checks pass from a clean worktree.
- Documentation and changelog entries describe shipped behavior only.
- The existing Glass contract and fallback behavior remain intact, but Glass
  feature development has not resumed unless explicitly authorized in a later
  decision.

## Risks and controls

- **Quantity over quality:** use the catalog acceptance criteria and reject
  duplicate variants.
- **Utility overreach:** require multiple real consumers before extracting
  shared infrastructure.
- **API churn:** document controlled/uncontrolled behavior and migration impact
  before exporting new contracts.
- **Accessibility debt:** make accessibility criteria part of each slice’s
  completion gate rather than a final cleanup task.
- **Renderer coupling:** keep core contracts renderer-neutral and review every
  dependency change against the one-way package boundary.
- **Unreviewable diffs:** deliver one component family or engine capability per
  focused change, with its tests and documentation included.
