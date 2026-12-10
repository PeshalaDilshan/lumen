import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../compositing/lumen_glass_compositing.dart';
import 'lumen_glass_refraction.dart';

/// Applies a fragment-shader image filter to the backdrop behind [child].
///
/// The shader is retained for this widget's lifetime and released when the
/// widget is disposed. Unsupported backends use the native blur fallback.
class LumenGlassRefractionFilter extends StatefulWidget {
  const LumenGlassRefractionFilter({
    required this.program,
    required this.refraction,
    required this.child,
    this.blurSigma = 0,
    this.compositing = const LumenGlassCompositing(),
    super.key,
  });

  final ui.FragmentProgram program;
  final LumenGlassRefraction refraction;
  final Widget child;
  final double blurSigma;
  final LumenGlassCompositing compositing;

  @override
  State<LumenGlassRefractionFilter> createState() =>
      _LumenGlassRefractionFilterState();
}

class _LumenGlassRefractionFilterState
    extends State<LumenGlassRefractionFilter> {
  late ui.FragmentShader _shader;

  @override
  void initState() {
    super.initState();
    _shader = widget.program.fragmentShader();
  }

  @override
  void didUpdateWidget(covariant LumenGlassRefractionFilter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.program != widget.program) {
      _shader.dispose();
      _shader = widget.program.fragmentShader();
    }
  }

  @override
  void dispose() {
    _shader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!ui.ImageFilter.isShaderFilterSupported) return _fallback();

    // ImageFilter.shader supplies the first vec2 (input dimensions) and first
    // sampler (backdrop texture) automatically. Remaining float slots begin
    // after that vec2, at indices 2, 3, and 4.
    _shader
      ..setFloat(2, widget.refraction.strength)
      ..setFloat(3, widget.refraction.opticalDepth)
      ..setFloat(4, widget.refraction.chromaticAberration);

    final shaderFilter = ui.ImageFilter.shader(_shader);
    final filter = widget.blurSigma > 0
        ? ui.ImageFilter.compose(
            outer: ui.ImageFilter.blur(
              sigmaX: widget.blurSigma,
              sigmaY: widget.blurSigma,
            ),
            inner: shaderFilter,
          )
        : shaderFilter;

    return BackdropFilter(
      filter: filter,
      blendMode: widget.compositing.backdropBlendMode,
      child: widget.child,
    );
  }

  Widget _fallback() {
    if (widget.blurSigma <= 0) return widget.child;
    return BackdropFilter(
      filter: ui.ImageFilter.blur(
        sigmaX: widget.blurSigma,
        sigmaY: widget.blurSigma,
      ),
      blendMode: widget.compositing.backdropBlendMode,
      child: widget.child,
    );
  }
}
