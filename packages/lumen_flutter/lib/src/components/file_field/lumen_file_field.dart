import 'package:flutter/widgets.dart';

import '../button/lumen_button.dart';
import '../card/lumen_card.dart';

/// A renderer-neutral file selection surface.
///
/// The package deliberately does not choose a platform file picker. The
/// application supplies [onPick] and owns the selected file representation.
class LumenFileField extends StatelessWidget {
  const LumenFileField({
    required this.onPick,
    this.fileName,
    this.label = 'File',
    this.pickLabel = 'Choose file',
    this.emptyLabel = 'No file selected',
    this.preview,
    this.enabled = true,
    super.key,
  });

  final VoidCallback? onPick;
  final String? fileName;
  final String label;
  final String pickLabel;
  final String emptyLabel;
  final Widget? preview;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return LumenCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 8),
          if (preview != null) ...[preview!, const SizedBox(height: 8)],
          Text(fileName ?? emptyLabel),
          const SizedBox(height: 12),
          LumenButton(
            onPressed: enabled ? onPick : null,
            child: Text(pickLabel),
          ),
        ],
      ),
    );
  }
}
