# Package release checklist

This checklist is for a future `lumen_flutter` release. The package is intentionally not being published as part of normal development.

## Before the first release

- [x] Confirm the package name, version (`0.2.0`), description, homepage, repository, and issue tracker in `pubspec.yaml`.
- [x] Confirm the declared Dart (`>=3.4.0 <4.0.0`) and Flutter (`>=3.47.1`) SDK constraints against the current package validation SDK.
- [x] Review the public barrel in `lib/lumen_flutter.dart`; implementation files remain under `src/`.
- [ ] Review constructor signatures, nullability, controlled/uncontrolled state behavior, and breaking-change notes.
- [x] Ensure README examples match the current public API; package analysis and example validation pass.
- [x] Ensure `CHANGELOG.md` contains the current `0.2.0` release notes.
- [x] Confirm the package-local MIT `LICENSE` is included in the publish archive.
- [x] Review the package archive contents; it includes the example and package documentation and excludes generated caches/build output.
- [ ] Review all components for keyboard navigation, visible focus, semantic labels/state/actions, disabled behavior, minimum hit targets, large text, narrow layouts, and reduced-motion behavior.
- [ ] Check color contrast for every built-in style in light and dark modes, plus custom palettes.
- [ ] Verify supported Flutter platforms and document any limitations.

## Validation to perform before publishing

Run these locally from `packages/lumen_flutter` when the maintainer is ready:

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
dart pub publish --dry-run
```

Package validation completed for version `0.2.0`: dependency resolution,
formatting, analysis, tests, and archive dry-run passed. The dry-run warned
that release files are modified in Git; rerun it from the committed release
tree to get a clean-worktree result.

Validate the packaged example from `packages/lumen_flutter/example`:

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test
```

Example dependency resolution, formatting, analysis, and tests passed during
the `0.2.0` preparation.

Also run the example app on representative mobile, web, and desktop targets where supported. Manually test keyboard-only use and screen-reader output.

## Release

- [ ] Update the package version and move the relevant changelog entries into that version section.
- [ ] Confirm the SDK constraints and package metadata still match the release target.
- [ ] Review the generated archive and dry-run warnings.
- [ ] Confirm the release commit and tag point to the intended source revision.
- [ ] Publish only after an explicit release decision.
- [ ] Verify the published package page, archive, README rendering, and installation instructions.

## Current status

No release has been published. The repository has automated validation, but the checklist above remains a release gate. Automated checks do not complete manual accessibility, native-device, compatibility, versioning, or release-approval steps.
