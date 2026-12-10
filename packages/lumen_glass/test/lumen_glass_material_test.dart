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

  group('LumenGlassRenderer', () {
    test('advertises only implemented rendering capabilities', () {
      const renderer = LumenGlassRenderer();

      expect(
        renderer.capabilities.supports(LumenRenderingFeature.backdropBlur),
        isTrue,
      );
      expect(
        renderer.capabilities.supports(LumenRenderingFeature.refraction),
        isFalse,
      );
      expect(
        renderer.capabilities.supports(LumenRenderingFeature.shaders),
        isFalse,
      );
    });
  });
}
