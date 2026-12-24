import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// One labeled marker in a [LumenLegend].
class LumenLegendItem {
  const LumenLegendItem({required this.label, required this.color});

  final String label;
  final Color color;
}

/// A responsive row of labeled visualization markers.
class LumenLegend extends StatelessWidget {
  const LumenLegend({required this.items, this.wrap = true, super.key});

  final List<LumenLegendItem> items;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final children = [
      for (final item in items)
        Semantics(
          label: item.label,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration:
                    BoxDecoration(color: item.color, shape: BoxShape.circle),
              ),
              SizedBox(width: theme.spacing.xs),
              Text(item.label, style: theme.typography.label),
            ],
          ),
        ),
    ];
    return wrap
        ? Wrap(
            spacing: theme.spacing.md,
            runSpacing: theme.spacing.sm,
            children: children,
          )
        : Row(mainAxisSize: MainAxisSize.min, children: children);
  }
}
