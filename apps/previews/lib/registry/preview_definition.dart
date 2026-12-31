import 'package:flutter/widgets.dart';

import 'preview_configuration.dart';

typedef PreviewBuilder =
    Widget Function(BuildContext context, PreviewConfiguration configuration);

class PreviewDefinition {
  const PreviewDefinition({required this.id, required this.builder});

  final String id;
  final PreviewBuilder builder;
}
