import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../selection/lumen_menu_anchor.dart';
import '../selection/lumen_menu_item.dart';

/// An action in a [LumenContextMenu].
class LumenContextMenuItem {
  const LumenContextMenuItem({
    required this.label,
    this.leading,
    this.trailing,
    this.enabled = true,
    this.destructive = false,
    this.onSelected,
  });

  final Widget label;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;
  final bool destructive;
  final VoidCallback? onSelected;
}

/// A pointer-, touch-, and keyboard-accessible context menu.
///
/// The menu is anchored to its trigger; applications should use it for
/// contextual actions rather than relying on an absolute pointer coordinate.
class LumenContextMenu extends StatelessWidget {
  const LumenContextMenu({
    required this.child,
    required this.items,
    this.width = 220,
    this.semanticLabel = 'Context menu',
    super.key,
  }) : assert(width > 0);

  final Widget child;
  final List<LumenContextMenuItem> items;
  final double width;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return LumenMenuAnchor(
      width: width,
      builder: (context, isOpen, toggle) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onSecondaryTap: toggle,
        onLongPress: toggle,
        child: Semantics(
          button: true,
          expanded: isOpen,
          label: semanticLabel,
          child: child,
        ),
      ),
      menuBuilder: (context, close) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < items.length; index++)
            LumenMenuItem(
              index: index,
              enabled: items[index].enabled && items[index].onSelected != null,
              onPressed: () {
                items[index].onSelected?.call();
                close();
              },
              child: Row(
                children: [
                  if (items[index].leading != null) ...[
                    IconTheme(
                      data: IconThemeData(
                        color: items[index].destructive
                            ? theme.colors.destructive
                            : theme.colors.mutedForeground,
                        size: 18,
                      ),
                      child: items[index].leading!,
                    ),
                    SizedBox(width: theme.spacing.sm),
                  ],
                  Expanded(
                    child: DefaultTextStyle(
                      style: theme.typography.body.copyWith(
                        color: !items[index].enabled
                            ? theme.colors.mutedForeground
                            : items[index].destructive
                                ? theme.colors.destructive
                                : theme.colors.foreground,
                      ),
                      child: items[index].label,
                    ),
                  ),
                  if (items[index].trailing != null) ...[
                    SizedBox(width: theme.spacing.sm),
                    items[index].trailing!,
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
