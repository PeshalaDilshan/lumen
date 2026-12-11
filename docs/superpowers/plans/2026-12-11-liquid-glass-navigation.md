# Liquid Glass Navigation Components Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Add four reusable Apple-style floating navigation and control widgets to the public `lumen_glass` registry, matching the supplied visual references.

**Architecture:** Build on the existing `LumenGlassLayer`, `LumenGlassBlendGroup`, `LumenGlassMaterial`, and the core `LumenButton`/button-group primitives. Keep navigation selection controlled by the application; use one shared glass layer per composition and do not introduce a second rendering engine or dependencies.

**Tech Stack:** Flutter 3.47.1, Dart, `lumen_flutter`, existing `lumen_glass` renderer and widget tests.

**Spec:** User-provided four liquid-glass navigation/control reference images and prior approved scope in the conversation.

## Global Constraints

- `beta` is the sole development branch; do not create or switch branches.
- Core package must not depend on `lumen_glass`; all new glass-specific widgets live in `packages/lumen_glass`.
- Use Flutter 3.47.1 and existing dependencies only.
- Keep the public API Lumen-owned; do not expose vendored renderer types.
- Respect accessibility, disabled behavior, minimum 44 logical-pixel targets, semantics, keyboard activation, and reduced motion.
- Reuse existing Lumen core controls and glass renderer; no duplicate engine or speculative API layers.
- Commit related work in coherent, reviewable milestones; never commit broken or half-finished states.

## Review Focus

- Empty or single-item navigation lists must lay out without exceptions.
- Disabled destinations and actions must not activate from pointer, keyboard, or semantics.
- Narrow constraints must not force overflow; navigation may scroll horizontally while toolbar controls wrap or scroll intentionally.
- Dark/light themes and both Regular/Clear layer variants must preserve a single optical variant per layer.
- Reduced-motion preferences must disable nonessential stretch/selection animation while preserving selected-state feedback.

---

### Task 1: Floating navigation and glass action controls

**Files:**
- Create: `packages/lumen_glass/lib/src/components/lumen_glass_navigation_bar.dart`
- Create: `packages/lumen_glass/lib/src/components/lumen_glass_icon_button.dart`
- Create: `packages/lumen_glass/lib/src/components/lumen_glass_floating_controls.dart`
- Create: `packages/lumen_glass/lib/src/components/lumen_glass_toolbar.dart`
- Modify: `packages/lumen_glass/lib/lumen_glass.dart`
- Test: `packages/lumen_glass/test/lumen_glass_navigation_test.dart`

**Interfaces:**
- Consumes: `LumenGlassLayer`, `LumenGlassBlendGroup`, `LumenGlassMaterial`, `LumenGlassInteraction`, `LumenButton`, and `LumenButtonGroup`.
- Produces: `LumenGlassNavigationDestination`, `LumenGlassNavigationBar`, `LumenGlassIconButton`, `LumenGlassFloatingControls`, and `LumenGlassToolbar`.

- [x] Write widget tests for controlled selection, destination activation, disabled controls, semantics, minimum tap targets, and constrained layout.
- [x] Run the new test file and confirm the expected missing-widget failures.
- [x] Implement the four widgets using existing renderer and core button primitives; do not add dependencies.
- [x] Export the widgets from the public package barrel.
- [x] Run formatting, analysis, and the complete Glass test suite.

### Task 2: Showcase and documentation

**Files:**
- Modify: `packages/lumen_glass/example/lib/main.dart`
- Modify: `packages/lumen_glass/README.md`
- Modify: `packages/lumen_glass/CHANGELOG.md`

**Interfaces:**
- Consumes: public widget APIs from Task 1.
- Produces: a runnable showcase with the reference-style segmented floating navigation, circular controls, and grouped toolbar; concise usage documentation.

- [x] Replace the generic navigation demo with the reference-style floating navigation and controls over media-rich backdrops.
- [x] Document controlled selection, action callbacks, optical variants, responsive behavior, and accessibility.
- [x] Add a changelog entry.
- [x] Run example formatting, analysis, and web fallback build.
