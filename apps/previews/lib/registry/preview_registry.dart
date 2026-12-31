import 'package:flutter/widgets.dart';
import '../previews/button_preview.dart';
import '../previews/card_preview.dart';
import '../previews/toggle_preview.dart';
import 'preview_configuration.dart';
import 'preview_definition.dart';

class PreviewRegistry {
  PreviewRegistry._();

  static final _unknown = PreviewDefinition(
    id: 'unknown',
    builder: (context, configuration) =>
        const Center(child: Text('Preview unavailable')),
  );

  static final Map<String, PreviewDefinition> _definitions = Map.unmodifiable({
    'button': PreviewDefinition(
      id: 'button',
      builder: (context, configuration) => const ButtonPreview(),
    ),
    'card': PreviewDefinition(
      id: 'card',
      builder: (context, configuration) => const CardPreview(),
    ),
    'toggle': PreviewDefinition(
      id: 'toggle',
      builder: (context, configuration) => const TogglePreview(),
    ),
  });

  static PreviewDefinition lookup(String id) => _definitions[id] ?? _unknown;

  static Widget build(
    BuildContext context,
    PreviewConfiguration configuration,
  ) => lookup(configuration.previewId).builder(context, configuration);

  static List<String> get ids => List.unmodifiable(_definitions.keys);
}
