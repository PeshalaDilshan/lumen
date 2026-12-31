# Lumen Next.js Docs and Flutter Previews Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Introduce a shadcn-inspired Next.js documentation website backed by a single multi-view Flutter Web preview runtime, while preserving the independently publishable `lumen_flutter` package and its current public deployment.

**Architecture:** `apps/docs` is a static-export Next.js App Router application using Fumadocs MDX and shadcn/ui site primitives. `apps/previews` is a Flutter Web app that depends on `packages/lumen_flutter` through a local path and renders registered previews in a shared Flutter multi-view engine. GitHub Pages receives a combined static artifact at the existing `/lumen/` URL.

**Tech Stack:** Next.js App Router, TypeScript, React, Tailwind CSS, shadcn/ui, Fumadocs MDX/static search, pnpm, Flutter 3.47.1 stable, Dart JS interop, GitHub Actions and GitHub Pages.

**Spec:** `docs/superpowers/specs/2026-12-31-lumen-nextjs-docs-flutter-previews-design.md`

## Global Constraints

- `beta` is the only development branch; do not create new branches.
- Keep `main` stable; never commit directly to it.
- Preserve `packages/lumen_flutter`, its public import, pubspec SDK constraints, published version, and independent publishing workflow.
- Keep `lumen_flutter` free of Material, Cupertino, website, and optional-extension dependencies.
- Keep `packages/lumen_glass` and its paused workflows out of scope.
- Pin Flutter 3.47.1 stable consistently with the existing repository.
- Website previews must render real package widgets; never recreate Flutter components in React.
- Next.js must export statically for `/lumen/`; do not require a Node.js server at request time.
- Use one Flutter multi-view engine for active previews, not one iframe/engine per component card.
- Preserve the existing public GitHub Pages URL and deploy only from `main`.
- Use pnpm for the Next.js workspace; do not include Dart packages or the Flutter preview project as JS workspace packages.
- Do not add Turborepo or speculative abstractions.
- Preserve unrelated files and user changes; group commits by coherent completed milestones.

## Review Focus

1. **GitHub Pages base paths:** Next.js routes, Next static assets, Flutter bootstrap, fonts, canvaskit/Wasm, and public assets must resolve below `/lumen/` and `/lumen/flutter/`.
2. **Multi-view lifecycle:** concurrent view creation, duplicate registration, unmount, route navigation, and browser resize must not leak or orphan Flutter views.
3. **Preview data validation:** unknown IDs, missing fields, and malformed or unexpected host data must safely fall back without dynamic imports or code execution.
4. **Theme synchronization:** switching any of the seven styles or light/dark mode must update mounted previews without corrupting independent per-preview interaction state.
5. **Static export compatibility:** dynamic docs routes, MDX content, and search must be generated at build time; no server-only Fumadocs/Next.js feature may break the export.

---

## Task 1: Establish the root JavaScript workspace and Next.js docs application

**Files:**
- Create: `package.json`
- Create: `pnpm-workspace.yaml`
- Create: `pnpm-lock.yaml`
- Create: `apps/docs/package.json`
- Create: `apps/docs/next.config.ts` or `next.config.mjs`
- Create: `apps/docs/tsconfig.json`
- Create: `apps/docs/postcss.config.mjs`
- Create: `apps/docs/eslint.config.mjs`
- Create: `apps/docs/app/layout.tsx`
- Create: `apps/docs/app/globals.css`
- Create: `apps/docs/app/page.tsx`
- Create: `apps/docs/components.json`
- Create: `apps/docs/source.config.ts`
- Create: `apps/docs/lib/source.ts`
- Create: `apps/docs/content/docs/index.mdx`
- Create: `apps/docs/app/docs/[[...slug]]/page.tsx`
- Create: `apps/docs/app/docs/layout.tsx`
- Modify: `.gitignore`

