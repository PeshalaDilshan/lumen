# Agent Instructions

These instructions apply to the entire Lumen repository. Follow them before making code, documentation, test, build, or workflow changes. More specific `AGENTS.md` files in subdirectories may add constraints; if present, read them before working in that subtree.

## 1. Project identity

Lumen is a Flutter-native design system and component library. It provides a custom visual language, composable widgets, accessible interaction patterns, theming, and optional rendering extensions.

This is an active pre-1.0 project. Public APIs may change, but changes must still be deliberate, documented, tested, and internally consistent. Do not describe the project as production-certified or published to pub.dev unless repository state proves that has happened.

The repository currently contains two packages:

| Package | Responsibility | Dependency rule |
| --- | --- | --- |
| `packages/lumen_flutter` | Core design system, theme, semantic tokens, components, accessibility, renderer-neutral surface contracts | Depends on Flutter SDK only at runtime. Must not depend on Material, Cupertino, or optional extensions. |
| `packages/lumen_glass` | Optional Apple Liquid Glass-inspired rendering extension, glass API, engine adapter, geometry, shaders, GPU resources and fallbacks | May depend on `lumen_flutter`; core must never depend on glass. |

The repository also contains two applications:

| Application | Responsibility | Dependency rule |
| --- | --- | --- |
| `apps/docs` | Static Next.js website, Fumadocs MDX, shadcn/ui primitives, component catalog, docs, and search | May use JavaScript dependencies; must not recreate Lumen widgets in React. |
| `apps/previews` | Flutter Web preview runtime for real `lumen_flutter` widgets | Depends on core through a local path; remains an internal app, not a published package. |

Public imports:
- Core: `package:lumen_flutter/lumen_flutter.dart`
- Glass: use the package's documented public barrel; do not import private implementation paths from applications.

## 2. Product and engineering principles

Treat these as hard requirements:

1. **Flutter-native:** use Flutter's widgets, rendering, painting, foundation, and services layers.
2. **No Material/Cupertino in core:** do not import `package:flutter/material.dart` or `package:flutter/cupertino.dart` from `lumen_flutter`. Use Flutter's lower-level APIs.
3. **Dependency-light:** do not add a runtime dependency to core. In Glass, justify every new dependency against SDK-native alternatives and the existing dependency set.
4. **shadcn-inspired engineering philosophy:** composable, open-code, application-friendly primitives; explicit ownership; customization through source and composition; no opaque framework magic or unnecessary abstraction layers. This is an engineering philosophy, not a requirement to copy shadcn's React implementation or APIs.
5. **Predictable state:** make state ownership explicit. Prefer controlled APIs when the application must own state; support uncontrolled state only when it is useful and its precedence is unambiguous.
6. **Accessibility-first:** keyboard, semantics, focus, contrast, target size, text scaling, and reduced motion are correctness requirements.
7. **Adaptive:** use incoming constraints, viewport dimensions, keyboard insets, and input modality rather than assuming a fixed device size.
8. **Consistent design language:** components consume shared semantic theme tokens instead of inventing disconnected colors, spacing, radii, typography, shadows, or motion.
9. **Small public API:** expose only stable, useful application-facing concepts. Keep implementation details private.
10. **YAGNI:** build for demonstrated requirements. Do not add speculative extension points, configuration, abstractions, factories, registries, wrappers, or dependencies for hypothetical future use cases.

## 3. Ponytail / implementation discipline

Use the simplest correct implementation. Before writing code:

1. Read the target implementation and trace the complete behavior through its callers, shared helpers, tests, and public exports.
2. Search for an existing component, token, utility, primitive, or pattern that already solves the problem.
3. Prefer, in order: existing project code; Dart/Flutter SDK; already-installed dependencies; only then new code or a dependency.
4. Fix root causes in shared behavior rather than patching individual symptoms at call sites.
5. Prefer deletion or reuse over adding a parallel implementation.
6. Keep diffs focused and avoid unrelated cleanup.

