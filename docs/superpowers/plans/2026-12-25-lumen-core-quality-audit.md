# Lumen Core Quality Audit

Audited on 2026-12-25 against the `beta` branch at `188e143`.

## Verified baseline

- Public barrel exposes 200 unique `Lumen*` declarations: 172 components, 20
  foundation declarations, 3 material contracts, and 5 rendering contracts.
- `lumen_flutter` has no runtime dependency beyond the Flutter SDK.
- No `package:flutter/material.dart` or `package:flutter/cupertino.dart` import
  exists under the core `lib/` tree.
- The public barrel, package README, example, and catalog were reviewed for
  export and naming consistency. Public types use the `Lumen` prefix and the
  package boundary remains renderer-neutral.
- Existing tests cover representative behavior for controlled state,
  keyboard activation, semantics, disabled controls, focus restoration,
  reduced motion, narrow constraints, overlays, async/data states, and theme
  tokens. The full core suite passed with 87 tests.

## Findings by severity

### Critical — none found

No dependency-direction violation, Material/Cupertino import, failing core
analysis, or failing core test was found.

### High — none found in repository automation

Core CI preserved the latest-commit gate, concurrency, permissions, and path
filters. The missing Dart format check was added before analysis, tests, and
publish dry-run.

Native-device accessibility, visual, and performance qualification remains an
explicit release activity; widget tests do not establish those results.

### Medium — follow-up quality work

- The 200-API catalog is broad, while test coverage is behavioral and
  representative rather than exhaustive for every public type. Add focused
  tests when changing a component, prioritizing keyboard/focus and semantics
  paths.
- The package has no generated API coverage threshold. A future threshold is
  only worthwhile once the public component test matrix is intentionally
  organized; adding a percentage gate now would reward superficial tests.

### Low — documentation/tooling

- The example README previously contained Flutter's default template text; it
  now documents the gallery workflow and public-API expectation.
- The catalog previously repeated delivered APIs in its deferred backlog; that
  contradiction is corrected.

## SDK and development decision

The root `.fvmrc` pins Flutter 3.47.1 stable and `.fvm/` is ignored. Current
FVM documentation supports project resolution through `fvm use 3.47.1` and the
`.fvm/flutter_sdk` link. The existing `/home/peshala/flutter` installation was
verified locally as Flutter 3.47.1 stable. Current FVM documentation does not
provide a supported way for this project to make that arbitrary system path an
FVM project cache entry without importing or copying it, so no undocumented
symlink or cache manipulation was added. Developers may continue using the
verified global SDK directly, or let FVM manage its normal machine-local cache
when they want `fvm flutter` commands.
