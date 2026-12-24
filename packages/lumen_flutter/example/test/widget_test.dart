import 'package:flutter_test/flutter_test.dart';

import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_flutter_example/main.dart';

void main() {
  testWidgets('core gallery launches through the public app surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.light(),
        home: const LumenGalleryApp(),
      ),
    );

    expect(find.text('Build with clarity.'), findsOneWidget);
  });
}
