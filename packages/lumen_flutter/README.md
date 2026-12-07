# lumen_flutter

A modern Flutter UI library with a fully custom design system. Lumen does not build on Material or Cupertino widgets and has no mandatory runtime dependencies beyond Flutter.

> Early development: the public API may change before the first stable release.

## Installation

```yaml
dependencies:
  lumen_flutter: ^0.1.0
```

## Quick start

```dart
import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  runApp(
    LumenApp(
      theme: LumenThemeData.light(),
      darkTheme: LumenThemeData.dark(),
      home: const ExampleScreen(),
    ),
  );
}

class ExampleScreen extends StatelessWidget {
  const ExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LumenTheme(
      data: LumenThemeData.light(),
      child: Center(
        child: LumenButton(
          onPressed: () {},
          child: const Text('Get started'),
        ),
      ),
    );
  }
}
```

## Built-in styles

Lumen, Slate, Mist, Ember, Sage, Mono, and Aurora are available through `LumenThemeData.fromStyle`. Style and brightness are independent, and you can provide a custom `LumenColorScheme`.

## Principles

- No Material or Cupertino widget imports in the package.
- Zero mandatory runtime dependencies.
- Keyboard and screen-reader accessibility.
- Reduced-motion support.
- Custom palettes supported from v1.

## Development

From this directory:

```sh
flutter pub get
flutter analyze
flutter test
```
