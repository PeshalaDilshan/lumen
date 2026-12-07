import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../selection/lumen_menu_anchor.dart';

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
    super.key,
  });

  final List<LumenDropdownMenuItem<T>> items;
  final ValueChanged<T>? onSelected;
  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return LumenMenuAnchor(
      width: width,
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
            for (final item in items)
              _DropdownMenuTile<T>(
                item: item,
                onTap: item.enabled && onSelected != null
                    ? () {
                        onSelected!(item.value);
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

class _DropdownMenuTile<T> extends StatefulWidget {
  const _DropdownMenuTile({required this.item, required this.onTap});

  final LumenDropdownMenuItem<T> item;
  final VoidCallback? onTap;

  @override
  State<_DropdownMenuTile<T>> createState() => _DropdownMenuTileState<T>();
}

class _DropdownMenuTileState<T> extends State<_DropdownMenuTile<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.sm,
            vertical: theme.spacing.xs,
          ),
          decoration: BoxDecoration(
            color: _hovered ? theme.colors.accent : const Color(0x00000000),
            borderRadius: BorderRadius.circular(theme.radius.sm),
          ),
          child: Row(
            children: [
              if (widget.item.leading != null) ...[
                widget.item.leading!,
                SizedBox(width: theme.spacing.sm),
              ],
              Expanded(
                child: Text(
                  widget.item.label,
                  style: theme.typography.body.copyWith(
                    color: !widget.item.enabled
                        ? theme.colors.mutedForeground
                        : widget.item.destructive
                            ? theme.colors.destructive
                            : theme.colors.foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
