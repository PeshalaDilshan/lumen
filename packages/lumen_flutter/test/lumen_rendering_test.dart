import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  group('LumenRenderingCapabilities', () {
    test('reports feature sets and keeps them immutable', () {
      final capabilities = LumenRenderingCapabilities(
        features: {
          LumenRenderingFeature.backdropBlur,
          LumenRenderingFeature.lighting,
        },
      );

      expect(capabilities.supports(LumenRenderingFeature.lighting), isTrue);
      expect(
        capabilities.supportsAll([
          LumenRenderingFeature.backdropBlur,
          LumenRenderingFeature.lighting,
        ]),
        isTrue,
      );
      expect(
        capabilities.supportsAll([
          LumenRenderingFeature.backdropBlur,
          LumenRenderingFeature.refraction,
        ]),
        isFalse,
      );
      expect(
        () => capabilities.features.add(LumenRenderingFeature.refraction),
        throwsUnsupportedError,
      );
    });
  });

  group('Lumen material definitions', () {
    test('defaults to a core solid material', () {
      const material = LumenMaterialDefinition();

      expect(material.type, LumenMaterialType.solid);
      expect(material.opacity, 1);
      expect(material.blurSigma, isNull);
      expect(material.clipContent, isTrue);
    });

    test('copyWith preserves renderer extension metadata', () {
      const extensionData = _TestMaterialExtensionData();
      const material = LumenMaterialDefinition(
        type: LumenMaterialType.glass,
        extensionData: extensionData,
      );

      final updated = material.copyWith(
        borderRadius: BorderRadius.circular(12),
      );

      expect(updated.extensionData, same(extensionData));
      expect(updated.extensionData?.extensionId, 'test_extension');
    });

    test('copyWith preserves unspecified values', () {
      const material = LumenMaterialDefinition(
        type: LumenMaterialType.glass,
        blurSigma: 12,
        opacity: 0.7,
      );

      final updated = material.copyWith(blurSigma: 20);

      expect(updated.type, LumenMaterialType.glass);
      expect(updated.blurSigma, 20);
      expect(updated.opacity, 0.7);
    });

    test('copyWith can clear nullable material values', () {
      const extensionData = _TestMaterialExtensionData();
      const material = LumenMaterialDefinition(
        type: LumenMaterialType.glass,
        color: Color(0xFF123456),
        blurSigma: 12,
        borderRadius: BorderRadius.all(Radius.circular(8)),
        border: Border.fromBorderSide(BorderSide(color: Color(0xFF000000))),
        extensionData: extensionData,
      );

      final updated = material.copyWith(
        clearColor: true,
        clearBlurSigma: true,
        clearBorderRadius: true,
        clearBorder: true,
        clearExtensionData: true,
      );

      expect(updated.color, isNull);
      expect(updated.blurSigma, isNull);
      expect(updated.borderRadius, isNull);
      expect(updated.border, isNull);
      expect(updated.extensionData, isNull);
    });
  });

  group('LumenSurface', () {
    testWidgets('renders its child with the core fallback', (tester) async {
      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(),
          home: const LumenSurface(
            material: LumenMaterialDefinition(),
            child: Text('Surface content'),
          ),
        ),
      );

      expect(find.text('Surface content'), findsOneWidget);
      expect(find.byType(DecoratedBox), findsOneWidget);
    });

    testWidgets('uses theme elevation shadows in the core fallback',
        (tester) async {
      final theme = LumenThemeData.light();

      await tester.pumpWidget(
        LumenApp(
          theme: theme,
          home: const LumenSurface(
            material: LumenMaterialDefinition(elevation: 2),
            child: Text('Elevated surface'),
          ),
        ),
      );

      final decoration = tester
          .widget<DecoratedBox>(find.byType(DecoratedBox))
          .decoration as BoxDecoration;
      expect(decoration.boxShadow, theme.shadows.level2);
    });

    testWidgets('glass remains visible when no renderer is installed',
        (tester) async {
      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(),
          home: const LumenSurface(
            material: LumenMaterialDefinition(
              type: LumenMaterialType.glass,
            ),
            child: Text('Fallback glass content'),
          ),
        ),
      );

      expect(find.text('Fallback glass content'), findsOneWidget);
      final decoration = tester
          .widget<DecoratedBox>(find.byType(DecoratedBox))
          .decoration as BoxDecoration;
      expect(decoration.color, isNotNull);
      expect(decoration.border, isNotNull);
    });

    testWidgets('translucent material uses theme tint and backdrop blur',
        (tester) async {
      final theme = LumenThemeData.light();

      await tester.pumpWidget(
        LumenApp(
          theme: theme,
          home: const LumenSurface(
            material: LumenMaterialDefinition(
              type: LumenMaterialType.translucent,
              opacity: 0.5,
              blurSigma: 12,
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            child: Text('Translucent content'),
          ),
        ),
      );

      expect(find.byType(BackdropFilter), findsOneWidget);
      final decoration = tester
          .widget<DecoratedBox>(find.byType(DecoratedBox))
          .decoration as BoxDecoration;
      expect(decoration.color?.a, closeTo(0.5, 1 / 255));
      expect(decoration.color?.r, theme.colors.surface.r);
    });

    testWidgets('uses a registered glass renderer', (tester) async {
      const renderer = _TestGlassRenderer();

      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(surfaceRenderer: renderer),
          home: const LumenSurface(
            material: LumenMaterialDefinition(
              type: LumenMaterialType.glass,
            ),
            child: Text('Glass content'),
          ),
        ),
      );

      expect(find.text('Glass content'), findsOneWidget);
      expect(find.byKey(const ValueKey('test-glass-renderer')), findsOneWidget);
    });

    testWidgets('provides bounded surface dimensions to renderers',
        (tester) async {
      final renderer = _SurfaceSizeRenderer();

      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(surfaceRenderer: renderer),
          home: const Center(
            child: SizedBox(
              width: 120,
              height: 60,
              child: LumenSurface(
                material: LumenMaterialDefinition(
                  type: LumenMaterialType.glass,
                  elevation: 2,
                ),
                child: Text('Sized surface'),
              ),
            ),
          ),
        ),
      );

      expect(renderer.surfaceSize, const Size(120, 60));
      expect(renderer.material?.shadows, isNotEmpty);
    });

    test('theme copyWith can clear its optional renderer and material', () {
      const renderer = _TestGlassRenderer();
      final theme = LumenThemeData.light(
        surfaceRenderer: renderer,
        surfaceMaterial: const LumenMaterialDefinition(),
      );

      final updated = theme.copyWith(
        clearSurfaceRenderer: true,
        clearSurfaceMaterial: true,
      );

      expect(updated.surfaceRenderer, isNull);
      expect(updated.surfaceMaterial, isNull);
    });

    testWidgets('non-interactive cards omit pointer and focus machinery',
        (tester) async {
      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(),
          home: const LumenCard(child: Text('Static card')),
        ),
      );

      final card = find.byType(LumenCard);
      expect(find.text('Static card'), findsOneWidget);
      expect(
        find.descendant(
          of: card,
          matching: find.byType(FocusableActionDetector),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: card, matching: find.byType(MouseRegion)),
        findsNothing,
      );
      expect(
        find.descendant(of: card, matching: find.byType(GestureDetector)),
        findsNothing,
      );
    });

    testWidgets('interactive cards retain pointer and keyboard handling',
        (tester) async {
      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(),
          home: LumenCard(
            onTap: () {},
            child: const Text('Interactive card'),
          ),
        ),
      );

      final card = find.byType(LumenCard);
      expect(
        find.descendant(
          of: card,
          matching: find.byType(FocusableActionDetector),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.byType(MouseRegion)),
        findsWidgets,
      );
      expect(
        find.descendant(of: card, matching: find.byType(GestureDetector)),
        findsOneWidget,
      );
    });

    testWidgets('LumenCard opts into the theme surface material', (tester) async {
      const renderer = _TestGlassRenderer();
      const glassMaterial = LumenMaterialDefinition(
        type: LumenMaterialType.glass,
      );

      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(
            surfaceRenderer: renderer,
            surfaceMaterial: glassMaterial,
          ),
          home: const LumenCard(child: Text('Theme glass card')),
        ),
      );

      expect(find.text('Theme glass card'), findsOneWidget);
      expect(find.byKey(const ValueKey('test-glass-renderer')), findsOneWidget);
    });

    testWidgets('LumenCard opts into the registered renderer', (tester) async {
      const renderer = _TestGlassRenderer();

      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(surfaceRenderer: renderer),
          home: const LumenCard(
            material: LumenMaterialDefinition(
              type: LumenMaterialType.glass,
            ),
            child: Text('Card content'),
          ),
        ),
      );

      expect(find.text('Card content'), findsOneWidget);
      expect(find.byKey(const ValueKey('test-glass-renderer')), findsOneWidget);
    });

    testWidgets('LumenButton opts into the registered renderer',
        (tester) async {
      const renderer = _TestGlassRenderer();

      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(surfaceRenderer: renderer),
          home: LumenButton(
            onPressed: () {},
            material: const LumenMaterialDefinition(
              type: LumenMaterialType.glass,
            ),
            child: const Text('Button content'),
          ),
        ),
      );

      expect(find.text('Button content'), findsOneWidget);
      expect(find.byKey(const ValueKey('test-glass-renderer')), findsOneWidget);
    });

    testWidgets('LumenDialog inherits the theme surface material',
        (tester) async {
      const renderer = _TestGlassRenderer();
      const glassMaterial = LumenMaterialDefinition(
        type: LumenMaterialType.glass,
      );

      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.dark(
            surfaceRenderer: renderer,
            surfaceMaterial: glassMaterial,
          ),
          home: const LumenDialog(title: Text('Theme glass dialog')),
        ),
      );

      expect(find.text('Theme glass dialog'), findsOneWidget);
      expect(find.byKey(const ValueKey('test-glass-renderer')), findsOneWidget);
    });

    testWidgets('LumenDialog opts into the registered renderer',
        (tester) async {
      const renderer = _TestGlassRenderer();

      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(surfaceRenderer: renderer),
          home: const LumenDialog(
            title: Text('Dialog title'),
            material: LumenMaterialDefinition(
              type: LumenMaterialType.glass,
            ),
          ),
        ),
      );

      expect(find.text('Dialog title'), findsOneWidget);
      expect(find.byKey(const ValueKey('test-glass-renderer')), findsOneWidget);
    });

    testWidgets('LumenSheet opts into the registered renderer',
        (tester) async {
      const renderer = _TestGlassRenderer();

      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(surfaceRenderer: renderer),
          home: const LumenSheet(
            material: LumenMaterialDefinition(
              type: LumenMaterialType.glass,
            ),
            child: Text('Sheet content'),
          ),
        ),
      );

      expect(find.text('Sheet content'), findsOneWidget);
      expect(find.byKey(const ValueKey('test-glass-renderer')), findsOneWidget);
    });

    testWidgets('LumenNavigationMenu opts into the registered renderer',
        (tester) async {
      const renderer = _TestGlassRenderer();

      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(surfaceRenderer: renderer),
          home: const LumenNavigationMenu(
            material: LumenMaterialDefinition(
              type: LumenMaterialType.glass,
            ),
            items: [
              LumenNavigationMenuItem(label: Text('Home')),
            ],
          ),
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.byKey(const ValueKey('test-glass-renderer')), findsOneWidget);
    });
  });
}

