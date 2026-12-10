import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_glass/lumen_glass.dart';

double contrastRatio(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  return (a > b ? a + 0.05 : b + 0.05) /
      (a > b ? b + 0.05 : a + 0.05);
}

void main() {
  testWidgets('contrast surface provides opaque backing and AA text color',
      (tester) async {
    for (final surface in [
      const Color(0xFF777777),
      const Color(0xFF101010),
      const Color(0xFFF0F0F0),
    ]) {
      final colors = LumenColorScheme.light.copyWith(
        surface: surface,
        surfaceForeground: surface,
      );
      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(colors: colors),
          home: const Center(
            child: LumenGlassContrast(
              padding: EdgeInsets.all(8),
              child: Text('Readable content'),
            ),
          ),
        ),
      );

      final plate = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(LumenGlassContrast),
          matching: find.byType(DecoratedBox),
        ),
      );
      final background = (plate.decoration as BoxDecoration).color!;
      final textStyle = tester.widget<DefaultTextStyle>(
        find.descendant(
          of: find.byType(LumenGlassContrast),
          matching: find.byType(DefaultTextStyle),
        ),
      ).style;

      expect(background.a, 1);
      expect(
        contrastRatio(textStyle.color!, background),
        greaterThanOrEqualTo(4.5),
      );
      expect(find.text('Readable content'), findsOneWidget);
    }
  });

  testWidgets('contrast surface preserves child semantics', (tester) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: const LumenGlassContrast(
          child: Text('Accessible label'),
        ),
      ),
    );

    expect(find.text('Accessible label'), findsOneWidget);
  });
}
