import '../registry/preview_configuration.dart';

class PreviewViewData {
  const PreviewViewData(this.configuration);

  final PreviewConfiguration configuration;

  factory PreviewViewData.fromInitialData(Object? value) {
    final normalized = _normalize(value);
    return PreviewViewData(PreviewConfiguration.fromJson(normalized));
  }

  static Object? _normalize(Object? value) {
    if (value is Map) {
      final result = <String, Object?>{};
      for (final entry in value.entries) {
        if (entry.key is! String) {
          throw const FormatException('Preview data keys must be strings.');
        }
        result[entry.key as String] = _normalize(entry.value);
      }
      return result;
    }
    if (value is List) return value.map(_normalize).toList(growable: false);
    return value;
  }
}
