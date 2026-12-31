import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

class TogglePreview extends StatefulWidget {
  const TogglePreview({super.key});

  @override
  State<TogglePreview> createState() => _TogglePreviewState();
}

class _TogglePreviewState extends State<TogglePreview> {
  bool _enabled = true;

  @override
  Widget build(BuildContext context) => Center(
    child: LumenSwitch(
      value: _enabled,
      onChanged: (value) => setState(() => _enabled = value),
      label: Text(_enabled ? 'Notifications on' : 'Notifications off'),
    ),
  );
}
