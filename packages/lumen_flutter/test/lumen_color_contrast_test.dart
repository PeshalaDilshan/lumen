import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

double contrastRatio(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  return (a > b ? a + 0.05 : b + 0.05) / (a > b ? b + 0.05 : a + 0.05);
}

void expectTextContrast(Color foreground, Color background, String pair) {
  expect(
    contrastRatio(foreground, background),
    greaterThanOrEqualTo(4.5),
    reason: '$pair must meet WCAG AA normal-text contrast',
  );
}

void expectUiContrast(Color foreground, Color background, String pair) {
  expect(
    contrastRatio(foreground, background),
    greaterThanOrEqualTo(3),
    reason: '$pair must meet WCAG AA non-text contrast',
  );
}

void main() {
  test('all built-in styles meet semantic text and control contrast', () {
    for (final style in LumenStyle.values) {
      for (final theme in [
        LumenThemeData.light(style: style),
        LumenThemeData.dark(style: style),
      ]) {
        final colors = theme.colors;
        final label = '${theme.brightness}/$style';

        expectTextContrast(
          colors.foreground,
          colors.background,
          '$label foreground',
        );
        expectTextContrast(
          colors.surfaceForeground,
          colors.surface,
          '$label surface foreground',
        );
        expectTextContrast(
          colors.primaryForeground,
          colors.primary,
          '$label primary foreground',
        );
        expectTextContrast(
          colors.secondaryForeground,
          colors.secondary,
          '$label secondary foreground',
        );
        expectTextContrast(
          colors.mutedForeground,
          colors.muted,
          '$label muted foreground',
        );
        expectTextContrast(
          colors.accentForeground,
          colors.accent,
          '$label accent foreground',
        );
        expectTextContrast(
          colors.destructiveForeground,
          colors.destructive,
          '$label destructive foreground',
        );

        expectUiContrast(
          colors.input,
          colors.background,
          '$label input/background',
        );
        expectUiContrast(
          colors.input,
          colors.surface,
          '$label input/surface',
        );
        expectUiContrast(
          colors.focus,
          colors.background,
          '$label focus/background',
        );
        expectUiContrast(
          colors.focus,
          colors.surface,
          '$label focus/surface',
        );
      }
    }
  });

  test(
    'base light and dark semantic schemes meet text and control contrast',
    () {
      for (final colors in [LumenColorScheme.light, LumenColorScheme.dark]) {
        expectTextContrast(
          colors.foreground,
          colors.background,
          'base foreground',
        );
        expectTextContrast(
          colors.surfaceForeground,
          colors.surface,
          'base surface foreground',
        );
        expectTextContrast(
          colors.primaryForeground,
          colors.primary,
          'base primary foreground',
        );
        expectTextContrast(
          colors.secondaryForeground,
          colors.secondary,
          'base secondary foreground',
        );
        expectTextContrast(
          colors.mutedForeground,
          colors.muted,
          'base muted foreground',
        );
        expectTextContrast(
          colors.accentForeground,
          colors.accent,
          'base accent foreground',
        );
        expectTextContrast(
          colors.destructiveForeground,
          colors.destructive,
          'base destructive foreground',
        );
        expectUiContrast(
          colors.input,
          colors.background,
          'base input/background',
        );
        expectUiContrast(
          colors.input,
          colors.surface,
          'base input/surface',
        );
        expectUiContrast(
          colors.focus,
          colors.background,
          'base focus/background',
        );
        expectUiContrast(
          colors.focus,
          colors.surface,
          'base focus/surface',
        );
      }
    },
  );
}