class _TestGlassRenderer implements LumenSurfaceRenderer {
  const _TestGlassRenderer();

  @override
  String get id => 'test';

  @override
  LumenRenderingCapabilities get capabilities =>
      LumenRenderingCapabilities();

  @override
  bool canRender(
    LumenMaterialDefinition material,
    LumenRenderingContext context,
  ) =>
      material.type == LumenMaterialType.glass;

  @override
  Widget buildSurface({
    required BuildContext context,
    required LumenMaterialDefinition material,
    required LumenRenderingContext renderingContext,
    required Widget child,
  }) {
    return ColoredBox(
      key: const ValueKey('test-glass-renderer'),
      color: const Color(0x22000000),
      child: child,
    );
  }
}

class _SurfaceSizeRenderer implements LumenSurfaceRenderer {
  Size? surfaceSize;
  LumenMaterialDefinition? material;

  @override
  String get id => 'surface_size_test';

  @override
  LumenRenderingCapabilities get capabilities =>
      LumenRenderingCapabilities();

  @override
  bool canRender(
    LumenMaterialDefinition material,
    LumenRenderingContext context,
  ) =>
      material.type == LumenMaterialType.glass;

  @override
  Widget buildSurface({
    required BuildContext context,
    required LumenMaterialDefinition material,
    required LumenRenderingContext renderingContext,
    required Widget child,
  }) {
    surfaceSize = renderingContext.surfaceSize;
    this.material = material;
    return child;
  }
}

class _TestMaterialExtensionData implements LumenMaterialExtensionData {
  const _TestMaterialExtensionData();

  @override
  String get extensionId => 'test_extension';
}
