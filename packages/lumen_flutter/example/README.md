# lumen_flutter_example

This small consumer app demonstrates package setup, built-in style and
brightness selection, and a few representative public widgets. It uses only
the `lumen_flutter` public barrel and follows the repository's Flutter 3.47.1
stable pin.

From the repository root, use `fvm flutter` and `fvm dart` when FVM is
installed. Otherwise use the global Flutter 3.47.1 installation:

```sh
cd packages/lumen_flutter/example
flutter pub get
dart analyze
flutter test
flutter run
```

The example is documentation as well as a demo. Keep component usage behind
public imports; the dedicated `apps/previews` app hosts the interactive
component scenes used by the documentation website.
