import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_previews/app/preview_app.dart';

void main() {
  testWidgets('preview application renders a real Lumen button scene', (
    tester,
  ) async {
    await tester.pumpWidget(const PreviewApp());

    expect(find.text('Get started'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pump();
    expect(find.text('Pressed 1 times'), findsOneWidget);
  });
}
