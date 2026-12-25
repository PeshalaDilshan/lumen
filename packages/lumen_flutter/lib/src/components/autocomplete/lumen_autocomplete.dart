import 'package:flutter/widgets.dart';

import '../selection/lumen_menu_anchor.dart';
import '../selection/lumen_menu_item.dart';
import '../text_field/lumen_text_field.dart';

/// A selectable autocomplete option with a caller-owned value.
class LumenAutocompleteOption<T> {
  const LumenAutocompleteOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// A text field with a filtered, keyboard-navigable option menu.
class LumenAutocomplete<T> extends StatefulWidget {
  const LumenAutocomplete({
    required this.options,
    required this.onSelected,
    this.controller,
    this.label,
    this.placeholder,
    this.enabled = true,
    this.maxOptions = 8,
    super.key,
  }) : assert(maxOptions > 0);

  final List<LumenAutocompleteOption<T>> options;
  final ValueChanged<T> onSelected;
  final TextEditingController? controller;
  final String? label;
  final String? placeholder;
  final bool enabled;
  final int maxOptions;

  @override
  State<LumenAutocomplete<T>> createState() => _LumenAutocompleteState<T>();
}

class _LumenAutocompleteState<T> extends State<LumenAutocomplete<T>> {
  late final TextEditingController _ownedController = TextEditingController();
  String _query = '';

  TextEditingController get _controller =>
      widget.controller ?? _ownedController;

  @override
  void dispose() {
    _ownedController.dispose();
    super.dispose();
  }

  List<LumenAutocompleteOption<T>> get _matches {
    final query = _query.trim().toLowerCase();
    return widget.options
        .where(
          (option) =>
              query.isEmpty || option.label.toLowerCase().contains(query),
        )
        .take(widget.maxOptions)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return LumenMenuAnchor(
      enabled: widget.enabled,
      width: 320,
      semanticLabel: widget.label ?? 'Autocomplete',
      builder: (context, isOpen, toggle) => LumenTextField(
        controller: _controller,
        label: widget.label,
        placeholder: widget.placeholder,
        enabled: widget.enabled,
        onChanged: (value) {
          setState(() => _query = value);
          if (!isOpen && value.isNotEmpty) toggle();
        },
      ),
      menuBuilder: (context, close) {
        final matches = _matches;
        if (matches.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No matches found.'),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < matches.length; index++)
              LumenMenuItem(
                index: index,
                autofocus: index == 0,
                onPressed: () {
                  _controller.text = matches[index].label;
                  widget.onSelected(matches[index].value);
                  close();
                },
                child: Text(matches[index].label),
              ),
          ],
        );
      },
    );
  }
}
