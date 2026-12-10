import 'dart:ui' as ui;

/// Loads and caches compiled Flutter fragment programs used by Lumen Glass.
class LumenGlassShaderLibrary {
  const LumenGlassShaderLibrary({
    this.edgeHighlightAsset = edgeHighlightAssetPath,
    this.refractionAsset = refractionAssetPath,
  });

  static const String edgeHighlightAssetPath =
      'packages/lumen_glass/shaders/glass_edge_highlight.frag';
  static const String refractionAssetPath =
      'packages/lumen_glass/shaders/glass_refraction.frag';

  static final Map<String, Future<ui.FragmentProgram>> _programs = {};
  static final Set<String> _loadedAssets = {};

  final String edgeHighlightAsset;
  final String refractionAsset;

  bool isLoaded(String asset) => _loadedAssets.contains(asset);

  Future<ui.FragmentProgram> loadProgram(String asset) {
    if (asset.trim().isEmpty) {
      return Future<ui.FragmentProgram>.error(
        ArgumentError.value(asset, 'asset', 'Must not be empty.'),
      );
    }
    final cached = _programs[asset];
    if (cached != null) return cached;

    final loading = ui.FragmentProgram.fromAsset(asset).then(
      (program) {
        _loadedAssets.add(asset);
        return program;
      },
      onError: (Object error, StackTrace stackTrace) {
        _programs.remove(asset);
        Error.throwWithStackTrace(error, stackTrace);
      },
    );
    _programs[asset] = loading;
    return loading;
  }

  Future<ui.FragmentProgram> loadEdgeHighlight() =>
      loadProgram(edgeHighlightAsset);

  Future<ui.FragmentProgram> loadRefraction() =>
      loadProgram(refractionAsset);
}
