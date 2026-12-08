import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// An item displayed inside a [LumenAccordion].
class LumenAccordionItem {
  const LumenAccordionItem({
    required this.title,
    required this.content,
    this.subtitle,
    this.initiallyExpanded = false,
    this.enabled = true,
  });

  final Widget title;
  final Widget content;
  final Widget? subtitle;
  final bool initiallyExpanded;
  final bool enabled;
}

/// A list of expandable sections.
class LumenAccordion extends StatefulWidget {
  const LumenAccordion({
    required this.items,
    this.allowMultiple = false,
    this.expandedIndexes,
    this.onChanged,
    this.showDividers = true,
    super.key,
  });

  final List<LumenAccordionItem> items;
  final bool allowMultiple;
  final Set<int>? expandedIndexes;
  final ValueChanged<Set<int>>? onChanged;
  final bool showDividers;

  @override
  State<LumenAccordion> createState() => _LumenAccordionState();
}

class _LumenAccordionState extends State<LumenAccordion> {
  late Set<int> _expanded;

  Set<int> get _activeExpanded => widget.expandedIndexes ?? _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = {
      for (var i = 0; i < widget.items.length; i++)
        if (widget.items[i].initiallyExpanded) i,
    };
    if (!widget.allowMultiple && _expanded.length > 1) {
      _expanded = {_expanded.first};
    }
  }

  @override
  void didUpdateWidget(covariant LumenAccordion oldWidget) {
    super.didUpdateWidget(oldWidget);
    _expanded.removeWhere((index) => index >= widget.items.length);
    if (!widget.allowMultiple && _expanded.length > 1) {
      _expanded = {_expanded.first};
    }
  }

  void _toggle(int index) {
    if (!widget.items[index].enabled) return;
    final next = Set<int>.from(_activeExpanded);
    if (next.contains(index)) {
      next.remove(index);
    } else {
      if (!widget.allowMultiple) next.clear();
      next.add(index);
    }
    if (widget.expandedIndexes == null) {
      setState(() => _expanded = next);
    }
    widget.onChanged?.call(Set.unmodifiable(next));
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final expanded = _activeExpanded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < widget.items.length; index++) ...[
          if (index > 0 && widget.showDividers)
            Container(height: 1, color: theme.colors.border),
          _LumenAccordionTile(
            item: widget.items[index],
            expanded: expanded.contains(index),
            onTap: () => _toggle(index),
          ),
        ],
      ],
    );
  }
}

class _LumenAccordionTile extends StatelessWidget {
  const _LumenAccordionTile({
    required this.item,
    required this.expanded,
    required this.onTap,
  });

  final LumenAccordionItem item;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final enabled = item.enabled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Focus(
          canRequestFocus: enabled,
          onKeyEvent: (node, event) {
            if (enabled &&
                event is KeyDownEvent &&
                (event.logicalKey == LogicalKeyboardKey.enter ||
                    event.logicalKey == LogicalKeyboardKey.space)) {
              onTap();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: Semantics(
            button: true,
            expanded: expanded,
            enabled: enabled,
            onTap: enabled ? onTap : null,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: enabled ? onTap : null,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: theme.spacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DefaultTextStyle(
                            style: theme.typography.label.copyWith(
                              color: enabled
                                  ? theme.colors.foreground
                                  : theme.colors.mutedForeground,
                            ),
                            child: item.title,
                          ),
                          if (item.subtitle != null) ...[
                            SizedBox(height: theme.spacing.xs),
                            DefaultTextStyle(
                              style: theme.typography.body.copyWith(
                                color: theme.colors.mutedForeground,
                              ),
                              child: item.subtitle!,
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: theme.spacing.sm),
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: theme.effectiveMotionDuration,
                      child: Text(
                        '⌄',
                        style: theme.typography.title.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: theme.effectiveMotionDuration,
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: expanded
              ? Padding(
                  padding: EdgeInsets.only(
                    bottom: theme.spacing.md,
                    right: theme.spacing.xl,
                  ),
                  child: DefaultTextStyle(
                    style: theme.typography.body.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                    child: item.content,
                  ),
                )
              : const SizedBox(width: double.infinity, height: 0),
        ),
      ],
    );
  }
}
