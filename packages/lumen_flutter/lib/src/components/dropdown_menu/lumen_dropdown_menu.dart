import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../selection/lumen_menu_anchor.dart';
import '../selection/lumen_menu_item.dart';

/// An action or value displayed inside [LumenDropdownMenu].
class LumenDropdownMenuItem<T> {
  const LumenDropdownMenuItem({
    required this.value,
    required this.label,
    this.enabled = true,
    this.leading,
    this.destructive = false,
  });

  final T value;
  final String label;
  final bool enabled;
  final Widget? leading;
  final bool destructive;
}

/// A compact menu attached to a caller-provided trigger.
class LumenDropdownMenu<T> extends StatelessWidget {
  const LumenDropdownMenu({
    required this.items,
    required this.onSelected,
    required this.child,
    this.width = 220,
    this.semanticLabel,
    super.key,
  });

  final List<LumenDropdownMenuItem<T>> items;
  final ValueChanged<T>? onSelected;
  final Widget child;
  final double width;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return LumenMenuAnchor(
      width: width,
      enabled: onSelected != null,
      semanticLabel: semanticLabel,
      builder: (context, isOpen, toggle) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: child,
      ),
      menuBuilder: (context, close) => SingleChildScrollView(
        padding: EdgeInsets.all(theme.spacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < items.length; index++)
              _DropdownMenuTile<T>(
                index: index,
                item: items[index],
                onTap: items[index].enabled && onSelected != null
                    ? () {
                        onSelected!(items[index].value);
                        close();
                      }
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

class _DropdownMenuTile<T> extends StatelessWidget {
  const _DropdownMenuTile({
    required this.index,
    required this.item,
    required this.onTap,
  });

  final int index;
  final LumenDropdownMenuItem<T> item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return LumenMenuItem(
      index: index,
      enabled: item.enabled && onTap != null,
      onPressed: onTap,
      child: Row(
        children: [
          if (item.leading != null) ...[
            item.leading!,
            SizedBox(width: theme.spacing.sm),
          ],
          Expanded(
            child: Text(
              item.label,
              style: theme.typography.body.copyWith(
                color: !item.enabled
                    ? theme.colors.mutedForeground
                    : item.destructive
                        ? theme.colors.destructive
                        : theme.colors.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
