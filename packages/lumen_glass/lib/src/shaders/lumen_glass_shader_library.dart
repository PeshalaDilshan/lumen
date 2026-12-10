import 'dart:ui' as ui;

/// Loads and caches compiled Flutter fragment programs used by Lumen Glass.
///
/// Programs are cached by asset key for the lifetime of the process. Failed
/// loads are evicted so a later attempt can retry after an asset/configuration
/// issue has been corrected.
class LumenGlassShaderLibrary {
  const LumenGlassShaderLibrary({
    this.edgeHighlightAsset = edgeHighlightAssetPath,
  });

  static const String edgeHighlightAssetPath =
      'packages/lumen_glass/shaders/glass_edge_highlight.frag';

  static final Map<String, Future<ui.FragmentProgram>> _programs = {};
  static final Set<String> _loadedAssets = {};

  final String edgeHighlightAsset;

  /// Whether [asset] has successfully compiled and loaded in this process.
  bool isLoaded(String asset) => _loadedAssets.contains(asset);

  /// Loads a shader program, sharing an in-flight load with other callers.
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

  /// Loads the bundled edge-highlight shader.
  Future<ui.FragmentProgram> loadEdgeHighlight() {
    return loadProgram(edgeHighlightAsset);
  }
}