**Interfaces:**
- The root pnpm workspace includes `apps/docs` only. The Flutter app under `apps/previews` is built through root scripts and is not a pnpm workspace package.
- `apps/docs` exposes `dev`, `build`, `lint`, and `typecheck` scripts.
- The docs app exports `/lumen/` static output with directory-style route output.
- Fumadocs MDX is the canonical authoring pipeline for documentation and static search metadata.

- [x] **Step 1: Add root workspace metadata**
  
  Add a private root package manifest, pnpm workspace file, root scripts, Node.js engine floor of 22, and ignore entries for generated JS/Next outputs. Do not create a Turborepo configuration.

- [x] **Step 2: Scaffold the docs app with current compatible stable dependencies**
  
  Use Next.js App Router, TypeScript, React, Tailwind CSS, shadcn/ui primitives, Fumadocs MDX, and static search. Pin resolved versions in `pnpm-lock.yaml`. Set the docs workspace package name to `@lumen/docs` so root filters are deterministic.

- [x] **Step 3: Configure static export**
  
  Set Next.js `output: 'export'`, `basePath: '/lumen'`, and `trailingSlash: true`. Disable or avoid request-time features and use static Fumadocs search. Configure static route generation for MDX docs.

- [x] **Step 4: Build a minimal documentation shell**
  
  Add a working landing-route placeholder, docs layout, sidebar/navigation source, and one MDX introduction page. This is scaffolding, not the final visual redesign.

- [x] **Step 5: Install and validate**
  
  Run:
  ```bash
  pnpm install
  pnpm --filter @lumen/docs lint
  pnpm --filter @lumen/docs typecheck
  pnpm --filter @lumen/docs build
  ```
  Expected: lockfile is current, lint/typecheck pass, and `apps/docs/out/index.html` plus the generated docs route exist.

- [ ] **Step 6: Commit the workspace milestone**
  ```bash
  git add package.json pnpm-workspace.yaml pnpm-lock.yaml apps/docs .gitignore
  git commit -m "build: add Next.js documentation workspace"
  ```

## Task 2: Create the dedicated Flutter preview application and registry

**Files:**
- Create: `apps/previews/pubspec.yaml`
- Create: `apps/previews/analysis_options.yaml`
- Create: `apps/previews/lib/main.dart`
- Create: `apps/previews/lib/app/preview_app.dart`
- Create: `apps/previews/lib/registry/preview_registry.dart`
- Create: `apps/previews/lib/registry/preview_definition.dart`
- Create: `apps/previews/lib/previews/` scene files organized by component category
- Create: `apps/previews/test/preview_registry_test.dart`
- Create: `apps/previews/test/preview_configuration_test.dart`
- Create: `apps/previews/web/index.html`
- Create: `apps/previews/web/flutter_bootstrap.js`
- Modify: `packages/lumen_flutter/example/pubspec.yaml`
- Modify: `packages/lumen_flutter/example/lib/main.dart`
- Modify: `packages/lumen_flutter/example/test/widget_test.dart`
- Modify: `packages/lumen_flutter/example/README.md`

**Interfaces:**
- `apps/previews` depends on `lumen_flutter: path: ../../packages/lumen_flutter`.
- A preview definition contains a stable string ID, a builder receiving validated per-view configuration, and documentation-facing metadata only where Flutter needs it.
- The registry lookup returns a known preview definition or a safe unknown-preview fallback.
- The package example remains independently runnable and imports only `package:lumen_flutter/lumen_flutter.dart`.

- [x] **Step 1: Define the preview registry contract and tests**
  
  Write tests for a known preview ID, an unknown preview ID, invalid configuration, and deterministic registry lookup. Run the focused tests and verify they fail before implementing the registry.

- [x] **Step 2: Implement a minimal registry**
  
  Implement a versioned configuration with the fields `version`, `instanceId`, `previewId`, `style`, `brightness`, and `options`, plus an explicit allowlisted registry and strict validation. Do not use reflection, dynamic library loading, arbitrary class names, or executable source strings.

- [x] **Step 3: Create the Flutter preview project**
  
  Pin the app to the repository Flutter SDK, configure the web target, and add the local path dependency. Do not add dependencies to the published core package.

