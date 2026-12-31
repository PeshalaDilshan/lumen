import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_previews/embedding/preview_theme_update.dart';
import 'package:lumen_previews/embedding/preview_view_builder.dart';
import 'package:lumen_previews/embedding/preview_view_data.dart';

void main() {
  testWidgets('unknown preview IDs show a safe fallback', (tester) async {
    final data = PreviewViewData.fromInitialData({
      'version': 1,
      'instanceId': 'unknown-view',
      'previewId': 'not-registered',
      'style': 'lumen',
      'brightness': 'dark',
      'options': <String, Object?>{},
    });
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PreviewViewBuilder(data: data),
      ),
    );
    expect(find.text('Preview unavailable'), findsOneWidget);
  });

  testWidgets('theme updates change Lumen colors and retain scene state', (
    tester,
  ) async {
    final updates = StreamController<PreviewThemeUpdate>.broadcast();
    addTearDown(updates.close);
    final data = PreviewViewData.fromInitialData({
      'version': 1,
      'instanceId': 'stateful-button',
      'previewId': 'button',
      'style': 'lumen',
      'brightness': 'dark',
      'options': <String, Object?>{},
    });

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PreviewViewBuilder(data: data, themeUpdates: updates.stream),
      ),
    );
    await tester.tap(find.text('Get started'));
    await tester.pump();
    expect(find.text('Pressed 1 times'), findsOneWidget);

    updates.add(const PreviewThemeUpdate(style: 'sage', brightness: 'light'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Pressed 1 times'), findsOneWidget);
    final expected = LumenThemeData.fromStyle(
      style: LumenStyle.sage,
      brightness: LumenBrightness.light,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == expected.colors.background,
      ),
      findsOneWidget,
    );
  });
}
