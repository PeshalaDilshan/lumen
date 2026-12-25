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

  testWidgets('link invokes its callback and exposes link semantics', (
    tester,
  ) async {
    var activated = false;
    await tester.pumpWidget(
      LumenTheme(
        data: LumenThemeData.light(),
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: LumenLink(
              onPressed: null,
              semanticLabel: 'Open documentation',
              child: Text('Documentation'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Documentation'));
    expect(activated, isFalse);

    await tester.pumpWidget(
      LumenTheme(
        data: LumenThemeData.light(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: LumenLink(
              onPressed: () => activated = true,
              semanticLabel: 'Open documentation',
              child: const Text('Documentation'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Documentation'));
    expect(activated, isTrue);

    final semanticsHandle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byType(LumenLink)),
      matchesSemantics(
        isLink: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        label: 'Open documentation',
      ),
    );
    semanticsHandle.dispose();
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

  testWidgets('loading button disables activation and exposes its label',
      (tester) async {
    await tester.pumpWidget(
      LumenTheme(
        data: LumenThemeData.light(),
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: LumenLoadingButton(
              onPressed: null,
              isLoading: true,
              child: Text('Save'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Save'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(LumenLoadingButton)),
      matchesSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
  });

  testWidgets('status indicator includes its label in semantics',
      (tester) async {
    await tester.pumpWidget(
      LumenTheme(
        data: LumenThemeData.light(),
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: LumenStatusIndicator(
              label: 'Synced',
              variant: LumenStatusIndicatorVariant.positive,
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.byType(LumenStatusIndicator)),
      matchesSemantics(label: 'Synced'),
    );
  });
}
