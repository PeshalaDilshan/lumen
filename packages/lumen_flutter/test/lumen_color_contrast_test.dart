import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

double contrastRatio(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  return (a > b ? a + 0.05 : b + 0.05) / (a > b ? b + 0.05 : a + 0.05);
}

void main() {
  test('default control boundaries and focus colors meet WCAG 2.1 AA', () {
    expect(
      contrastRatio(
        LumenColorScheme.light.input,
        LumenColorScheme.light.surface,
      ),
      greaterThanOrEqualTo(3),
    );
    expect(
      contrastRatio(
        LumenColorScheme.dark.input,
        LumenColorScheme.dark.background,
      ),
      greaterThanOrEqualTo(3),
    );
    expect(
      contrastRatio(LumenColorScheme.dark.input, LumenColorScheme.dark.surface),
      greaterThanOrEqualTo(3),
    );
    expect(
      contrastRatio(
        LumenColorScheme.light.focus,
        LumenColorScheme.light.background,
      ),
      greaterThanOrEqualTo(3),
    );
  });

  test('Ember and Aurora light primary colors support white text', () {
    for (final style in [LumenStyle.ember, LumenStyle.aurora]) {
      final colors = LumenThemeData.light(style: style).colors;
      expect(
        contrastRatio(colors.primaryForeground, colors.primary),
        greaterThanOrEqualTo(4.5),
        reason: '$style primary foreground must remain readable',
      );
    }
  });
}
