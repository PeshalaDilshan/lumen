import 'package:flutter/widgets.dart';

import '../accordion/lumen_accordion.dart';

/// A standalone disclosure that shares interaction behavior with
/// [LumenAccordion].
///
/// When [expanded] is non-null, expansion is controlled by the caller and
/// changes are reported through [onChanged]. Otherwise, [initiallyExpanded]
/// seeds state owned by this widget.
class LumenCollapsible extends StatelessWidget {
  const LumenCollapsible({
    required this.trigger,
    required this.child,
    this.expanded,
    this.initiallyExpanded = false,
    this.onChanged,
    this.enabled = true,
    super.key,
  });

  final Widget trigger;
  final Widget child;
  final bool? expanded;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final Set<int>? expandedIndexes = switch (expanded) {
      null => null,
      true => const <int>{0},
      false => const <int>{},
    };

    return LumenAccordion(
      items: [
        LumenAccordionItem(
          title: trigger,
          content: child,
          initiallyExpanded: initiallyExpanded,
          enabled: enabled,
        ),
      ],
      expandedIndexes: expandedIndexes,
      onChanged: (indexes) => onChanged?.call(indexes.contains(0)),
      showDividers: false,
    );
  }
}
