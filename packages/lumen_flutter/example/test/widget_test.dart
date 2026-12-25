import 'package:flutter/widgets.dart';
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

  testWidgets('README quick start and surface examples compile and render', (
    tester,
  ) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.light(),
        darkTheme: LumenThemeData.dark(),
        home: const _ReadmeExampleScreen(),
      ),
    );

    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Translucent surface'), findsOneWidget);
  });
}

class _ReadmeExampleScreen extends StatelessWidget {
  const _ReadmeExampleScreen();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LumenButton(
            onPressed: () {},
            child: const Text('Get started'),
          ),
          LumenSurface(
            material: const LumenMaterialDefinition(
              type: LumenMaterialType.translucent,
              opacity: 0.72,
              blurSigma: 12,
              elevation: 1,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Translucent surface'),
            ),
          ),
        ],
      ),
    );
  }
}