- [x] **Step 4: Extract real component scenes**
  
  Move the reusable component demonstrations and their meaningful interactions from the existing large package example into focused preview scene files. Preserve stateful interactions where they demonstrate actual package behavior. Do not perform unrelated UI redesign in this task.

- [x] **Step 5: Reduce the package example to a consumer example**
  
  Replace the large gallery as the package's example entry point with a compact application demonstrating package setup, theme selection, and representative public widgets. Keep the example test meaningful and preserve the Core CI commands.

- [x] **Step 6: Validate Flutter projects**
  
  Run:
  ```bash
  cd apps/previews
  flutter pub get
  dart format --output=none --set-exit-if-changed lib test
  dart analyze
  flutter test
  flutter build web --release --base-href /lumen/flutter/
  ```
  Then run Core CI's package/example checks from `packages/lumen_flutter`. Expected: both applications compile against the public core package; package pubspec and public API are unchanged.

- [ ] **Step 7: Commit the Flutter preview foundation**
  ```bash
  git add apps/previews packages/lumen_flutter/example
  git commit -m "feat: add dedicated Flutter preview application"
  ```

## Task 3: Implement Flutter Web multi-view embedding and the host bridge

**Files:**
- Create: `apps/previews/lib/embedding/multi_view_app.dart`
- Create: `apps/previews/lib/embedding/preview_view_data.dart`
- Create: `apps/previews/lib/embedding/preview_view_builder.dart`
- Create: `apps/previews/lib/embedding/preview_update_channel.dart`
- Modify: `apps/previews/lib/main.dart`
- Modify: `apps/previews/web/flutter_bootstrap.js`
- Create: `apps/docs/components/previews/flutter-runtime.tsx`
- Create: `apps/docs/components/previews/flutter-preview.tsx`
- Create: `apps/docs/components/previews/preview-manager.ts`
- Create: `apps/docs/components/previews/preview-types.ts`
- Create: `apps/docs/components/previews/preview-manager.test.ts`
- Create: `apps/previews/test/multi_view_app_test.dart`
- Create: `apps/docs/app/preview-check/page.tsx` (temporary or non-navigation integration fixture)
- Create: `apps/docs/tests/preview-embedding.spec.ts`
- Create: `apps/docs/playwright.config.ts`

**Interfaces:**
- The bootstrap exposes a single initialized Flutter app handle to the Next.js preview manager.
- The host manager provides mount, update, and unmount operations keyed by a stable preview instance ID. Each host element must reserve non-zero width and height and use `position: relative` plus `overflow: hidden` before mounting.
- Initial view data contains only validated preview ID and configuration values.
- Dart renders each attached FlutterView using `View` and `ViewCollection`; the root uses `runWidget` for multi-view mode.
- The update channel carries typed theme/brightness updates only; it does not accept source code, arbitrary imports, or executable callbacks from content metadata.

- [ ] **Step 1: Test the Dart multi-view lifecycle**
  
  Add widget tests around the multi-view root and view builder: no implicit view assumption, known scene selection, unknown scene fallback, and independent view configuration.

- [x] **Step 2: Implement the multi-view root**
  
  Observe view changes, reconcile the view map, create one `View` per attached FlutterView, and render the collection through `ViewCollection`. Remove stale view widgets when the browser detaches a view.

- [x] **Step 3: Enable the multi-view bootstrap**
  
  Use Flutter's current custom bootstrap contract and initialize the engine with `multiViewEnabled: true`. Call `runApp` on the engine to obtain the app handle, but use Dart's `runWidget` as the application entrypoint for the multi-view root.

- [x] **Step 4: Implement the typed browser manager**
  
  Load the bootstrap once, guard concurrent initialization, register host containers with `addView`, preserve the returned view ID, call `removeView` on disposal, and clean up registrations on route teardown. Handle script/build/initialization errors with a stable fallback state.

