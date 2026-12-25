# lumen_flutter_example

The interactive core gallery is the user-facing reference for the
`lumen_flutter` components. It uses the package's public barrel and is kept
compatible with the repository's Flutter 3.47.1 stable pin.

From the repository root, use `fvm flutter` and `fvm dart` when FVM is
installed. Otherwise use the global Flutter 3.47.1 installation:

```sh
cd packages/lumen_flutter/example
flutter pub get
dart analyze
flutter test
flutter run
```

The example is documentation as well as a demo: keep new component usage
behind public imports and verify the narrow, keyboard, semantics, and disabled
states that the package supports.