Do not:
- create an interface with one implementation without a concrete need;
- add a factory for one product;
- add configuration for values that do not vary;
- create speculative architecture "for later";
- duplicate existing focus, overlay, animation, theme, or layout infrastructure;
- add a dependency for a small amount of straightforward code;
- rewrite a subsystem merely to make it look cleaner;
- silently change public behavior while performing an unrelated refactor.

### API and architectural preservation gate

**Zero current call sites is not sufficient evidence that an API is unnecessary. Do not delete, privatize, collapse, or otherwise remove an API solely because its current call count is zero.** Lumen is a component library with shared foundations and optional packages; some contracts are intentionally defined before every integration point exists.

Before proposing removal or a breaking redesign of any API, trace and document all of the following:

1. **Architectural responsibility:** What contract or responsibility does this API own? Is it a boundary between packages, renderers, components, application code, or platform capabilities?
2. **Existing and planned integration points:** Search current call sites, exports, tests, examples, documentation, architecture specifications, and explicitly planned component integrations. Check whether upcoming components or shared utilities are expected to consume it.
3. **Optional-package dependencies:** Search every package and extension, including Glass and its private adapter, for direct, indirect, and conceptual dependencies. Check whether the API is the stable integration seam that prevents reverse dependencies or vendor types from leaking into core.
4. **Future compatibility and migration cost:** Determine whether removal would force a later breaking change, duplicate the capability, couple packages, expose implementation details, or make a planned integration harder. Consider downstream application consumers even when this repository has no current usage.
5. **Simpler equivalent:** Establish whether the same responsibility can be provided more simply without losing necessary extensibility, package independence, runtime fallback, or future integration capability. Prefer simplifying the implementation behind a useful contract over deleting the contract itself.

Use repository evidence, not assumptions. Inspect the full dependency direction and relevant design/engine documentation; search all packages and public exports. If planned integration is unclear, treat that uncertainty as a reason to investigate or defer removal—not as proof that the API is dead.

Decision rules:
- **Keep** an API when it provides a meaningful architectural contract or a documented/planned integration point, even if it currently has no direct call sites.
- **Simplify its implementation** when the contract is valuable but the implementation is unnecessarily complex.
- **Deprecate before removal** when it is public or may have downstream consumers; provide a migration path and honor the project's compatibility policy.
- **Remove** only when the responsibility is demonstrably obsolete or duplicated, no required integration depends on it, and the replacement preserves necessary behavior and extensibility. Record the evidence and migration impact for public or cross-package changes.

This gate applies especially to public exports, renderer contracts, theme/foundation APIs, shared component primitives, extension points, capability models, and APIs consumed by optional packages. Do not confuse "not implemented yet" with "not needed."

Do not simplify away input validation, error handling, accessibility, security, resource disposal, or explicit requirements. If a deliberate shortcut has a meaningful known limitation, document it briefly in code with a `ponytail:` comment and state the condition that would justify upgrading it.

For non-trivial behavior, add or update the smallest meaningful automated test. Avoid test frameworks, fixtures, and helper layers that add more complexity than the behavior under test.

## 4. Architecture boundaries

### Core package

Core owns:
- `LumenApp`, `LumenTheme`, and immutable `LumenThemeData`;
- seven built-in styles: Lumen, Slate, Mist, Ember, Sage, Mono, and Aurora;
- light/dark brightness and custom `LumenColorScheme` support;
- typography, spacing, radius, shadows, motion, and breakpoints;
- components and their interaction/accessibility behavior;
- renderer-neutral material and surface contracts.

Core is built on `WidgetsApp`, not `MaterialApp`. Do not require applications to adopt a Material theme, navigator, or component implementation.

Keep internal code under `lib/src/`. Public exports belong in the package barrel and should be added only for APIs intended for application developers. Do not export private helpers simply to make tests or examples compile.

### Glass extension

Glass owns:
- glass-specific public configuration and presets using Lumen-owned types;
- the private adapter between core contracts and the rendering engine;
- geometry, optical calculations, shaders, compositing, capture, GPU resources, and platform-specific implementation;
- capability detection and non-GPU fallback behavior.

