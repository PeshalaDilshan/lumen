import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_glass/lumen_glass.dart';

void main() {
  testWidgets('navigation bar reports selected destination activation',
      (tester) async {
    var selectedIndex = -1;

    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: Center(
          child: LumenGlassLayer(
            forceFallback: true,
            child: LumenGlassNavigationBar(
            selectedIndex: 0,
            onDestinationSelected: (index) => selectedIndex = index,
            destinations: const [
              LumenGlassNavigationDestination(
                icon: SizedBox(width: 20, height: 20),
                label: Text('Home'),
              ),
              LumenGlassNavigationDestination(
                icon: SizedBox(width: 20, height: 20),
                label: Text('Library'),
              ),
            ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Library'));
    expect(selectedIndex, 1);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('disabled navigation destinations cannot activate',
      (tester) async {
    var activations = 0;

    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: Center(
          child: LumenGlassLayer(
            forceFallback: true,
            child: LumenGlassNavigationBar(
            selectedIndex: 0,
            onDestinationSelected: (_) => activations++,
            destinations: const [
              LumenGlassNavigationDestination(
                icon: SizedBox(width: 20, height: 20),
                label: Text('Home'),
              ),
              LumenGlassNavigationDestination(
                icon: SizedBox(width: 20, height: 20),
                label: Text('Unavailable'),
                enabled: false,
              ),
            ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Unavailable'));
    expect(activations, 0);
  });

  testWidgets('icon button exposes its tooltip and keeps a 44px target',
      (tester) async {
    var activations = 0;

    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: Center(
          child: LumenGlassIconButton(
            key: const ValueKey('back-control'),
            icon: const SizedBox(width: 24, height: 24),
            tooltip: 'Back',
            onPressed: () => activations++,
            size: 56,
          ),
        ),
      ),
    );

    final size = tester.getSize(find.byKey(const ValueKey('back-control')));
    expect(size.width, 56);
    expect(size.height, 56);
    expect(find.bySemanticsLabel('Back'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('back-control')));
    expect(activations, 1);
  });

  testWidgets('floating controls fit narrow constraints without overflow',
      (tester) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: const Center(
          child: SizedBox(
            width: 180,
            child: LumenGlassFloatingControls(
              children: [
                SizedBox(width: 56, height: 56),
                SizedBox(width: 56, height: 56),
                SizedBox(width: 56, height: 56),
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('toolbar groups actions under one accessible label',
      (tester) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: const Center(
          child: LumenGlassLayer(
            forceFallback: true,
            child: LumenGlassToolbar(
            semanticLabel: 'Media actions',
            children: [
              SizedBox(width: 44, height: 44),
              SizedBox(width: 44, height: 44),
            ],
            ),
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Media actions'), findsOneWidget);
  });
}

