# lumen_flutter 0.2.0 release checklist

This checklist tracks the first pub.dev release of `lumen_flutter`. The package
metadata currently declares version `0.2.0`. Do not publish until every
release-blocking manual review below is complete and the maintainer explicitly
approves publication.

## Confirmed in the repository and CI

- [x] Package name, version, description, homepage, repository, issue tracker,
      topics, and SDK constraints are present in `pubspec.yaml`.
- [x] The package declares Flutter `>=3.47.1`; the core CI workflow uses
      Flutter 3.47.1 stable.
- [x] The runtime dependency list contains only the Flutter SDK.
- [x] The package-local MIT `LICENSE` exists.
- [x] `.pubignore` excludes Dart/Flutter generated caches and build output.
- [x] The `0.2.0` changelog section exists and the duplicate entry has been
      corrected.
- [x] Core CI on the release-candidate commit completed dependency resolution,
      Dart formatting, static analysis, package tests, and
      `dart pub publish --dry-run`.

These checks establish repository and automated-validation status only. They
do not certify the public API, accessibility, platform behavior, or readiness
for a production application.

## Manual release gates — still required

- [ ] Review every public constructor and exported type for naming,
      nullability, default values, callback contracts, and const usability.
- [ ] Review controlled/uncontrolled state behavior, controller ownership,
      disposal, and breaking-change implications across the public API.
- [ ] Review the README's Dart snippets against the public barrel and compile
      representative examples. The README is documentation; the core CI
      workflow does not currently compile Markdown code fences.
- [ ] Audit interactive components for keyboard reachability and operation,
      visible focus, semantic roles/labels/states/actions, disabled behavior,
      focus containment/restoration, and minimum target sizes.
- [ ] Verify text scaling, narrow constraints, software-keyboard insets, and
      reduced-motion behavior in representative component states.
- [ ] Measure text and non-text contrast for all seven built-in styles in both
      light and dark brightness, plus representative custom color schemes.
- [ ] Verify platform support and limitations against actual package APIs and
      the Flutter targets the maintainer intends to support. Document any
      exclusions before release.
- [ ] Run and inspect the final archive dry-run from the exact committed
      release tree; resolve all warnings that affect package contents or
      pub.dev validation.
- [ ] Confirm the release commit, version, and annotated Git tag are aligned.
- [ ] Obtain explicit maintainer approval before publishing.

Do not mark a manual gate complete based only on static analysis, widget tests,
a successful archive dry-run, or an unverified documentation claim. In
particular, do not claim TalkBack/VoiceOver qualification or full accessibility
compliance without real assistive-technology testing.

## Automated validation

Run from `packages/lumen_flutter` using Flutter 3.47.1 stable:

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test
dart pub publish --dry-run
```

Validate the example separately from `packages/lumen_flutter/example`:

```sh
flutter pub get
dart analyze
flutter test
```

If the example has format-checked source or tests, also run:

```sh
dart format --output=none --set-exit-if-changed lib test
```

For device and platform qualification, run the example on the intended mobile,
web, and desktop targets. Automated CI compilation is not equivalent to
real-device interaction or assistive-technology testing.

## Publication procedure

1. Complete every manual release gate and review the final package archive.
2. Confirm `version: 0.2.0` is still the intended version and that the
   changelog describes the contents of that exact release.
3. Confirm the release tag points to the reviewed commit. Use a package-scoped
   tag such as `lumen_flutter-v0.2.0` so it is unambiguous in this monorepo.
4. From `packages/lumen_flutter`, run `dart pub publish` only after explicit
   maintainer approval and authentication with the intended pub.dev account.
5. Verify the published pub.dev page, archive contents, README rendering,
   dependency metadata, and installation command.
6. Create or update the GitHub release using the same tag and release notes.

## Current status

The repository is preparing version `0.2.0`; this checklist does not assert
that the package is published. Core CI has validated formatting, analysis,
tests, and the publish archive dry-run on the current release-candidate
commit. The manual gates above remain open until someone performs and records
those reviews. No pub.dev publication or GitHub release is performed by this
checklist.
