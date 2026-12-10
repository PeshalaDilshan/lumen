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

  testWidgets('disabled buttons omit focus and gesture handlers',
      (tester) async {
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

    expect(find.byType(FocusableActionDetector), findsNothing);
    expect(find.byType(GestureDetector), findsNothing);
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

    expect(
      tester.getSemantics(find.byType(LumenButton)),
      matchesSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
    semantics.dispose();
  });
}
