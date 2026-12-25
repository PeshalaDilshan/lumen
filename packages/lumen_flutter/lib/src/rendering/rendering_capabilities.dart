/// Optional rendering features an implementation can provide.
enum LumenRenderingFeature {
  backdropBlur,
  foregroundBlur,
  shaders,
  refraction,
  lighting,
  reflections,
  advancedCompositing,
  platformNativeMaterials,
}

/// Immutable capability declaration for a surface renderer.
class LumenRenderingCapabilities {
  LumenRenderingCapabilities({
    Set<LumenRenderingFeature> features = const <LumenRenderingFeature>{},
  }) : features = Set<LumenRenderingFeature>.unmodifiable(features);

  final Set<LumenRenderingFeature> features;

  bool supports(LumenRenderingFeature feature) => features.contains(feature);

  bool supportsAll(Iterable<LumenRenderingFeature> requested) =>
      requested.every(supports);
}
