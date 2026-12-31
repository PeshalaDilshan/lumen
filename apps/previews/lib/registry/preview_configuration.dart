import 'package:lumen_flutter/lumen_flutter.dart';

class PreviewConfiguration {
  const PreviewConfiguration({
    required this.version,
    required this.instanceId,
    required this.previewId,
    required this.style,
    required this.brightness,
    required this.options,
  });

  final int version;
  final String instanceId;
  final String previewId;
  final LumenStyle style;
  final LumenBrightness brightness;
  final Map<String, Object?> options;

  factory PreviewConfiguration.fromJson(Object? value) {
    if (value is! Map<String, Object?> ||
        value.length != 6 ||
        value['version'] != 1) {
      throw const FormatException('Invalid preview configuration.');
    }
    final instanceId = value['instanceId'];
    final previewId = value['previewId'];
    final styleName = value['style'];
    final brightnessName = value['brightness'];
    final rawOptions = value['options'];
    if (instanceId is! String ||
        !RegExp(r'^[a-zA-Z0-9_-]{1,100}$').hasMatch(instanceId) ||
        previewId is! String ||
        !RegExp(r'^[a-z0-9-]{1,80}$').hasMatch(previewId) ||
        styleName is! String ||
        brightnessName is! String ||
        rawOptions is! Map<String, Object?> ||
        !_isJsonSafe(rawOptions)) {
      throw const FormatException('Invalid preview configuration.');
    }
    final style = LumenStyle.values.where((item) => item.name == styleName);
    final brightness = LumenBrightness.values.where(
      (item) => item.name == brightnessName,
    );
    if (style.isEmpty || brightness.isEmpty) {
      throw const FormatException('Unsupported preview theme.');
    }
    return PreviewConfiguration(
      version: 1,
      instanceId: instanceId,
      previewId: previewId,
      style: style.first,
      brightness: brightness.first,
      options: Map.unmodifiable(rawOptions),
    );
  }

  static bool _isJsonSafe(Object? value, [int depth = 0]) {
    if (depth > 8) return false;
    if (value == null || value is String || value is bool) {
      return true;
    }
    if (value is num) return value.isFinite;
    if (value is List<Object?>) {
      return value.length <= 100 &&
          value.every((item) => _isJsonSafe(item, depth + 1));
    }
    if (value is Map<String, Object?>) {
      return value.length <= 100 &&
          value.entries.every(
            (entry) =>
                entry.key.length <= 100 && _isJsonSafe(entry.value, depth + 1),
          );
    }
    return false;
  }
}