- [x] **Step 5: Implement theme propagation**
  
  Send the selected Lumen style and brightness through a typed update channel to active views. Verify that theme changes update previews without needlessly discarding component-local interaction state.

- [ ] **Step 6: Test host manager lifecycle**
  
  Test duplicate mount protection, one-time bootstrap initialization, unmount cleanup, failed initialization, and update delivery. Verify that two preview containers can mount different registered scenes. Read initial view configuration through Flutter's documented `dart:ui_web` `views.getInitialData(viewId)` API and validate the versioned allowlisted payload. Use Playwright for browser-level lifecycle assertions.

- [ ] **Step 7: Validate with a browser smoke test**
  
  Build and serve the preview app with the docs app's `/preview-check` integration fixture containing at least two preview host elements. Use a browser test to verify both Flutter views render into their intended containers, update on theme changes, and are removed when unmounted. Check the browser console for runtime errors.

  **Status:** blocked. Existing Brave launches, Flutter assets load from `/lumen/flutter/`, and `addView` returns two IDs. The hosts remain in `loading`; the final Brave run had one failed multi-view test and one passing docs/mobile test. Rendering, theme synchronization, and unmount are not verified.

- [ ] **Step 8: Commit multi-view integration**
  ```bash
  git add apps/previews apps/docs/components/previews
  git commit -m "feat: embed Flutter previews through multi-view runtime"
  ```

## Task 4: Build the Lumen documentation shell and component explorer

**Files:**
- Create: `apps/docs/app/(site)/layout.tsx`
- Create: `apps/docs/app/(site)/page.tsx`
- Create: `apps/docs/app/(docs)/docs/components/page.tsx`
- Create: `apps/docs/app/(docs)/docs/components/[slug]/page.tsx`
- Create: `apps/docs/components/layout/site-header.tsx`
- Create: `apps/docs/components/layout/docs-sidebar.tsx`
- Create: `apps/docs/components/layout/docs-toc.tsx`
- Create: `apps/docs/components/component-explorer/component-search.tsx`
- Create: `apps/docs/components/component-explorer/component-card.tsx`
- Create: `apps/docs/components/component-explorer/component-grid.tsx`
- Create: `apps/docs/components/code/dart-code-panel.tsx`
- Create: `apps/docs/content/docs/` component and guide MDX files
- Create: `apps/docs/lib/component-catalog.ts`
- Modify: `apps/docs/app/globals.css`
- Modify: `apps/docs/app/layout.tsx`

**Interfaces:**
- The initial preview payload is versioned: `version: 1`, `instanceId`, `previewId`, `style`, `brightness`, and JSON-safe `options`; TypeScript and Dart validate it before use.
- Component metadata has a stable slug, display name, category, concise description, supported preview ID, and Dart snippet/source reference.
- Each component catalog entry references a registered Flutter preview ID; a missing preview reference is a build/test failure rather than a silent React substitute.
- MDX documentation supplies explanatory content; component metadata drives cards and navigation.

- [x] **Step 1: Add catalog integrity tests**
  
  Test uniqueness of component slugs, valid categories, valid preview IDs, and non-empty Dart examples for catalog entries. Run tests before implementation and verify the invalid fixtures fail.

- [x] **Step 2: Build the component catalog**
  
  Add only the components that have real preview scenes and useful documentation. Keep catalogue metadata small and avoid duplicating API signatures that can be read from package documentation.

- [x] **Step 3: Build the documentation shell**
  
  Implement the top navigation, searchable/collapsible left navigation, content canvas, right-side table of contents where useful, responsive drawer behavior, and keyboard-accessible focus states. Follow the reference direction: dark-first near-black surfaces, fine low-contrast borders, readable typography, and a restrained accent. Use shadcn/ui site primitives and shared CSS variables for seven styles and light/dark modes.

- [ ] **Step 4: Build the component explorer**
  
  Add category filters, text search, a responsive card grid at `/components`, and component detail pages at `/components/[slug]` with live preview and Dart code tabs. Keep MDX documentation under `/docs` to avoid route ownership conflicts. Keep the single canonical catalog module at `apps/docs/lib/component-catalog.ts`; components consume it instead of maintaining a second catalog. The actual preview region must use the Flutter preview manager from Task 3.

