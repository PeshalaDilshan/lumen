/// Configuration and shared policy for the Liquid Glass renderer.
class LumenGlassEngine {
  const LumenGlassEngine({
    this.maxBlurSigma = 40,
  }) : assert(maxBlurSigma >= 0);

  /// Upper bound for requested backdrop blur, in logical pixels.
  ///
  /// Capping blur avoids unexpectedly expensive off-screen filtering.
  final double maxBlurSigma;

  /// Clamps a material's requested blur to the configured engine limit.
  double resolveBlurSigma(double requestedSigma) {
    if (requestedSigma <= 0) return 0;
    return requestedSigma > maxBlurSigma ? maxBlurSigma : requestedSigma;
  }
}