The dependency direction is strictly one-way:

```text
Application
  ├── lumen_flutter
  └── lumen_glass
        ├── lumen_flutter (contracts)
        └── private glass engine
```

Never add a Glass import, Flutter GPU dependency, shader dependency, or vendor implementation dependency to core.

### Documentation and preview applications

The public website is `apps/docs`; the internal Flutter Web preview app is `apps/previews`. JavaScript workspace commands use pnpm from the repository root. The docs app uses static export with `/lumen/`; Flutter runtime assets use `/lumen/flutter/`.

The preview app uses one Flutter Web engine in multi-view mode. The host registers views with `addView` and removes them with `removeView`. Dart starts with `runWidget`, reconciles `FlutterView`s using `ViewCollection`, and validates versioned JSON-safe per-view initial data before selecting a scene from an explicit registry. Host theme updates are limited to Lumen style and brightness. Preview scenes import only the public `lumen_flutter` barrel.

React components may implement site navigation, dialogs, cards, search, code panels, and other website-only UI. They must not approximate or recreate Lumen component previews; previews use actual Flutter widgets. Keep docs and preview dependencies outside `packages/lumen_flutter`. The existing Pages workflow deploys only from pushes to `main`; changes on `beta` build and validate without deployment.

The vendored engine is an implementation detail. Keep vendor types behind the private adapter; application-facing APIs must use Lumen-owned names and types. Preserve required third-party license and attribution files when editing vendored code.

Core renderer contracts describe what a component requests, not how a renderer implements blur, refraction, shader uniforms, render passes, or GPU resources. A renderer must:
- decline unsupported materials or environments;
- report capabilities conservatively based on actual backend/platform/resource readiness;
- preserve the child, semantics, and interaction behavior;
- allow core fallback when no renderer is configured or the renderer cannot handle the request.

Never claim that a fallback provides full GPU geometry refraction or dispersion. Successful compilation is not evidence of runtime GPU support, visual correctness, or performance.

## 5. Component API conventions

- Prefix public types with `Lumen`.
- Use generic types where they improve type safety, e.g. `LumenSelect<T>`.
- Prefer immutable configuration and `const` constructors wherever practical.
- Use caller-provided `Widget` slots or `WidgetBuilder` where context is required.
- Use clear callback names and payloads; avoid hidden side effects.
- Document controlled/uncontrolled state behavior, precedence, initial values, and null semantics.
- Do not mutate caller-owned controllers, focus nodes, or collections.
- Dispose only resources created and owned by the component.
- Enforce disabled behavior for pointer, keyboard, and semantic activation paths.
- Keep component layout, input behavior, routing, persistence, and application state separate unless the component's responsibility explicitly requires otherwise.
- Reuse shared foundations only when multiple real consumers need the behavior.
- Keep implementation-specific helpers private.
- Before changing an exported API, inspect all internal usages, examples, tests, README snippets, and changelog implications.

Do not make components own application concerns unnecessarily:
- navigation primitives do not own routing;
- pagination does not fetch data;
- tables expose controlled sorting/selection rather than owning application data;
- toast presentation does not impose a global queue or timeout policy;
- command surfaces do not own global shortcuts or route presentation;
- layout groups do not take over the state of their children.

## 6. Theme and visual system

The seven built-in styles are defaults, not constraints. Each supports light and dark brightness; applications can supply a custom semantic color scheme.

Use semantic tokens such as foreground, muted foreground, border, accent, primary, destructive, focus, and their appropriate surfaces. Do not hard-code palette colors in components when a semantic token expresses the intent.

A component-specific constant is acceptable for intrinsic geometry (for example, an icon glyph size or minimum target size), but do not create a competing token system.

Interactive states must be visually distinguishable:
- resting;
- hovered where a hover-capable pointer exists;
- focused with visible focus indication;
- pressed;
- selected, checked, or expanded;
- disabled;
- invalid/destructive where relevant.

