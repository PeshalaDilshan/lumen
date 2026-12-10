import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';
import 'package:lumen_glass/lumen_glass.dart';

void main() {
  group('LumenGlassMaterial', () {
    test('regular preset creates a glass material definition', () {
      final material = LumenGlassMaterial.regular.toDefinition();
      expect(material.type, LumenMaterialType.glass);
      expect(material.opacity, 0.18);
      expect(material.blurSigma, 18);
      expect(material.border, isNotNull);
    });

    test('presets expose distinct blur and tint strengths', () {
      final clear = LumenGlassMaterial.clear.toDefinition();
      final frosted = LumenGlassMaterial.frosted.toDefinition();
      expect(clear.blurSigma, lessThan(frosted.blurSigma!));
      expect(clear.opacity, lessThan(frosted.opacity));
    });

    test('custom radius overrides preset radius', () {
      final material = LumenGlassMaterial.regular.toDefinition(
        borderRadius: BorderRadius.circular(24),
      );
      expect(material.borderRadius, BorderRadius.circular(24));
    });
  });

  group('LumenGlassSettings', () {
    test('uses adaptive blur unless an explicit sigma is supplied', () {
      const adaptive = LumenGlassSettings();
      const fixed = LumenGlassSettings(blurSigma: 12);

      expect(adaptive.blurSigma, isNull);
      expect(fixed.blurSigma, 12);
      expect(adaptive.refractionFitsShape, isTrue);
    });
  });

  group('LumenGlassAppearance', () {
    test('exposes Lumen-owned tint and visibility configuration', () {
      const appearance = LumenGlassAppearance(
        tint: Color(0x44FFFFFF),
        visibility: 0.65,
      );

      expect(appearance.tint, const Color(0x44FFFFFF));
      expect(appearance.visibility, 0.65);
    });
  });

  group('LumenGlassRefraction', () {
    test('defaults enable subtle optical distortion', () {
      const refraction = LumenGlassRefraction();
      expect(refraction.isEnabled, isTrue);
      expect(refraction.strength, 0.018);
      expect(refraction.opticalDepth, 0.32);
    });

    test('zero strength disables refraction', () {
      const refraction = LumenGlassRefraction(strength: 0);
      expect(refraction.isEnabled, isFalse);
    });
  });

  group('LumenGlassShaderLibrary', () {
    test('rejects an empty shader asset key', () async {
      const library = LumenGlassShaderLibrary();
      await expectLater(library.loadProgram(' '), throwsArgumentError);
    });

    test('loads and caches the bundled edge-highlight program', () async {
      const library = LumenGlassShaderLibrary();
      final first = await library.loadEdgeHighlight();
      final second = await library.loadEdgeHighlight();
      expect(identical(first, second), isTrue);
      expect(
        library.isLoaded(LumenGlassShaderLibrary.edgeHighlightAssetPath),
        isTrue,
      );
    });

    test('loads and caches the refraction program', () async {
      const library = LumenGlassShaderLibrary();
      final first = await library.loadRefraction();
      final second = await library.loadRefraction();
      expect(identical(first, second), isTrue);
      expect(
        library.isLoaded(LumenGlassShaderLibrary.refractionAssetPath),
        isTrue,
      );
    });
  });

  group('LumenGlassRenderer', () {
    test('advertises refraction when the configured material enables it', () {
      const renderer = LumenGlassRenderer();
      expect(
        renderer.capabilities.supports(LumenRenderingFeature.refraction),
        isTrue,
      );
      const fallbackRenderer = LumenGlassRenderer(
        refraction: LumenGlassRefraction(strength: 0),
      );
      expect(
        fallbackRenderer.capabilities.supports(LumenRenderingFeature.refraction),
        isFalse,
      );
    });

    test('does not claim environment reflections', () {
      const renderer = LumenGlassRenderer();
      expect(
        renderer.capabilities.supports(LumenRenderingFeature.reflections),
        isFalse,
      );
    });

    test('does not claim arbitrary backdrop blend modes yet', () {
      const renderer = LumenGlassRenderer(
        compositing: LumenGlassCompositing(
          backdropBlendMode: BlendMode.screen,
        ),
      );
      expect(
        renderer.capabilities.supports(
          LumenRenderingFeature.advancedCompositing,
        ),
        isFalse,
      );
    });

    testWidgets('renders the glass surface with native backdrop filtering',
        (tester) async {
      const renderer = LumenGlassRenderer(
        refraction: LumenGlassRefraction(strength: 0),
      );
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
      expect(find.byType(BackdropFilter), findsOneWidget);
    });
  });
}
