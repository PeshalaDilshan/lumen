import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter_example/main.dart';

void main() {
  testWidgets('consumer example changes theme and activates a button', (
    tester,
  ) async {
    await tester.pumpWidget(const LumenExampleApp());

    expect(find.text('Lumen package example'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pump();
    expect(find.text('Ready to build'), findsOneWidget);
  });
}