Do not communicate state through color alone. Use shared motion tokens and honor reduced-motion settings.

## 7. Accessibility and responsive behavior

Every interactive component must be reviewed for:

- keyboard reachability and operation;
- visible, unclipped focus feedback;
- correct roles, labels, values, selected/checked/expanded/disabled states, and semantic actions;
- no duplicate nested focus targets or redundant semantic actions;
- conventional keyboard behavior (Enter/Space activation, arrow navigation for related items, Escape dismissal);
- modal focus containment and focus restoration where applicable;
- disabled controls skipped by traversal and unable to activate;
- useful announcements for errors and important asynchronous state changes;
- text scaling without clipping or hiding essential controls;
- minimum 44 × 44 logical-pixel interactive targets unless a documented contextual exception applies;
- WCAG AA contrast targets: 4.5:1 normal text and 3:1 large text and meaningful non-text UI indicators;
- reduced-motion behavior that removes nonessential movement without removing state feedback.

Responsive rules:
- use incoming constraints rather than screen-size assumptions;
- account for visible viewport bounds and software keyboard insets in overlays;
- keep long overlay content scrollable;
- provide intentional overflow behavior for tables, tabs, and horizontal collections;
- avoid breakpoints when normal Flutter constraints solve the layout more robustly;
- preserve configured minimum panel extents in resizable layouts when space permits.

Do not claim full accessibility compliance based only on widget tests or static analysis. Real TalkBack/VoiceOver and device validation remain separate qualification work.

## 8. Flutter and Dart compatibility

Current repository validation uses Flutter **3.47.1** on the stable channel.

Package constraints are authoritative:
- `lumen_flutter`: Dart `>=3.4.0 <4.0.0`, Flutter `>=3.47.1`.
- `lumen_glass`: Dart `>=3.12.0 <4.0.0`, Flutter `>=3.47.1`.
- Both package examples require Flutter `>=3.47.1`.

Do not raise an SDK constraint casually. Before using a newer API, verify the minimum declared SDK supports it. If a change genuinely requires a higher minimum, update the relevant pubspec, documentation, examples, and CI version coherently, and explain the compatibility impact.

Do not assume core and Glass have identical platform or SDK requirements.

## 9. Repository map

- `README.md` — repository overview and entry points.
- `DESIGN.md` — design system, architecture, API, accessibility, and development principles.
- `.github/workflows/flutter-core.yml` — core package validation.
- `.github/workflows/flutter-glass.yml` — Glass analysis/tests/archive and web fallback validation.
- `.github/workflows/flutter-glass-native.yml` — Android and iOS native release compilation.
- `.github/workflows/lumen-gallery.yml` — combined static docs and Flutter preview build; Pages deploy is restricted to `main` pushes.
- `apps/docs/` — Next.js static documentation site.
- `apps/previews/` — Flutter Web multi-view preview application.
- `scripts/build-site.sh` — ordered Flutter asset and Next.js export build.
- `scripts/verify-site-output.sh` — static route and asset checks.
- `packages/lumen_flutter/` — core package, public barrel, source, tests, example, README, changelog, publishing guide.
- `packages/lumen_glass/` — optional extension, private engine, shaders, example, tests, engine architecture, and third-party notices.

Always inspect the current tree before relying on this map; repository structure can evolve.

## 10. Development and validation commands

The repository root pins Flutter **3.47.1 stable** in `.fvmrc`. When FVM is
available, use `fvm flutter` and `fvm dart` so local commands resolve the
project-pinned SDK. The `.fvm/` link and SDK cache are machine-local and must
not be committed. A global Flutter 3.47.1 installation may be used directly;
do not add machine-specific SDK paths or symlinks to the repository.

Run commands from the relevant package directory unless stated otherwise.

Website workspace (Node.js 22+, pnpm 12.23.0), from the repository root:
```sh
pnpm install --frozen-lockfile
pnpm lint
pnpm typecheck
pnpm test
pnpm build
pnpm verify:site
```

