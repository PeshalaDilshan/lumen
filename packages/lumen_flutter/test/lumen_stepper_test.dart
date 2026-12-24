import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  Widget themed(Widget child) => LumenApp(
        theme: LumenThemeData.light(),
        home: Center(child: child),
      );

  testWidgets('stepper exposes the active step and controlled changes', (
    tester,
  ) async {
    var requested = -1;
    await tester.pumpWidget(
      themed(
        LumenStepper(
          steps: const [
            LumenStep(title: Text('Account'), content: Text('Account form')),
            LumenStep(title: Text('Review'), content: Text('Review form')),
          ],
          currentStep: 0,
          onChanged: (index) => requested = index,
        ),
      ),
    );

    expect(find.text('Account form'), findsOneWidget);
    expect(find.text('Review form'), findsNothing);
    await tester.tap(find.text('Review'));
    expect(requested, 1);
    expect(find.text('Account form'), findsOneWidget);
  });

  testWidgets('stepper moves between enabled steps with arrows',
      (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      themed(
        LumenStepper(
          steps: const [
            LumenStep(title: Text('First'), content: Text('First content')),
            LumenStep(
              title: Text('Disabled'),
              content: Text('Nope'),
              state: LumenStepState.disabled,
            ),
            LumenStep(title: Text('Last'), content: Text('Last content')),
          ],
          onChanged: (index) => selected = index,
        ),
      ),
    );

    await tester.tap(find.text('First'));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(selected, 2);
    expect(find.text('Last content'), findsOneWidget);
  });
}
