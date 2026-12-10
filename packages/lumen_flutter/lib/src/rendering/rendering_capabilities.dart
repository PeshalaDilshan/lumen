import 'package:flutter/foundation.dart';

/// Rendering features supported by a [LumenSurfaceRenderer].
@immutable
class LumenRenderingCapabilities {
  const LumenRenderingCapabilities({
    this.backdropFilter = false,
    this.refraction = false,
    this.lighting = false,
    this.shaders = false,
    this.advancedCompositing = false,
  });

  /// Whether the renderer can sample and filter content behind a surface.
  final bool backdropFilter;

  /// Whether the renderer can distort sampled content.
  final bool refraction;

  /// Whether the renderer can produce directional or environment lighting.
  final bool lighting;

  /// Whether the renderer uses custom GPU shaders.
  final bool shaders;

  /// Whether the renderer supports advanced multi-layer compositing.
  final bool advancedCompositing;

  /// Capabilities available from the core fallback renderer.
  static const basic = LumenRenderingCapabilities();

  /// Whether every capability requested by [required] is available.
  bool supports(LumenRenderingCapabilities required) {
    return (!required.backdropFilter || backdropFilter) &&
        (!required.refraction || refraction) &&
        (!required.lighting || lighting) &&
        (!required.shaders || shaders) &&
        (!required.advancedCompositing || advancedCompositing);
  }
}