The `pnpm build` script builds Flutter previews, stages generated assets under `apps/docs/public/flutter/`, and creates the combined static export in `apps/docs/out/`. Browser QA uses Playwright to launch an existing Brave executable through `BRAVE_PATH`; do not install or download another browser.

Preview app:
```sh
cd apps/previews
flutter pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test
flutter build web --release --base-href /lumen/flutter/
```

Core:
```sh
cd packages/lumen_flutter
flutter pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test
dart pub publish --dry-run
```

Glass:
```sh
cd packages/lumen_glass
flutter pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test
dart pub publish --dry-run
```

Examples:
```sh
cd packages/lumen_flutter/example
flutter pub get
dart analyze
flutter run
```

```sh
cd packages/lumen_glass/example
flutter pub get
dart analyze
flutter run
```

For Glass web fallback validation:
```sh
cd packages/lumen_glass/example
flutter create . --platforms=web
flutter pub get
flutter build web --release
```

For Glass native build validation:
```sh
cd packages/lumen_glass/example
flutter create . --platforms=android
flutter pub get
flutter build apk --release
```

On macOS, iOS simulator compilation:
```sh
cd packages/lumen_glass/example
flutter create . --platforms=ios
flutter pub get
flutter build ios --simulator --no-codesign
```

Run the narrowest relevant checks while iterating, then run the complete affected-package validation before declaring completion. Do not claim a command passed unless it was actually run and its exit status was successful.

## 11. Tests and examples

- Add regression coverage for bug fixes.
- Test observable behavior, not private implementation details.
- Cover keyboard, semantics, disabled states, focus behavior, reduced motion, responsive constraints, and state ownership for interactive components where applicable.
- Use Flutter's existing test tooling; do not add a testing dependency without a concrete need.
- Keep examples compiling against the public package exports.
- Treat examples as user-facing documentation: avoid private imports and undocumented APIs.
- Do not inflate test count with redundant tests that assert the same behavior.
- Do not replace real validation with screenshots, badges, or prose claims.

## 12. Documentation and changelog rules

Documentation must reflect the implementation that exists now.

When behavior or public APIs change:
- update the relevant package README and/or `DESIGN.md`;
- add a concise changelog entry for meaningful user-visible changes;
- update examples and code snippets to compile against the exported API;
- document limitations and platform differences honestly;
- update architecture docs when ownership or dependency direction changes.

Do not:
- document planned features as implemented;
- claim device qualification, accessibility certification, or performance results without evidence;
- add CI-passed showcase text, success badges, or transient workflow-run claims to permanent docs;
- duplicate large sections of documentation across files when a canonical reference can be linked;
- leave stale commands, package versions, SDK constraints, or API examples.

Prefer concise, task-oriented documentation with one authoritative explanation per topic.

## 13. CI and GitHub Actions

Keep CI as small and targeted as possible without weakening required validation.

- Scope workflows to relevant package paths and the workflow files themselves.
- Use job-level change detection when it can safely skip expensive work for unaffected packages.
- A skipped job is acceptable only when its inputs truly did not change; ensure pull requests, pushes, manual dispatch, and relevant workflow-file changes behave correctly.
- Avoid duplicate analysis, tests, archive validation, or builds across workflows unless each serves a distinct platform or package requirement.
- Preserve core validation independently from optional Glass validation.
- Preserve Android/iOS native compilation and web fallback checks while those targets remain supported validation requirements.
- Keep permissions least-privilege.
- Pin tool versions to Flutter `3.47.1` consistently across all workflows.
- Keep `lumen-gallery.yml` scoped to docs, previews, core package inputs, and build scripts; validate on `beta` and `main` pushes and pull requests targeting those branches.
- Grant GitHub Pages write and OIDC permissions only to the deploy job, and deploy only after a successful push build on `main`.
- Do not enable, resume, or modify the paused Glass workflow feature-development status as part of website changes.
- Do not add matrix dimensions, services, caches, or actions without measurable value.
- Check workflow syntax and GitHub Actions expression semantics carefully, especially job outputs, path filters, and skipped-job dependencies.
- Never make a workflow green by suppressing failures or removing meaningful checks.

