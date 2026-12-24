import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  Widget themed(Widget child) => LumenApp(
        theme: LumenThemeData.light(),
        home: Center(child: child),
      );

  test('selection model notifies only when selection changes', () {
    final model = LumenSelectionModel<String>();
    var notifications = 0;
    model.addListener(() => notifications++);

    model.select('one');
    model.select('one');
    model.clear();

    expect(model.selected, isNull);
    expect(notifications, 2);
    model.dispose();
  });

  testWidgets('autocomplete filters and reports selected values',
      (tester) async {
    String? selected;
    await tester.pumpWidget(
      themed(
        LumenAutocomplete<String>(
          options: const [
            LumenAutocompleteOption(value: 'dart', label: 'Dart'),
            LumenAutocompleteOption(value: 'flutter', label: 'Flutter'),
          ],
          onSelected: (value) => selected = value,
        ),
      ),
    );

    await tester.enterText(find.byType(EditableText), 'flut');
    await tester.pump();
    await tester.tap(find.text('Flutter'));
    expect(selected, 'flutter');
  });

  testWidgets('drawer follows caller-owned controller', (tester) async {
    final controller = LumenDrawerController();
    await tester.pumpWidget(
      themed(
        LumenDrawer(
          controller: controller,
          drawer: const Text('Navigation'),
          child: const Text('Content'),
        ),
      ),
    );

    expect(find.text('Navigation'), findsNothing);
    controller.open();
    await tester.pump();
    expect(find.text('Navigation'), findsOneWidget);
    controller.close();
    await tester.pump();
    expect(find.text('Navigation'), findsNothing);
    controller.dispose();
  });

  testWidgets('tree exposes expanded child and selected value', (tester) async {
    String? selected;
    await tester.pumpWidget(
      themed(
        LumenTreeView<String>(
          nodes: const [
            LumenTreeNode(
              id: 'root',
              label: Text('Root'),
              initiallyExpanded: true,
              children: [
                LumenTreeNode(
                  id: 'child',
                  label: Text('Child'),
                  value: 'child',
                ),
              ],
            ),
          ],
          onSelected: (value) => selected = value,
        ),
      ),
    );

    expect(find.text('Child'), findsOneWidget);
    await tester.tap(find.text('Child'));
    expect(selected, 'child');
  });

  testWidgets('filter bar returns a new selected set and clears it',
      (tester) async {
    Set<String> selected = <String>{};
    await tester.pumpWidget(
      themed(
        StatefulBuilder(
          builder: (context, setState) => LumenFilterBar<String>(
            filters: const [LumenFilter(value: 'open', label: 'Open')],
            selected: selected,
            onChanged: (value) => setState(() => selected = value),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pump();
    expect(selected, {'open'});
    await tester.tap(find.text('Clear filters'));
    expect(selected, isEmpty);
  });

  testWidgets('data list renders explicit ready state', (tester) async {
    await tester.pumpWidget(
      themed(
        SizedBox(
          height: 200,
          child: LumenDataList<String>(
            state: const LumenDataState.ready(['A', 'B']),
            itemBuilder: (context, item, index) => Text(item),
          ),
        ),
      ),
    );

    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
  });

  testWidgets('keyboard shortcut invokes within its subtree', (tester) async {
    var invoked = false;
    await tester.pumpWidget(
      themed(
        LumenKeyboardShortcut(
          activator:
              const SingleActivator(LogicalKeyboardKey.keyK, control: true),
          onInvoke: () => invoked = true,
          child: const LumenTextField(),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(invoked, isTrue);
  });
}
