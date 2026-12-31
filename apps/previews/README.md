# Lumen Flutter previews

This Flutter Web application contains real widgets from `lumen_flutter` for the static documentation site. It is a repository application, not a published package. Flutter unit tests and the web release build pass, but the browser multi-view smoke test currently does not observe rendered host surfaces; embedded rendering remains unverified.

The app uses a single Flutter Web engine in embedded multi-view mode. Next.js host elements add and remove views and send versioned JSON-safe initial data. The Dart app validates each payload against the preview registry, reads initial data with `dart:ui_web`, and renders each view through `View` inside `ViewCollection`. Theme updates contain only a Lumen style and brightness.

## Development

From this directory:

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test
flutter build web --release --base-href /lumen/flutter/
```

To build the website and stage these assets into the static Next.js export, run `pnpm build` from the repository root. The website integration fixture is `/lumen/preview-check/`; browser automation is configured to launch an installed Brave executable through `BRAVE_PATH` and does not download browser binaries.
