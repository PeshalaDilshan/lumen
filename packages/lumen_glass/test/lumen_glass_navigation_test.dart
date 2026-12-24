import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_glass/lumen_glass.dart';
import 'package:lumen_glass/src/engine/src/shaders.dart' as engine_shaders;

void main() {
  setUpAll(() {
    engine_shaders.isLocalTest = true;
  });

  testWidgets('navigation bar reports selected destination activation', (
    tester,
  ) async {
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

  testWidgets('navigation selection uses an animated glass indicator', (
    tester,
  ) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: Center(
          child: LumenGlassLayer(
            forceFallback: true,
            child: LumenGlassNavigationBar(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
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

    expect(find.byType(AnimatedSwitcher), findsNWidgets(2));
    expect(find.byKey(const ValueKey('selected-0')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disabled navigation destinations cannot activate', (
    tester,
  ) async {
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

  testWidgets('empty navigation destinations render safely', (tester) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: const Center(
          child: LumenGlassLayer(
            forceFallback: true,
            child: LumenGlassNavigationBar(destinations: [], selectedIndex: 0),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('navigation bar scrolls within narrow constraints', (
    tester,
  ) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: SizedBox(
          width: 160,
          child: LumenGlassLayer(
            forceFallback: true,
            child: LumenGlassNavigationBar(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              destinations: const [
                LumenGlassNavigationDestination(
                  icon: SizedBox(width: 20, height: 20),
                  label: Text('Home'),
                ),
                LumenGlassNavigationDestination(
                  icon: SizedBox(width: 20, height: 20),
                  label: Text('New'),
                ),
                LumenGlassNavigationDestination(
                  icon: SizedBox(width: 20, height: 20),
                  label: Text('Radio'),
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

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'icon button exposes its tooltip and uses a 56px circular target',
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
      final glassSurface = tester.widget<LumenSurface>(
        find
            .descendant(
              of: find.byType(LumenGlassIconButton),
              matching: find.byType(LumenSurface),
            )
            .first,
      );
      expect(glassSurface.material.type, LumenMaterialType.glass);
      expect(glassSurface.material.color, LumenThemeData.dark().colors.surface);

      await tester.tap(find.byKey(const ValueKey('back-control')));
      expect(activations, 1);
    },
  );

  testWidgets('floating controls fit narrow constraints without overflow', (
    tester,
  ) async {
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

  testWidgets('toolbar groups actions under one accessible label', (
    tester,
  ) async {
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

  testWidgets('toolbar scrolls within narrow constraints', (tester) async {
    await tester.pumpWidget(
      LumenApp(
        theme: LumenThemeData.dark(),
        home: SizedBox(
          width: 120,
          child: LumenGlassLayer(
            forceFallback: true,
            child: LumenGlassToolbar(
              children: const [
                SizedBox(width: 64, height: 44),
                SizedBox(width: 64, height: 44),
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
