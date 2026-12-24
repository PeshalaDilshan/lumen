import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  Widget themed(Widget child) {
    return LumenApp(
      theme: LumenThemeData.light(),
      home: Center(child: child),
    );
  }

  testWidgets('split button separates primary and menu actions',
      (tester) async {
    var primaryPressed = false;
    String? selected;
    await tester.pumpWidget(
      themed(
        LumenSplitButton<String>(
          primaryChild: const Text('Save'),
          onPrimaryPressed: () => primaryPressed = true,
          items: const [
            LumenDropdownMenuItem(value: 'save-as', label: 'Save as'),
          ],
          onSelected: (value) => selected = value,
        ),
      ),
    );

    await tester.tap(find.text('Save'));
    expect(primaryPressed, isTrue);

    await tester.tap(find.text('⋯'));
    await tester.pumpAndSettle();
    expect(find.text('Save as'), findsOneWidget);

    await tester.tap(find.text('Save as'));
    expect(selected, 'save-as');
  });
}
