import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  Widget themed(Widget child) => LumenTheme(
        data: LumenThemeData.light(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Overlay(
            initialEntries: [
              OverlayEntry(builder: (_) => Center(child: child)),
            ],
          ),
        ),
      );

  testWidgets('text field reports edits', (tester) async {
    final controller = TextEditingController();
    var changed = '';
    await tester.pumpWidget(themed(
      LumenTextField(controller: controller, onChanged: (v) => changed = v),
    ));
    await tester.enterText(find.byType(EditableText), 'Lumen');
    expect(changed, 'Lumen');
    expect(controller.text, 'Lumen');
  });

  testWidgets('checkbox toggles its value', (tester) async {
    var value = false;
    await tester.pumpWidget(themed(
      LumenCheckbox(value: value, onChanged: (v) => value = v ?? false),
    ));
    await tester.tap(find.byType(LumenCheckbox));
    expect(value, isTrue);
  });

  testWidgets('switch toggles its value', (tester) async {
    var value = false;
    await tester.pumpWidget(themed(
      LumenSwitch(value: value, onChanged: (v) => value = v),
    ));
    await tester.tap(find.byType(LumenSwitch));
    expect(value, isTrue);
  });

  testWidgets('radio reports selection', (tester) async {
    String? selected;
    await tester.pumpWidget(themed(
      LumenRadio<String>(
        value: 'one',
        groupValue: null,
        onChanged: (v) => selected = v,
      ),
    ));
    await tester.tap(find.byType(LumenRadio<String>));
    expect(selected, 'one');
  });
}
