import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_glass/lumen_glass.dart';

void main() {
  group('LumenGlassEngine', () {
    test('keeps blur within the configured performance ceiling', () {
      const engine = LumenGlassEngine(maxBlurSigma: 24);

      expect(engine.resolveBlurSigma(12), 12);
      expect(engine.resolveBlurSigma(48), 24);
      expect(engine.resolveBlurSigma(-1), 0);
    });
  });

  test('glass renderer advertises only implemented capabilities', () {
    const renderer = LumenGlassRenderer();

    expect(renderer.capabilities.backdropFilter, isTrue);
    expect(renderer.capabilities.refraction, isFalse);
    expect(renderer.capabilities.lighting, isFalse);
    expect(renderer.capabilities.shaders, isFalse);
  });
}

  testWidgets('LumenButton uses the configured Glass renderer', (tester) async {
    await tester.pumpWidget(
      LumenTheme(
        data: LumenThemeData.light(
          surfaceRenderer: const LumenGlassRenderer(),
        ),
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: LumenButton(
              onPressed: null,
              material: LumenGlassMaterials.frosted,
              child: Text('Glass button'),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(find.text('Glass button'), findsOneWidget);
  });
