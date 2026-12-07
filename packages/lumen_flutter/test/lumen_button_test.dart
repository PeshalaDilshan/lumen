import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  testWidgets('renders its child inside a Lumen theme', (tester) async {
    await tester.pumpWidget(
      LumenTheme(
        data: LumenThemeData.light(),
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: LumenButton(
              onPressed: null,
              child: Text('Continue'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('invokes callback on tap', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      LumenTheme(
        data: LumenThemeData.light(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: LumenButton(
              onPressed: () => pressed = true,
              child: const Text('Continue'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Continue'));
    expect(pressed, isTrue);
  });

  testWidgets('exposes disabled button semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      LumenTheme(
        data: LumenThemeData.light(),
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: LumenButton(
              onPressed: null,
              child: Text('Unavailable'),
            ),
          ),
        ),
      ),
    );

    final node = tester.getSemantics(find.byType(LumenButton));
    expect(node.hasFlag(SemanticsFlag.isButton), isTrue);
    expect(node.hasFlag(SemanticsFlag.hasEnabledState), isTrue);
    expect(node.hasFlag(SemanticsFlag.isEnabled), isFalse);
    semantics.dispose();
  });
}
