import 'package:flutter/painting.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

/// Glass-oriented material presets built on Lumen's shared material contract.
abstract final class LumenGlassMaterials {
  /// Frosted glass with a restrained highlight outline.
  static const frosted = LumenMaterialDefinition.translucent(
    opacity: 0.68,
    blurSigma: 18,
    borderColor: Color(0x33FFFFFF),
    borderWidth: 1,
  );

  /// Subtle glass for compact controls and navigation surfaces.
  static const subtle = LumenMaterialDefinition.translucent(
    opacity: 0.78,
    blurSigma: 12,
    borderColor: Color(0x22FFFFFF),
    borderWidth: 0.75,
  );
}
