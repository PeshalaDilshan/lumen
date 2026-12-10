import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_glass/lumen_glass.dart';
import 'package:lumen_glass/src/engine/liquid_glass_renderer.dart' as engine;

void main() {
  testWidgets('interactive glass adds touch response by default',
      (tester) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: const LumenGlassInteraction(
          child: Text('Interactive glass'),
        ),
      ),
    );

    expect(find.byType(engine.LiquidStretch), findsOneWidget);
    expect(find.text('Interactive glass'), findsOneWidget);
  });

  testWidgets('Lumen reduced motion disables touch response', (tester) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark().copyWith(reduceMotion: true),
        home: const LumenGlassInteraction(
          child: Text('Reduced motion'),
        ),
      ),
    );

    expect(find.byType(engine.LiquidStretch), findsNothing);
    expect(find.text('Reduced motion'), findsOneWidget);
  });

  testWidgets('platform reduced motion disables touch response',
      (tester) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: LumenGlassInteraction(
            child: Text('Platform reduced motion'),
          ),
        ),
      ),
    );

    expect(find.byType(engine.LiquidStretch), findsNothing);
  });

  testWidgets('disabled interaction does not add pointer tracking',
      (tester) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: const LumenGlassInteraction(
          enabled: false,
          child: Text('Static glass'),
        ),
      ),
    );

    expect(find.byType(engine.LiquidStretch), findsNothing);
  });
}
