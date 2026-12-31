# Lumen Next.js Documentation and Flutter Preview Architecture

**Status:** Approved design  
**Date:** 31 December 2026  
**Target branch:** \`beta\`  
**Scope:** Repository architecture and the first documentation/preview platform

## Intent

Evolve Lumen from a repository centered on publishable Flutter packages into a maintainable Flutter design-system project with a first-class developer website. The website should provide the polished, shadcn-inspired experience discussed in the project: a landing page, searchable component explorer, documentation, theme exploration, and real interactive previews.

The website must not reimplement Lumen widgets in React. The Flutter package remains the source of truth; React/Next.js provides the documentation and website experience, while Flutter Web renders the actual package widgets.

## Audience and success

The primary audience is Flutter developers evaluating, learning, and adopting \`lumen_flutter\`.

The architecture succeeds when:

- The public website is easy to navigate, searchable, responsive, and statically hosted at \`https://peshaladilshan.github.io/lumen/\`.
- Component previews render actual widgets imported from the local \`packages/lumen_flutter\` package.
- Multiple visible previews can be hosted by one Flutter Web engine through embedded multi-view mode rather than starting a separate engine for every card.
- Preview views can be added and removed as the user navigates or scrolls.
- The seven Lumen styles and light/dark modes can be demonstrated without duplicating the package theme implementation in React.
- The published \`lumen_flutter\` package remains independently installable and publishable.
- The existing package example remains a small, compiling consumer example.
- Core package validation and publishing remain independent from website builds.

## Current repository facts

At the time of this design:

- \`beta\` is the sole development branch; \`main\` is stable.
- \`packages/lumen_flutter\` is the active, published Flutter core package.
- \`packages/lumen_flutter/example\` currently contains a large gallery implementation and is validated by Core CI.
- \`packages/lumen_glass\` is an optional extension whose feature development is paused. It is outside this work.
- \`.github/workflows/lumen-gallery.yml\` currently builds the Flutter example and deploys it to GitHub Pages from \`main\`.
- Flutter 3.47.1 stable is pinned by the repository and is the current CI SDK.

## Visual direction

The two user-provided shadcn-inspired references define different parts of the site:

- **Landing page:** dark-first, restrained hero; clear package positioning and install action; curated grid of real component previews.
- **Component explorer:** top navigation, searchable/collapsible left sidebar, category filters, and responsive preview-card grid. Individual component pages provide a focused preview/code/documentation layout.

Use near-black/charcoal surfaces, subtle layers and borders, readable typography, and a restrained accent. Expose all seven Lumen styles and light/dark controls through shared site theme state. The React site may map those theme choices to its own CSS variables; Flutter previews receive the same selected style/brightness and build their real Lumen theme. The references are inspiration, not pixel-for-pixel cloning.

## Goals

1. Introduce a clear \`apps/\` and \`packages/\` monorepo boundary.
2. Create \`apps/docs\`, a Next.js App Router application for the public website and documentation.
3. Create \`apps/previews\`, a dedicated Flutter Web application that depends on \`lumen_flutter\` through a local path dependency.
4. Embed the Flutter preview app into Next.js with Flutter Web multi-view support.
5. Build the docs site as static output for GitHub Pages, retaining the current public URL.
6. Reorganize the existing large gallery into reusable Flutter preview scenes while keeping \`packages/lumen_flutter/example\` as a minimal consumer example.
7. Make preview loading, view lifecycle, theme updates, and error states explicit and testable.
8. Update repository instructions, documentation, scripts, and the Pages workflow to match the new structure.

## Non-goals

- Do not change or expand the public \`lumen_flutter\` API for the website.
- Do not change the published package version or publish a package release as part of this architecture work.
- Do not resume, refactor, or add features to \`lumen_glass\`.
- Do not rebuild Flutter component previews as React components or screenshots.
- Do not introduce a backend, database, account system, server-side search service, analytics, telemetry, or paid hosting.
- Do not add Turborepo or other orchestration infrastructure without a demonstrated need.
- Do not change the GitHub Pages URL or introduce a separate hosting provider in this phase.

## Approaches considered

### 1. Next.js documentation with a shared Flutter multi-view runtime — selected

Next.js owns the document shell, routes, content, search, navigation, code examples, and site-level controls. A separate Flutter Web app renders real Lumen widgets into host elements created by Next.js. The host initializes one Flutter engine in embedded multi-view mode and adds/removes views as previews mount and unmount.

**Why selected:** It matches the requested shadcn-style developer experience while retaining the real Flutter package as the only implementation of Lumen components. Flutter documents direct DOM multi-view embedding as a way to render multiple Flutter views inside another web application using one engine and JavaScript context.

### 2. One Flutter iframe per component preview

Each preview is an independent Flutter Web page inside an iframe.

**Trade-off:** It provides stronger JavaScript, DOM, and CSS isolation, but every iframe initializes its own Flutter engine and runtime. That is an expensive default for a grid of many component previews. Keep this as a fallback only if direct embedding proves incompatible with a required browser or component behavior.

### 3. Flutter renders the whole website

The landing page, documentation shell, navigation, and component browser are all written in Flutter Web.

**Trade-off:** This preserves one language but makes the documentation website less natural to build and maintain as a conventional web developer experience. It is not the direction selected.

### 4. React recreates the component previews

The Next.js site renders visual approximations of Lumen widgets using React.

**Trade-off:** It may be quick to prototype, but previews can drift from the actual Flutter implementation and misrepresent behavior. This is explicitly rejected.

## Target repository structure

\`\`\`text
lumen/
├── apps/
│   ├── docs/                 # Next.js public website and documentation
│   └── previews/             # Flutter Web preview runtime
├── packages/
│   ├── lumen_flutter/        # Independently publishable Flutter core
│   │   └── example/          # Minimal package consumer example
│   └── lumen_glass/          # Existing optional extension; paused
├── docs/
│   └── superpowers/
│       ├── specs/
│       └── plans/
├── scripts/
├── .github/
├── AGENTS.md
├── DESIGN.md
└── README.md
\`\`\`

The website is an application, not a Dart package. The preview runtime is also an application, not a published package. The existing package paths remain unchanged.

## Application responsibilities

### \`apps/docs\`

- Next.js App Router, TypeScript, React, Tailwind CSS, and shadcn/ui source components for website-only UI.
- Fumadocs MDX for authored documentation and generated documentation navigation.
- A custom Lumen component-explorer experience, including searchable categories, preview cards, component detail pages, code examples, theme controls, and responsive layouts.
- Static search indexes; no request-time search server.
- Static route generation for documentation and component pages.
- The actual published package remains the authoritative source for API behavior and public Dart snippets.

The docs website may use React components for its sidebar, dialogs, tabs, search, code panels, cards, and navigation. It must not use React to impersonate a Flutter component preview.

### \`apps/previews\`

- A Flutter 3.47.1 stable web application.
- A local dependency on \`../../packages/lumen_flutter\`.
- A registry of stable preview identifiers mapped to real Lumen widget demonstrations.
- A multi-view root that uses \`runWidget\`, creates a \`View\` for each attached \`FlutterView\`, and groups views in \`ViewCollection\`.
- Per-view configuration for preview ID, Lumen style, brightness, and validated example parameters.
- Per-view state isolation unless a shared state is an intentional part of a particular demonstration.
- No dependency on private implementation paths from \`lumen_flutter\`.

The preview registry must be an explicit allowlist. Unknown preview identifiers or invalid configuration must render a clear fallback rather than attempting dynamic code execution or importing arbitrary names.

### \`packages/lumen_flutter/example\`

Remain a small, conventional application showing how a package consumer installs and uses the public package barrel. It must continue to resolve the package using the local package path and remain covered by Core CI.

### \`packages/lumen_glass\`

No changes are planned. Keep the existing paused status and workflow behavior intact.

## Preview integration contract

Flutter's documented embedded mode is the selected integration:

1. Next.js creates a stable host element for a preview.
2. A client-side preview manager loads the Flutter bootstrap script only when a preview is needed.
3. The bootstrap initializes the engine with \`multiViewEnabled: true\`, runs the Flutter app, and exposes the returned app handle to the host integration.
4. The host calls \`addView\` with the host element and a typed initial-data object.
5. Dart reads the per-view initial data for the attached \`viewId\`, validates it against the preview registry, and builds the selected component scene inside a \`View\`.
6. The Flutter root maintains a \`ViewCollection\` as views are attached and removed.
7. When a preview is unmounted, the host calls \`removeView\` and releases its registration.
8. A small typed host-to-preview update mechanism propagates global style and brightness changes to active views. It must not accept executable code or arbitrary imports.

The bridge should use Flutter's supported web initialization and JavaScript interoperability APIs. It must not depend on deprecated loader entrypoints or assume that \`runApp\` is valid when no implicit view exists; Flutter's current multi-view instructions call for \`runWidget\`.

### Lifecycle and performance

- One engine is shared by active preview views on a page; do not create one engine per card.
- The engine itself is lazy-loaded. Pages without visible previews must not initialize it.
- Use intersection-based mounting and a small prefetch window for below-the-fold previews.
- Remove views when their host is disposed or permanently leaves the active preview window.
- Reserve host dimensions before attaching the Flutter view to avoid layout shifts.
- Keep host CSS dimensions and Flutter view constraints consistent.
- Measure actual initial JS/Wasm and asset transfer sizes after the first working build; do not treat the GitHub Pages artifact archive size as the user's browser download size.
- If multi-view embedding fails a required behavior or supported-browser check, stop and document the evidence before switching to an iframe-based fallback.

## Documentation and component content

- MDX owns explanatory documentation, installation guidance, design-system guides, and component reference pages.
- A component metadata source defines each component's title, category, description, preview ID, and Dart example reference.
- Preview IDs map to explicit Flutter scenes in \`apps/previews\`.
- The component explorer must show an actual Flutter preview, a code view, and relevant variants/states where the component supports them.
- Provide textual descriptions and code alongside previews so the documentation remains useful when the Flutter runtime is loading or unavailable.
- Do not document unsupported component variants or claim that an interaction works unless the Flutter preview demonstrates it.

## Static hosting and URL behavior

- Preserve \`https://peshaladilshan.github.io/lumen/\`.
- Configure Next.js static export with the \`/lumen\` base path and directory-style trailing-slash output to support GitHub Pages subpath hosting and direct navigation to generated pages.
- Build the Flutter preview app into a dedicated static asset directory under the Next.js public output, using a matching \`/lumen/flutter/\` asset base.
- The combined Pages artifact must contain the Next.js static export and the Flutter runtime assets.
- Update the existing Pages workflow rather than creating a competing deployment workflow.
- Deploy only from \`main\`; validate pull requests targeting the stable deployment branch without publishing preview changes to the public site.
- Keep the existing public deployment live while work proceeds on \`beta\`; it changes only after the completed work reaches \`main\`.

Next.js static export does not support features that require a request-time Node.js server, such as server actions, request-dependent route handlers, cookies, rewrites, or runtime image optimization. Fumadocs must be configured for static output and static search indexes.

## Tooling choices

- Root JavaScript workspace uses pnpm and contains the Next.js docs app.
- \`apps/previews\` remains a normal Flutter project and is not treated as a pnpm package.
- Do not include Dart package directories in JavaScript workspace patterns.
- Use the current mutually compatible stable releases of Next.js, React, Fumadocs, Tailwind CSS, and shadcn/ui at implementation time; pin resolved versions in the lockfile.
- Use Node.js 22 or newer for the current Fumadocs toolchain.
- Do not add Turborepo initially. Root scripts are sufficient for the two applications and their ordered build.
- Continue using the repository-pinned Flutter 3.47.1 stable SDK.
- Do not add a runtime dependency to \`lumen_flutter\`.

## CI and deployment boundaries

- Core package validation remains scoped to \`packages/lumen_flutter/**\` and its own workflow.
- Website validation covers docs sources, Next.js configuration, and root JavaScript workspace files.
- Preview validation covers \`apps/previews/**\`, \`packages/lumen_flutter/**\`, and the Flutter SDK pin.
- The Pages deployment workflow builds Flutter previews first, stages their web output into the docs app, builds the Next.js static export, and uploads one combined artifact.
- The deployment job requires the successful build job and has Pages permissions only.
- Push deployment is restricted to \`main\`; pull requests must build and validate without deploying.
- Keep latest-commit cancellation behavior for deployment builds where appropriate.
- Do not modify the paused Glass workflows as part of this work.

## Compatibility and repository rules

- \`beta\` remains the only development branch. Do not create another branch.
- Do not commit directly to \`main\`.
- Preserve published package path \`packages/lumen_flutter\`, public import \`package:lumen_flutter/lumen_flutter.dart\`, pubspec constraints, package version, and release history.
- Do not alter or remove public APIs merely because the new website does not currently call them.
- Keep core free of Material, Cupertino, website, and optional-extension dependencies.
- Preserve current tests and add equivalent coverage when moving or extracting gallery behavior.
- Update \`AGENTS.md\`, \`README.md\`, and \`DESIGN.md\` so the repository map, development commands, CI responsibilities, and application/package boundaries remain accurate.

## Acceptance criteria

1. The repository has the target \`apps/docs\` and \`apps/previews\` boundaries without moving the published package.
2. \`apps/docs\` builds as a static Next.js export and supports the \`/lumen/\` GitHub Pages base path.
3. MDX documentation pages and static search output are generated without a request-time server.
4. \`apps/previews\` builds with Flutter 3.47.1 and imports the local core package.
5. A browser smoke test demonstrates that one Flutter engine can render at least two different Lumen preview scenes into separate host elements.
6. The host can remove a preview view without leaving an attached canvas or active registration behind.
7. Invalid preview identifiers produce a safe fallback.
8. The docs style/brightness control updates active preview scenes.
9. Preview runtime loading is deferred until a preview is needed, and non-preview pages do not load Flutter assets.
10. The minimal package example, Core CI, package archive validation, and pubspec constraints remain intact.
11. The existing GitHub Pages workflow deploys the combined static site only from \`main\`, and direct links to documentation pages work after deployment.
12. The public URL remains \`https://peshaladilshan.github.io/lumen/\`.

## External technical references

- [Flutter: Add Flutter to any web application — embedded multi-view, lifecycle, view configuration, and host requirements](https://docs.flutter.dev/platform-integration/web/embedding-flutter-web)
- [Flutter: Web app initialization and custom bootstrap](https://docs.flutter.dev/platform-integration/web/initialization)
- [Next.js: Static exports and supported/unsupported features](https://nextjs.org/docs/app/guides/static-exports)
- [Fumadocs: Static build and static search](https://www.fumadocs.dev/docs/deploying/static)
- [shadcn/ui repository structure](https://github.com/shadcn-ui/ui)