Current workflow responsibilities:
- `flutter-core.yml`: core dependency resolution, Dart analysis, tests, publish archive dry-run.
- `flutter-glass.yml`: Glass dependency resolution, analysis, tests, archive dry-run, example formatting/analysis, web fallback release build.
- `flutter-glass-native.yml`: Android APK and iOS simulator release compilation.
- `lumen-gallery.yml`: Next.js static export plus Flutter Web assets, with deployment restricted to successful `main` pushes.

If changing workflow boundaries or triggers, update this file and repository documentation to match.

## 14. Git and change management

### Commit discipline

- Do not create a commit for every small edit, file change, or intermediate step. Accumulate related work and commit it as one coherent, reviewable unit.
- Prefer fewer, meaningful commits that represent completed logical milestones (for example, one component or feature with its implementation, tests, and documentation) over a long sequence of tiny commits.
- Keep each commit focused on one logical concern. Do not combine unrelated features, fixes, refactors, or formatting churn merely to reduce the commit count.
- Do not create oversized "everything" commits. A commit should be large enough to capture a complete meaningful change, but small enough that its intent, behavior, and risk can be reviewed.
- Before committing, review the staged diff, ensure the change is internally consistent, and include relevant tests and documentation in the same commit when they belong to that change.
- Use clear conventional commit messages that describe the logical outcome, not the individual editing steps.
- Create commits at natural checkpoints, such as when a feature is complete and validated, a bug fix is verified, or a distinct phase is ready for review. Do not commit temporary, broken, or half-finished states just to save progress; preserve unfinished work in the working tree unless the user explicitly requests checkpoint commits.
- Never rewrite or squash published history unless explicitly requested.


- `beta` is the sole development branch. All development work, fixes, refactors, experiments, and routine updates must be made directly on `beta`.
- Do not create new branches for development, and do not create feature, fix, chore, or release branches. Do not switch to or continue work on another development branch; return to `beta` before making changes.
- Keep `main` as the stable branch. Do not commit directly to `main` unless explicitly instructed.
- Inspect the current branch and working tree before editing.
- Do not force-push, rewrite history, merge, or delete branches unless explicitly requested.
- Keep changes scoped to the requested task.
- Preserve unrelated user changes.
- Use clear conventional commit messages when asked to commit.
- Before a merge, review the full diff, check docs and changelogs, run affected validation, and inspect the latest CI result.
- Do not infer that a branch is ready to merge merely because one workflow passed.

## 15. Security, licensing, and supply chain

- Do not add secrets, tokens, private keys, credentials, or machine-specific paths to source control.
- Treat third-party code as untrusted until its provenance and license are understood.
- Preserve upstream attribution, notices, and license texts for vendored code.
- Do not remove a license file or alter attribution to make vendored code appear original.
- Keep GitHub Actions permissions minimal and avoid unnecessary third-party actions.
- Do not introduce network access, telemetry, or data collection into components without explicit product requirements and documentation.

## 16. Completion checklist

Before finishing a task, verify:

- [ ] The actual root cause and affected call sites were inspected.
- [ ] The implementation follows package ownership and dependency direction.
- [ ] No unnecessary abstraction, dependency, or speculative feature was added.
- [ ] Public exports and API behavior are intentional and documented.
- [ ] Accessibility, keyboard, semantics, reduced motion, and responsive behavior were considered.
- [ ] Relevant tests were added or updated.
- [ ] Formatting, analysis, and tests passed for affected packages, or any limitation is stated precisely.
- [ ] Examples and documentation match the shipped implementation.
- [ ] Changelog is updated when the change is user-visible.
- [ ] CI changes remain minimal and do not weaken validation.
- [ ] No unsupported claims about native-device qualification, performance, or accessibility were introduced.
- [ ] The final summary distinguishes completed work from checks not run.

When uncertain, inspect the code and current documentation rather than guessing. Preserve the architecture, solve the concrete problem, and leave the smallest maintainable change.
