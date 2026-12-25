import 'package:flutter/widgets.dart';

import '../button/lumen_icon_button.dart';
import '../text_field/lumen_text_field.dart';

/// A controlled search field with a clear action for non-empty queries.
class LumenSearchField extends StatefulWidget {
  const LumenSearchField({
    required this.value,
    required this.onChanged,
    this.onSubmitted,
    this.leading,
    this.placeholder = 'Search',
    this.semanticLabel = 'Search',
    this.clearSemanticLabel = 'Clear search',
    this.enabled = true,
    this.showDecoration = true,
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? leading;
  final String placeholder;
  final String semanticLabel;
  final String clearSemanticLabel;
  final bool enabled;
  final bool showDecoration;

  @override
  State<LumenSearchField> createState() => _LumenSearchFieldState();
}

class _LumenSearchFieldState extends State<LumenSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );

  @override
  void didUpdateWidget(covariant LumenSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, child) => LumenTextField(
        controller: _controller,
        label: widget.semanticLabel,
        showLabel: false,
        showDecoration: widget.showDecoration,
        placeholder: widget.placeholder,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        enabled: widget.enabled,
        prefix: widget.leading,
        suffix: value.text.isEmpty
            ? null
            : LumenIconButton(
                semanticLabel: widget.clearSemanticLabel,
                icon: const Text('×'),
                onPressed: _clear,
                enabled: widget.enabled,
              ),
      ),
    );
  }
}
