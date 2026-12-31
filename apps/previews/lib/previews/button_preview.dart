import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

class ButtonPreview extends StatefulWidget {
  const ButtonPreview({super.key});

  @override
  State<ButtonPreview> createState() => _ButtonPreviewState();
}

class _ButtonPreviewState extends State<ButtonPreview> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => Center(
    child: LumenButton(
      onPressed: () => setState(() => _count++),
      child: Text(_count == 0 ? 'Get started' : 'Pressed $_count times'),
    ),
  );
}
