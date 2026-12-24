import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_glass/lumen_glass.dart';

void main() {
  testWidgets('bottom and side sheets fall back for asymmetric glass corners', (
    tester,
  ) async {
    const renderer = LumenGlassRenderer();
    for (final side in [LumenSheetSide.bottom, LumenSheetSide.left]) {
      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(surfaceRenderer: renderer),
          home: Stack(
            children: [
              const Positioned.fill(
                child: ColoredBox(color: Color(0xFF253F68)),
              ),
              LumenSheet(
                side: side,
                material: LumenGlassMaterial.regular.toDefinition(),
                child: const Text('Sheet content'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sheet content'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
