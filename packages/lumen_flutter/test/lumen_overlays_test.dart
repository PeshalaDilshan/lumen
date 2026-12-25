import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  Widget themed(Widget child) => LumenApp(
        theme: LumenThemeData.light(),
        home: Center(child: child),
      );

  testWidgets('dialog renders its title and content', (tester) async {
    await tester.pumpWidget(
      themed(
        const LumenDialog(
          title: Text('Confirm'),
          description: Text('Continue with this action?'),
          content: Text('This cannot be undone.'),
        ),
      ),
    );
    expect(find.text('Confirm'), findsOneWidget);
    expect(find.text('This cannot be undone.'), findsOneWidget);
  });

  testWidgets(
    'alert dialog blocks outside taps and returns its cancel response',
    (tester) async {
      bool? response;
      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(),
          home: Builder(
            builder: (context) => Center(
              child: LumenButton(
                onPressed: () {
                  LumenAlertDialog.show<bool>(
                    context: context,
                    builder: (dialogContext) => LumenAlertDialog(
                      title: const Text('Delete project?'),
                      description: const Text('This cannot be undone.'),
                      actions: [
                        LumenAlertDialogCancel(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(false),
                          child: const Text('Cancel'),
                        ),
                        LumenAlertDialogAction(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(true),
                          variant: LumenButtonVariant.destructive,
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  ).then((value) => response = value);
                },
                child: const Text('Open alert'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open alert'));
      await tester.pumpAndSettle();

      expect(find.text('Delete project?'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Delete project?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(response, isFalse);
      expect(find.text('Delete project?'), findsNothing);
    },
  );

  testWidgets('sheet renders its content and drag handle', (tester) async {
    await tester.pumpWidget(
      themed(
        const LumenSheet(
          title: Text('More options'),
          child: Text('Sheet content'),
        ),
      ),
    );
    expect(find.text('More options'), findsOneWidget);
    expect(find.text('Sheet content'), findsOneWidget);
  });

  testWidgets('toast region constrains and scrolls a long notification stack', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        LumenToastRegion(
          toasts: [
            for (var index = 0; index < 6; index++)
              LumenToast(
                title: Text('Notification $index'),
                description: const Text('Additional notification details.'),
              ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Notification 0'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('dialog moves above the software keyboard', (tester) async {
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.light(),
        home: Builder(
          builder: (context) => Center(
            child: LumenButton(
              onPressed: () => LumenDialog.show<void>(
                context: context,
                builder: (_) => const LumenDialog(content: Text('Dialog body')),
              ),
              child: const Text('Open dialog'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
    final before = tester.getCenter(find.text('Dialog body')).dy;

    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();

    expect(tester.getCenter(find.text('Dialog body')).dy, lessThan(before));
  });

  testWidgets('sheet moves above the software keyboard', (tester) async {
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.light(),
        home: Builder(
          builder: (context) => Center(
            child: LumenButton(
              onPressed: () => LumenSheet.show<void>(
                context: context,
                builder: (_) => const LumenSheet(child: Text('Sheet body')),
              ),
              child: const Text('Open sheet'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();
    final before = tester.getCenter(find.text('Sheet body')).dy;

    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();

    expect(tester.getCenter(find.text('Sheet body')).dy, lessThan(before));
  });

  testWidgets('popover opens and closes from its trigger', (tester) async {
    await tester.pumpWidget(
      themed(
        const LumenPopover(
          trigger: Text('Open details'),
          content: Text('Popover content'),
        ),
      ),
    );
    await tester.tap(find.text('Open details'));
    await tester.pumpAndSettle();
    expect(find.text('Popover content'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Popover content'), findsNothing);
  });

  testWidgets('tooltip appears after pointer hover delay', (tester) async {
    await tester.pumpWidget(
      themed(
        const LumenTooltip(message: 'Helpful hint', child: Text('Target')),
      ),
    );
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: tester.getCenter(find.text('Target')));
    await gesture.moveTo(tester.getCenter(find.text('Target')));
    await tester.pump(const Duration(milliseconds: 510));
    expect(find.text('Helpful hint'), findsOneWidget);
  });
}
