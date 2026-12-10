/// Controls shader-based distortion of the backdrop behind a glass surface.
class LumenGlassRefraction {
  const LumenGlassRefraction({
    this.strength = 0.018,
    this.opticalDepth = 0.32,
    this.chromaticAberration = 0.0012,
  })  : assert(strength >= 0 && strength <= 0.08),
        assert(opticalDepth >= 0 && opticalDepth <= 1),
        assert(chromaticAberration >= 0 && chromaticAberration <= 0.01);

  /// Maximum normalized UV displacement. Zero disables refraction.
  final double strength;
  /// Attenuation through the apparent thickness of the glass.
  final double opticalDepth;
  /// Small RGB channel separation near the curved edge.
  final double chromaticAberration;
  bool get isEnabled => strength > 0;
}
