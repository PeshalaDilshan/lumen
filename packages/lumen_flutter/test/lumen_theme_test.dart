import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  group('LumenThemeData', () {
    test('light and dark factories select the expected brightness', () {
      expect(LumenThemeData.light().isDark, isFalse);
      expect(LumenThemeData.dark().isDark, isTrue);
    });

    test('all seven styles can be created in both brightness modes', () {
      for (final style in LumenStyle.values) {
        expect(
          LumenThemeData.light(style: style).style,
          style,
        );
        expect(
          LumenThemeData.dark(style: style).style,
          style,
        );
      }
    });

    test('custom semantic palette is preserved', () {
      const custom = LumenColorScheme.light;
      final theme = LumenThemeData.light(colors: custom);
      expect(theme.colors, same(custom));
    });

    test('reduced motion resolves to zero duration', () {
      final theme = LumenThemeData.light().copyWith(reduceMotion: true);
      expect(theme.effectiveMotionDuration, Duration.zero);
    });

    test('copyWith can remove optional surface configuration', () {
      final theme = LumenThemeData.light(
        surfaceMaterial: const LumenMaterialDefinition(),
      );

      final updated = theme.copyWith(clearSurfaceMaterial: true);

      expect(updated.surfaceMaterial, isNull);
    });
  });
}
