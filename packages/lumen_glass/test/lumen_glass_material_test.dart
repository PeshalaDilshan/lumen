import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_glass/lumen_glass.dart';
import 'package:lumen_glass/src/engine/src/shaders.dart' as engine_shaders;

void main() {
  setUpAll(() {
    // Package-local tests run from this package root. Published applications
    // use the standard packages/lumen_glass/ asset prefix.
    engine_shaders.isLocalTest = true;
  });

  group('LumenGlassMaterial', () {
    test('regular preset uses the adaptive Regular variant', () {
      final material = LumenGlassMaterial.regular.toDefinition();
      final data = material.extensionData! as LumenGlassMaterialData;

      expect(material.type, LumenMaterialType.glass);
      expect(material.color, isNull);
      expect(material.blurSigma, isNull);
      expect(data.variant, LumenGlassVariant.regular);
    });

    test('Clear selects its own variant and does not inherit Regular tint', () {
      final material = LumenGlassMaterial.clear.toDefinition();
      final data = material.extensionData! as LumenGlassMaterialData;

      expect(data.variant, LumenGlassVariant.clear);
      expect(material.color, isNull);
      expect(material.border, isNull);
    });

    test('frosted and tinted presets use selective emphasis', () {
      final frosted = LumenGlassMaterial.frosted.toDefinition();
      final tinted = LumenGlassMaterial.tinted.toDefinition();

      expect(frosted.blurSigma, 18);
      expect(frosted.opacity, 0.28);
      expect(tinted.color, const Color(0xFF5578E8));
      expect(tinted.opacity, 0.20);
    });

    test('custom radius overrides preset radius', () {
      final material = LumenGlassMaterial.regular.toDefinition(
        borderRadius: BorderRadius.circular(24),
      );
      expect(material.borderRadius, BorderRadius.circular(24));
    });

    test('extension metadata survives component material resolution', () {
      final material = LumenGlassMaterial.clear.toDefinition();
      final resolved = material.copyWith(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(16),
      );

      final data = resolved.extensionData! as LumenGlassMaterialData;
      expect(data.variant, LumenGlassVariant.clear);
      expect(data.extensionId, 'lumen_glass');
    });
  });

  group('LumenGlassSettings', () {
    test('defaults to adaptive Regular engine settings', () {
      const settings = LumenGlassSettings();

      expect(settings.variant, LumenGlassVariant.regular);
      expect(settings.blurSigma, isNull);
      expect(settings.refractionHeight, isNull);
      expect(settings.refractionAmount, isNull);
    });

    test('supports the Clear profile and explicit optical overrides', () {
      const settings = LumenGlassSettings(
        variant: LumenGlassVariant.clear,
        blurSigma: 4,
        refractionAmount: 0,
      );

      expect(settings.variant, LumenGlassVariant.clear);
      expect(settings.blurSigma, 4);
      expect(settings.refractionAmount, 0);
    });

    test('can restore variant defaults after applying optical overrides', () {
      const settings = LumenGlassSettings(
        variant: LumenGlassVariant.clear,
        blurSigma: 4,
        refractionAmount: 0,
        tintAmount: 0.5,
      );

      final updated = settings.copyWith(clearOpticalOverrides: true);

      expect(updated.variant, LumenGlassVariant.clear);
      expect(updated.blurSigma, isNull);
      expect(updated.refractionAmount, isNull);
      expect(updated.tintAmount, isNull);
    });
  });

  group('LumenGlassAppearance', () {
    test('resolves tint, brightness and visibility independently', () {
      const appearance = LumenGlassAppearance(
        variant: LumenGlassVariant.regular,
        brightness: Brightness.dark,
        tint: Color(0x44FFFFFF),
        visibility: 0.65,
      );

      expect(appearance.variant, LumenGlassVariant.regular);
      expect(appearance.brightness, Brightness.dark);
      expect(appearance.tint, const Color(0x44FFFFFF));
      expect(appearance.visibility, 0.65);
      expect(
        appearance,
        const LumenGlassAppearance(
          variant: LumenGlassVariant.regular,
          brightness: Brightness.dark,
          tint: Color(0x44FFFFFF),
          visibility: 0.65,
        ),
      );

      expect(appearance.copyWith(clearBrightness: true).brightness, isNull);
    });
  });

  group('LumenGlassDimming', () {
    testWidgets('defaults to a 35 percent black veil and ignores input',
        (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            fit: StackFit.expand,
            children: [LumenGlassDimming()],
          ),
        ),
      );

      final dimming = tester.widget<ColoredBox>(find.byType(ColoredBox));
      expect(dimming.color.a, closeTo(0.35, 0.000001));
      expect(dimming.color.red, 0);
      expect(find.byType(IgnorePointer), findsOneWidget);
      expect(find.byType(ExcludeSemantics), findsOneWidget);
    });

    testWidgets('supports custom dimming strength', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            fit: StackFit.expand,
            children: [LumenGlassDimming(opacity: 0.2)],
          ),
        ),
      );

      expect(
        tester.widget<ColoredBox>(find.byType(ColoredBox)).color,
        const Color(0x33000000),
      );
    });
  });

  group('LumenGlassAccessibility', () {
    test('reduced transparency uses a stronger frosted Regular profile', () {
      const accessibility = LumenGlassAccessibility(
        reduceTransparency: true,
      );
      const resolved = LumenGlassSettings(
        variant: LumenGlassVariant.clear,
      );

      final settings = accessibility.resolve(
        resolved,
        highContrast: false,
      );

      expect(settings.variant, LumenGlassVariant.regular);
      expect(settings.blurSigma, greaterThanOrEqualTo(18));
      expect(settings.tintAmount, greaterThanOrEqualTo(0.85));
    });

    test('high contrast strengthens contour without switching variants', () {
      const accessibility = LumenGlassAccessibility();
      const resolved = LumenGlassSettings(variant: LumenGlassVariant.clear);

      final settings = accessibility.resolve(
        resolved,
        highContrast: true,
      );

      expect(settings.variant, LumenGlassVariant.clear);
      expect(settings.contourStrength, greaterThanOrEqualTo(0.85));
      expect(settings.contourDirectionality, 1);
    });
  });

  group('LumenGlassRenderer', () {
    test('reports baseline fallback capabilities', () {
      const renderer = LumenGlassRenderer();
      expect(
        renderer.capabilities.supports(LumenRenderingFeature.backdropBlur),
        isTrue,
      );
      expect(
        renderer.capabilities.supports(LumenRenderingFeature.reflections),
        isFalse,
      );
    });

    test('declines glass materials owned by another extension', () {
      const renderer = LumenGlassRenderer();
      const material = LumenMaterialDefinition(
        type: LumenMaterialType.glass,
        extensionData: _ForeignMaterialExtensionData(),
      );
      const context = LumenRenderingContext(
        brightness: Brightness.light,
        textDirection: TextDirection.ltr,
        devicePixelRatio: 1,
        reduceMotion: false,
        highContrast: false,
      );

      expect(renderer.canRender(material, context), isFalse);
      expect(
        renderer.canRender(
          const LumenMaterialDefinition(type: LumenMaterialType.glass),
          context,
        ),
        isTrue,
      );
    });

    test('does not report refraction when the profile disables it', () {
      const renderer = LumenGlassRenderer(
        settings: LumenGlassSettings(refractionAmount: 0),
      );
      expect(
        renderer.capabilities.supports(LumenRenderingFeature.refraction),
        isFalse,
      );
    });

    testWidgets('renders a Clear surface inside a Lumen Glass layer',
        (tester) async {
      const renderer = LumenGlassRenderer();
      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.dark(surfaceRenderer: renderer),
          home: Stack(
            children: [
              const Positioned.fill(
                child: ColoredBox(color: Color(0xFF253F68)),
              ),
              LumenGlassLayer(
                settings: const LumenGlassSettings(
                  variant: LumenGlassVariant.clear,
                ),
                forceFallback: true,
                child: Center(
                  child: LumenSurface(
                    material: LumenGlassMaterial.clear.toDefinition(),
                    child: const Text('Clear layer content'),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Clear layer content'), findsOneWidget);
      expect(find.byType(LumenGlassLayer), findsOneWidget);
    });

    testWidgets('renders a glass surface with a fallback backdrop filter',
        (tester) async {
      const renderer = LumenGlassRenderer();
      await tester.pumpWidget(
        LumenApp(
          theme: LumenThemeData.light(surfaceRenderer: renderer),
          home: Stack(
            children: [
              const Positioned.fill(
                child: ColoredBox(color: Color(0xFF336699)),
              ),
              Center(
                child: LumenSurface(
                  material: LumenGlassMaterial.regular.toDefinition(),
                  child: const Text('Glass surface'),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Glass surface'), findsOneWidget);
      expect(find.byType(LumenSurface), findsOneWidget);
    });
  });
}

class _ForeignMaterialExtensionData implements LumenMaterialExtensionData {
  const _ForeignMaterialExtensionData();

  @override
  String get extensionId => 'another_extension';
}
