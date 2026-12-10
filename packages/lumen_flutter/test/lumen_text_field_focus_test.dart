import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  testWidgets('text field padding requests focus', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.light(),
        home: Center(
          child: SizedBox(
            width: 280,
            child: LumenTextField(focusNode: focusNode),
          ),
        ),
      ),
    );

    final fieldRect = tester.getRect(find.byType(AnimatedContainer));
    await tester.tapAt(fieldRect.topLeft + const Offset(2, 2));
    await tester.pump();

    expect(focusNode.hasFocus, isTrue);
  });

  testWidgets('text field provides selection handles and a context menu',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.light(),
        home: const Center(child: LumenTextField()),
      ),
    );

    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.selectionControls, isNotNull);
    expect(editable.showSelectionHandles, isTrue);
    expect(editable.contextMenuBuilder, isNotNull);
  });
}