- [ ] **Step 5: Connect global theme controls**
  
  Implement seven Lumen style choices and light/dark brightness in the Next.js UI. Persist the site selection locally where appropriate and propagate changes to active Flutter preview views.

- [x] **Step 6: Build real documentation pages**
  
  Add getting-started, installation, design-system, theming, accessibility, and representative component MDX pages. Ensure code snippets match the currently published package API.

- [ ] **Step 7: Validate routes and UX**
  
  Run:
  ```bash
  pnpm --filter @lumen/docs lint
  pnpm --filter @lumen/docs typecheck
  pnpm --filter @lumen/docs build
  ```
  Verify every generated component route exists in static output, search finds representative entries, and the layout works at narrow mobile and desktop widths.

  **Status:** static build, direct docs/component route navigation, and 390px mobile layout passed in Brave. Search UI behavior and Flutter preview rendering remain unverified; see Task 3 Step 7.

- [ ] **Step 8: Commit the documentation explorer**
  ```bash
  git add apps/docs
  git commit -m "feat: add Lumen documentation and component explorer"
  ```

## Task 5: Create the public landing page and showcase experience

**Files:**
- Create: `apps/docs/components/home/hero.tsx`
- Create: `apps/docs/components/home/install-command.tsx`
- Create: `apps/docs/components/home/component-showcase.tsx`
- Create: `apps/docs/components/home/theme-showcase.tsx`
- Create: `apps/docs/components/home/feature-grid.tsx`
- Modify: `apps/docs/app/(site)/page.tsx`
- Modify: `apps/docs/app/globals.css`

**Interfaces:**
- Landing page preview examples reuse the same registry IDs and Flutter preview manager as component pages.
- The hero communicates what Lumen is, how to install it, and where to explore real components.

- [x] **Step 1: Compose the landing page**
  
  Build the first-screen navigation and hero, installation/copy affordance, package/repository/API links, and a curated grid of genuine component previews.

- [x] **Step 2: Add the theme showcase**
  
  Demonstrate the seven styles and both brightness modes using the same global theme state and real Flutter previews.

- [x] **Step 3: Add responsive and reduced-motion behavior**
  
  Ensure landing previews have reserved dimensions, sensible mobile arrangement, visible focus, keyboard access, and reduced-motion support.

- [ ] **Step 4: Verify the landing page**
  
  Build static output and run desktop/mobile browser checks. Confirm that a non-preview route does not initialize the Flutter runtime, and the landing page loads it only when its preview region becomes visible.

- [ ] **Step 5: Commit the landing experience**
  ```bash
  git add apps/docs
  git commit -m "feat: add Lumen public landing page"
  ```

## Task 6: Integrate the combined GitHub Pages build and deployment

**Files:**
- Modify: `.github/workflows/lumen-gallery.yml`
- Create: `scripts/build-site.sh`
- Create: `scripts/verify-site-output.sh`
- Modify: `.gitignore`
- Modify: `apps/docs/next.config.ts` or `next.config.mjs`
- Modify: root `package.json`

**Interfaces:**
- Root `pnpm build` builds the Flutter preview app, stages its web output under the docs app public assets, then builds Next.js static output.
- The Pages artifact path is the Next.js `out` directory containing both generated site files and Flutter assets.
- The Pages build validates pushes to both `beta` and `main` plus pull requests targeting either branch. It deploys only after a successful push build on `main`.

- [ ] **Step 1: Add build output verification tests**
  
  Add a script that fails when expected static routes, Flutter bootstrap assets, Flutter build configuration, or runtime JS files are missing. Test it with a valid output and deliberately missing required files.

- [x] **Step 2: Implement ordered build scripts**
  
  Build `apps/previews` with `--base-href /lumen/flutter/`, copy the resulting web assets to the docs app's generated public Flutter directory, then run the Next.js static export. Ensure generated output is ignored and never copied into the published Flutter package.

