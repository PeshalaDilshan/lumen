import 'package:flutter/widgets.dart';

import '../button/lumen_button.dart';

/// Caller-owned filter configuration for [LumenFilterBar].
class LumenFilter<T> {
  const LumenFilter({required this.value, required this.label});

  final T value;
  final String label;
}

/// A compact controlled set of filters with explicit selected values.
class LumenFilterBar<T> extends StatelessWidget {
  const LumenFilterBar({
    required this.filters,
    required this.selected,
    required this.onChanged,
    this.clearLabel = 'Clear filters',
    super.key,
  });

  final List<LumenFilter<T>> filters;
  final Set<T> selected;
  final ValueChanged<Set<T>> onChanged;
  final String clearLabel;

  void _toggle(LumenFilter<T> filter) {
    final next = Set<T>.of(selected);
    if (!next.add(filter.value)) next.remove(filter.value);
    onChanged(Set<T>.unmodifiable(next));
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final filter in filters)
          LumenButton(
            variant: selected.contains(filter.value)
                ? LumenButtonVariant.secondary
                : LumenButtonVariant.outline,
            onPressed: () => _toggle(filter),
            child: Text(filter.label),
          ),
        if (selected.isNotEmpty)
          LumenButton(
            variant: LumenButtonVariant.ghost,
            onPressed: () => onChanged(<T>{}),
            child: Text(clearLabel),
          ),
      ],
    );
  }
}
