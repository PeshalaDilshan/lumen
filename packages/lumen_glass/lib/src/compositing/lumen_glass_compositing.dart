import 'package:flutter/painting.dart';

/// Backdrop compositing policy used by the Liquid Glass renderer.
class LumenGlassCompositing {
  const LumenGlassCompositing({
    this.backdropBlendMode = BlendMode.srcOver,
  });

  final BlendMode backdropBlendMode;
}
