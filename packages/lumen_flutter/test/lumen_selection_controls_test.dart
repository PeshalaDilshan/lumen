import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  Widget themed(Widget child) => LumenApp(
        theme: LumenThemeData.light(),
        home: Center(child: child),
      );

  const options = [
    LumenSelectOption<String>(value: 'one', label: 'One'),
    LumenSelectOption<String>(value: 'two', label: 'Two'),
  ];

  testWidgets('select opens options and reports selection', (tester) async {
    String? selected;
    await tester.pumpWidget(
      themed(
        LumenSelect<String>(
          options: options,
          onChanged: (value) => selected = value,
        ),
      ),
    );
    await tester.tap(find.text('Select an option'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(selected, 'two');
  });

  testWidgets('dropdown menu reports selected item', (tester) async {
    String? selected;
    await tester.pumpWidget(
      themed(
        LumenDropdownMenu<String>(
          items: const [
            LumenDropdownMenuItem(value: 'edit', label: 'Edit'),
            LumenDropdownMenuItem(value: 'delete', label: 'Delete'),
          ],
          onSelected: (value) => selected = value,
          child: const Text('Actions'),
        ),
      ),
    );
    await tester.tap(find.text('Actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(selected, 'delete');
  });

  testWidgets('combobox filters options', (tester) async {
    String? selected;
    await tester.pumpWidget(
      themed(
        LumenCombobox<String>(
          options: options,
          onChanged: (value) => selected = value,
        ),
      ),
    );
    await tester.tap(find.text('Select an option'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Tw');
    await tester.pumpAndSettle();
    expect(find.text('One'), findsNothing);
    expect(find.text('Two'), findsOneWidget);
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(selected, 'two');
  });

  testWidgets('Escape closes an open select and restores trigger focus', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(LumenSelect<String>(options: options, onChanged: (_) {})),
    );
    await tester.tap(find.text('Select an option'));
    await tester.pumpAndSettle();
    expect(find.text('One'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('One'), findsNothing);
    expect(tester.binding.focusManager.primaryFocus, isNotNull);
  });

  testWidgets('select opens with keyboard and exposes its label', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(LumenSelect<String>(options: options, onChanged: (_) {})),
    );

    final semanticsHandle = tester.ensureSemantics();
    try {
      final semantics = tester.getSemantics(
        find.bySemanticsLabel('Select an option'),
      );
      expect(semantics.label, 'Select an option');
      expect(semantics.getSemanticsData().flagsCollection.isButton, isTrue);
    } finally {
      semanticsHandle.dispose();
    }

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text('One'), findsOneWidget);
  });

  testWidgets('disabled select options cannot be activated', (tester) async {
    String? selected;
    await tester.pumpWidget(
      themed(
        LumenSelect<String>(
          options: const [
            LumenSelectOption(value: 'locked', label: 'Locked', enabled: false),
            LumenSelectOption(value: 'open', label: 'Open'),
          ],
          onChanged: (value) => selected = value,
        ),
      ),
    );
    await tester.tap(find.text('Select an option'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Locked'));
    await tester.pumpAndSettle();
    expect(selected, isNull);
  });
}
