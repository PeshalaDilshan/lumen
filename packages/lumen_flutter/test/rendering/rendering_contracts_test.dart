import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  group('LumenRenderingCapabilities', () {
    test('basic renderer exposes no optional rendering capabilities', () {
      expect(LumenRenderingCapabilities.basic.backdropFilter, isFalse);
      expect(LumenRenderingCapabilities.basic.refraction, isFalse);
      expect(LumenRenderingCapabilities.basic.lighting, isFalse);
      expect(LumenRenderingCapabilities.basic.shaders, isFalse);
    });

    test('supports only capabilities advertised by the renderer', () {
      const available = LumenRenderingCapabilities(
        backdropFilter: true,
        lighting: true,
      );

      expect(
        available.supports(
          const LumenRenderingCapabilities(backdropFilter: true),
        ),
        isTrue,
      );
      expect(
        available.supports(
          const LumenRenderingCapabilities(refraction: true),
        ),
        isFalse,
      );
    });
  });

  group('LumenMaterialDefinition', () {
    test('solid material defaults to an opaque surface', () {
      const material = LumenMaterialDefinition.solid();

      expect(material.opacity, 1);
      expect(material.blurSigma, 0);
      expect(material.elevation, 0);
    });

    test('translucent material carries renderer-neutral effect hints', () {
      const material = LumenMaterialDefinition.translucent();

      expect(material.opacity, 0.72);
      expect(material.blurSigma, 16);
      expect(material.borderWidth, 1);
    });
  });
}