- [x] **Step 3: Update the Pages workflow**
  
  Trigger build validation on relevant changes pushed to both `beta` and `main`, and on pull requests targeting either branch. A push to `beta` must build and validate but never deploy. A push to `main` builds and deploys only after validation succeeds. Restrict Pages permissions to the deploy job, retain concurrency cancellation, and upload one combined artifact.

- [x] **Step 4: Verify the static output**
  
  Run:
  ```bash
  pnpm install --frozen-lockfile
  pnpm build
  pnpm verify:site
  ```
  Expected: output contains `index.html`, generated docs/component routes, static search data, and `flutter/` runtime assets; no missing subpath references.

- [ ] **Step 5: Validate GitHub Pages paths locally**
  
  Serve the static output under a local `/lumen/` mount or path prefix. Test direct navigation and refresh for the homepage, docs pages, component detail pages, and Flutter preview assets. Verify no resource requests escape to the domain root.

  **Status:** `pnpm verify:site` and Brave direct-route/mobile checks passed. Workflow syntax was manually reviewed; workflow-aware parser validation is unavailable in this environment.

- [ ] **Step 6: Commit deployment integration**
  ```bash
  git add .github/workflows/lumen-gallery.yml scripts package.json pnpm-lock.yaml apps/docs .gitignore
  git commit -m "ci: deploy combined Lumen docs and Flutter previews"
  ```

## Task 7: Update repository guidance and perform full verification

**Files:**
- Modify: `README.md`
- Modify: `DESIGN.md`
- Modify: `AGENTS.md`
- Modify: `apps/docs/README.md`
- Create: `apps/previews/README.md`

**Interfaces:**
- Root documentation describes the current application/package boundaries and the canonical local development/build commands.
- Agent instructions retain all existing Core/Glass architectural requirements and add the new docs/preview boundaries.

- [x] **Step 1: Update the repository map and commands**
  
  Document the public site, docs app, Flutter preview app, package example, independent package validation, and Pages deployment. Preserve the current Glass pause status and rules.

- [x] **Step 2: Validate documentation examples**
  
  Check every new command and path against the actual scripts and repository tree. Ensure the package README and pubspec remain package-focused and do not accidentally become website build instructions.

- [ ] **Step 3: Run full affected validation**
  
  Run:
  ```bash
  pnpm install --frozen-lockfile
  pnpm lint
  pnpm typecheck
  pnpm build
  pnpm verify:site
  cd apps/previews && flutter pub get && dart analyze && flutter test
  cd ../../packages/lumen_flutter && flutter pub get && dart format --output=none --set-exit-if-changed lib test && dart analyze && flutter test && dart pub publish --dry-run
  cd example && flutter pub get && dart analyze && flutter test
  ```
  Expected: all relevant checks pass; no package API or version changes; Core CI remains independent.

- [ ] **Step 4: Review deployment and browser behavior**
  
  Use the latest successful Pages workflow and a real browser to verify the deployed site, all main routes, preview loading, theme updates, mobile layout, keyboard access, and console/network errors. Do not infer deployment success from a build-only job.

- [ ] **Step 5: Commit repository guidance**
  ```bash
  git add README.md DESIGN.md AGENTS.md apps/docs/README.md apps/previews/README.md
  git commit -m "docs: document Lumen website and preview architecture"
  ```

---

## Final self-review checklist

- [ ] The plan covers every goal and acceptance criterion in the spec.
- [ ] The package source and local dependency direction are explicit.
- [ ] The multi-view engine and host lifecycle are both covered by tests.
- [ ] The static export and GitHub Pages base paths are verified.
- [ ] The existing package example and Core CI are preserved.
- [ ] Glass and its paused workflows are untouched.
- [ ] Generated Flutter/Next outputs are not committed or published in the package archive.
- [ ] The implementation can be delivered in coherent milestones without a branch or history rewrite.
