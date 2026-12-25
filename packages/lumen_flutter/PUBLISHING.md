# lumen_flutter 0.2.0 release checklist

This checklist is the execution record for the lumen_flutter 0.2.0 release.
It separates checks supported by repository evidence from qualification that
requires a real device, assistive technology, or the authenticated publisher
account.

## Package and repository checks

- [x] Package name, version, description, homepage, repository, issue tracker,
      topics, and SDK constraints are present in pubspec.yaml.
- [x] The package requires Flutter >=3.47.1; CI pins Flutter 3.47.1 stable.
- [x] The runtime dependency list contains only the Flutter SDK.
- [x] The package-local MIT LICENSE exists.
- [x] .pubignore excludes generated caches and build output.
- [x] The 0.2.0 changelog entry is present and the duplicated component entry
      has been corrected.
- [x] The public barrel is the documented application import; implementation
      files remain under lib/src/.
- [x] Core's package boundary is Flutter-native and does not add Material,
      Cupertino, Glass, or other third-party runtime dependencies.

## Automated validation

- [x] Core CI resolves dependencies, checks Dart formatting, runs static
      analysis and package tests, and validates the pub.dev archive.
- [x] The example app resolves dependencies, passes static analysis, and runs
      widget tests, including executable smoke coverage for the README quick
      start and translucent-surface examples.
- [x] Contrast regression tests cover all seven built-in styles in light and
      dark brightness, checking semantic text pairs plus input and focus
      indicators against background and surface.
- [x] Baseline light and dark semantic color schemes receive the same contrast
      checks.
- [x] Glass compatibility validation and native Android/iOS release compilation
      are retained as repository integration checks.

CI evidence must be attached to the exact final release commit after the last
change. A previous successful run does not validate a later commit.

## Source-level review

- [x] Public exports, package metadata, dependency direction, and the public
      import path were checked against the package layout.
- [x] The README installation instructions use flutter pub add lumen_flutter
      and pin the compatible ^0.2.0 version.
- [x] Representative README code is compiled and exercised by the example
      widget tests.
- [ ] Complete constructor-by-constructor review of every exported widget,
      including naming, nullability, defaults, callback payloads, and const
      usability.
- [ ] Complete controlled/uncontrolled state review, including precedence,
      controller ownership, disposal, and downstream compatibility.
- [ ] Compile every remaining standalone README code fence; the example smoke
      tests cover the quick start and surface example, not every documentation
      fragment.

## Accessibility, responsive behavior, and visual qualification

- [x] Existing automated tests cover representative keyboard operation,
      semantic labels and roles, disabled behavior, focus restoration, dialog
      keyboard insets, constraint-driven layouts, and reduced-motion settings.
- [x] Built-in theme contrast is tested at WCAG AA thresholds for normal text
      (4.5:1) and meaningful input/focus indicators (3:1).
- [ ] Complete a component-by-component accessibility audit for keyboard
      behavior, semantics, focus visibility, target sizes, and disabled states.
- [ ] Verify text scaling and narrow layouts across representative component
      states on real devices.
- [ ] Verify arbitrary custom color schemes in the consuming application.
      Custom colors are caller-supplied and cannot be guaranteed by the built-in
      palette tests.
- [ ] Perform TalkBack and VoiceOver testing. Widget tests do not qualify real
      assistive-technology behavior.
- [ ] Run the core example on each platform the maintainer intends to support
      and record platform-specific limitations.

Do not describe the package as accessibility-certified or device-qualified
without completing the corresponding real-world validation.

## Release execution

- [x] Maintainer has explicitly authorized proceeding with the 0.2.0 release.
- [ ] Confirm all release-blocking review items are complete or explicitly
      accepted as documented limitations.
- [ ] Merge the reviewed beta integration PR into main after its latest
      applicable CI checks pass.
- [ ] Create the annotated package-scoped tag lumen_flutter-v0.2.0 pointing
      to the exact reviewed release commit.
- [ ] From packages/lumen_flutter, run the authenticated publication command:

~~~sh
dart pub publish
~~~

- [ ] Verify the pub.dev package page, version, archive contents, README
      rendering, dependency metadata, and installation command.
- [ ] Create the GitHub release against lumen_flutter-v0.2.0 using the
      0.2.0 changelog notes.

## Commands

Run from packages/lumen_flutter with Flutter 3.47.1 stable:

~~~sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test
dart pub publish --dry-run
~~~

Run from packages/lumen_flutter/example:

~~~sh
flutter pub get
dart analyze
flutter test
~~~

The final archive dry-run must be run against the exact commit that is tagged
and published. The authenticated dart pub publish step requires the
maintainer's pub.dev account authorization.
