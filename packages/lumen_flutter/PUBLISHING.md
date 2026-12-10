# Package release checklist

This checklist is for a future `lumen_flutter` release. The package is intentionally not being published as part of normal development.

## Before the first release

- [ ] Confirm the package name, version, description, homepage, repository, and issue tracker in `pubspec.yaml`.
- [ ] Confirm the minimum Dart and Flutter SDK constraints against the APIs used by the package.
- [ ] Review every public export in `lib/lumen_flutter.dart`; keep implementation-only helpers under `src/`.
- [ ] Review constructor signatures, nullability, controlled/uncontrolled state behavior, and breaking-change notes.
- [ ] Ensure README examples match the current public API.
- [ ] Ensure `CHANGELOG.md` contains the release notes for the exact version.
- [ ] Confirm the package-local MIT `LICENSE` is included.
- [ ] Review the package archive contents; retain the example and useful package documentation, and exclude generated caches/build output.
- [ ] Review all components for keyboard navigation, visible focus, semantic labels/state/actions, disabled behavior, minimum hit targets, large text, narrow layouts, and reduced-motion behavior.
- [ ] Check color contrast for every built-in style in light and dark modes, plus custom palettes.
- [ ] Verify supported Flutter platforms and document any limitations.

## Validation to perform before publishing

Run these locally from `packages/lumen_flutter` when the maintainer is ready:

```sh
flutter pub get
flutter analyze
flutter test
dart pub publish --dry-run
```

Also run the example app on representative mobile, web, and desktop targets where supported. Manually test keyboard-only use and screen-reader output.

## Release

- [ ] Update the package version and move the relevant changelog entries into that version section.
- [ ] Review the generated archive and dry-run warnings.
- [ ] Confirm the release commit and tag point to the intended source revision.
- [ ] Publish only after an explicit release decision.
- [ ] Verify the published package page, archive, README rendering, and installation instructions.

## Current status

No release has been published. CI is active. The December 10, 2026 [Flutter package quality run](https://github.com/PeshalaDilshan/lumen/actions/runs/48492672722) passed the core package analysis, test suite, and publish-archive validation. The checklist above remains a release gate: CI success does not complete manual accessibility, native-device, compatibility, versioning, or release-approval steps.
