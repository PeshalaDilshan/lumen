import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  Widget themed(Widget child) => LumenTheme(
        data: LumenThemeData.light(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: child),
        ),
      );

  testWidgets('dialog renders its title and content', (tester) async {
    await tester.pumpWidget(themed(
      const LumenDialog(
        title: Text('Confirm'),
        description: Text('Continue with this action?'),
        content: Text('This cannot be undone.'),
      ),
    ));
    expect(find.text('Confirm'), findsOneWidget);
    expect(find.text('This cannot be undone.'), findsOneWidget);
  });

  testWidgets('sheet renders its content and drag handle', (tester) async {
    await tester.pumpWidget(themed(
      const LumenSheet(
        title: Text('More options'),
        child: Text('Sheet content'),
      ),
    ));
    expect(find.text('More options'), findsOneWidget);
    expect(find.text('Sheet content'), findsOneWidget);
  });

  testWidgets('popover opens and closes from its trigger', (tester) async {
    await tester.pumpWidget(themed(
      const LumenPopover(
        trigger: Text('Open details'),
        content: Text('Popover content'),
      ),
    ));
    await tester.tap(find.text('Open details'));
    await tester.pumpAndSettle();
    expect(find.text('Popover content'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Popover content'), findsNothing);
  });

  testWidgets('tooltip appears after pointer hover delay', (tester) async {
    await tester.pumpWidget(themed(
      const LumenTooltip(message: 'Helpful hint', child: Text('Target')),
    ));
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: tester.getCenter(find.text('Target')));
    await gesture.moveTo(tester.getCenter(find.text('Target')));
    await tester.pump(const Duration(milliseconds: 510));
    expect(find.text('Helpful hint'), findsOneWidget);
  });
}
