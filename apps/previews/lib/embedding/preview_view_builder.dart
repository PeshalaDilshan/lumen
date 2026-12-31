import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import '../registry/preview_configuration.dart';
import '../registry/preview_registry.dart';
import 'preview_update_channel.dart';
import 'preview_view_data.dart';

class PreviewViewBuilder extends StatefulWidget {
  const PreviewViewBuilder({super.key, required this.data, this.themeUpdates});

  final PreviewViewData? data;
  final Stream<PreviewThemeUpdate>? themeUpdates;

  @override
  State<PreviewViewBuilder> createState() => _PreviewViewBuilderState();
}

class _PreviewViewBuilderState extends State<PreviewViewBuilder> {
  late PreviewViewData? _data = widget.data;
  StreamSubscription<PreviewThemeUpdate>? _themeSubscription;

  @override
  void initState() {
    super.initState();
    _themeSubscription = (widget.themeUpdates ?? previewThemeUpdates).listen(
      _updateTheme,
    );
  }

  void _updateTheme(PreviewThemeUpdate update) {
    final current = _data?.configuration;
    if (current == null) return;
    final style = LumenStyle.values.where(
      (value) => value.name == update.style,
    );
    final brightness = LumenBrightness.values.where(
      (value) => value.name == update.brightness,
    );
    if (style.isEmpty || brightness.isEmpty) return;
    setState(() {
      _data = PreviewViewData(
        PreviewConfiguration(
          version: current.version,
          instanceId: current.instanceId,
          previewId: current.previewId,
          style: style.first,
          brightness: brightness.first,
          options: current.options,
        ),
      );
    });
  }

  @override
  void didUpdateWidget(PreviewViewBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) _data = widget.data;
  }

  @override
  void dispose() {
    _themeSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final configuration = _data?.configuration;
    if (configuration == null) {
      return const Center(child: Text('Preview unavailable'));
    }
    final theme = LumenThemeData.fromStyle(
      style: configuration.style,
      brightness: configuration.brightness,
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LumenTheme(
        data: theme,
        child: ColoredBox(
          color: theme.colors.background,
          child: PreviewRegistry.build(context, configuration),
        ),
      ),
    );
  }
}

PreviewConfiguration? tryParsePreviewConfiguration(Object? value) {
  try {
    return PreviewViewData.fromInitialData(value).configuration;
  } on FormatException {
    return null;
  }
}
