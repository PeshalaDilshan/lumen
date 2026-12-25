import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// Immutable node data for [LumenTreeView].
class LumenTreeNode<T> {
  const LumenTreeNode({
    required this.id,
    required this.label,
    this.value,
    this.children = const [],
    this.initiallyExpanded = false,
    this.enabled = true,
  });

  final String id;
  final Widget label;
  final T? value;
  final List<LumenTreeNode<T>> children;
  final bool initiallyExpanded;
  final bool enabled;
}

/// A keyboard-navigable hierarchical selection surface.
class LumenTreeView<T> extends StatefulWidget {
  const LumenTreeView({
    required this.nodes,
    this.selectedValue,
    this.onSelected,
    this.indent = 20,
    this.semanticLabel = 'Tree',
    super.key,
  }) : assert(indent >= 0);

  final List<LumenTreeNode<T>> nodes;
  final T? selectedValue;
  final ValueChanged<T>? onSelected;
  final double indent;
  final String semanticLabel;

  @override
  State<LumenTreeView<T>> createState() => _LumenTreeViewState<T>();
}

class _LumenTreeViewState<T> extends State<LumenTreeView<T>> {
  final Set<String> _expanded = <String>{};

  @override
  void initState() {
    super.initState();
    _expanded.addAll(_initialExpanded(widget.nodes));
  }

  Set<String> _initialExpanded(List<LumenTreeNode<T>> nodes) {
    final result = <String>{};
    void visit(List<LumenTreeNode<T>> items) {
      for (final node in items) {
        if (node.initiallyExpanded) result.add(node.id);
        visit(node.children);
      }
    }

    visit(nodes);
    return result;
  }

  void _toggle(String id) {
    setState(() {
      if (!_expanded.add(id)) _expanded.remove(id);
    });
  }

  List<Widget> _buildNodes(List<LumenTreeNode<T>> nodes, int depth) {
    final result = <Widget>[];
    for (final node in nodes) {
      final hasChildren = node.children.isNotEmpty;
      final expanded = _expanded.contains(node.id);
      result.add(
        _TreeRow<T>(
          node: node,
          depth: depth,
          indent: widget.indent,
          selected: node.value != null && node.value == widget.selectedValue,
          expanded: expanded,
          onToggle: hasChildren ? () => _toggle(node.id) : null,
          onSelected: node.enabled && node.value != null
              ? () => widget.onSelected?.call(node.value as T)
              : null,
        ),
      );
      if (hasChildren && expanded) {
        result.addAll(_buildNodes(node.children, depth + 1));
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _buildNodes(widget.nodes, 0),
      ),
    );
  }
}

class _TreeRow<T> extends StatefulWidget {
  const _TreeRow({
    required this.node,
    required this.depth,
    required this.indent,
    required this.selected,
    required this.expanded,
    required this.onToggle,
    required this.onSelected,
  });

  final LumenTreeNode<T> node;
  final int depth;
  final double indent;
  final bool selected;
  final bool expanded;
  final VoidCallback? onToggle;
  final VoidCallback? onSelected;

  @override
  State<_TreeRow<T>> createState() => _TreeRowState<T>();
}

class _TreeRowState<T> extends State<_TreeRow<T>> {
  bool _focused = false;

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || !widget.node.enabled) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      widget.onSelected?.call();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight &&
        widget.onToggle != null &&
        !widget.expanded) {
      widget.onToggle!();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft &&
        widget.onToggle != null &&
        widget.expanded) {
      widget.onToggle!();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Semantics(
      button: widget.onSelected != null,
      enabled: widget.node.enabled,
      selected: widget.selected,
      expanded: widget.onToggle != null ? widget.expanded : null,
      child: Focus(
        canRequestFocus: widget.node.enabled,
        skipTraversal: !widget.node.enabled,
        onKeyEvent: _handleKey,
        child: FocusableActionDetector(
          enabled: widget.node.enabled,
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.node.enabled ? widget.onSelected : null,
            onDoubleTap: widget.onToggle,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: EdgeInsetsDirectional.only(
                start: widget.depth * widget.indent + theme.spacing.sm,
                end: theme.spacing.sm,
              ),
              decoration: BoxDecoration(
                color: widget.selected
                    ? theme.colors.accent
                    : const Color(0x00000000),
                border: _focused
                    ? Border.all(color: theme.colors.focus, width: 1.5)
                    : null,
                borderRadius: BorderRadius.circular(theme.radius.sm),
              ),
              alignment: AlignmentDirectional.centerStart,
              child: DefaultTextStyle(
                style: theme.typography.body.copyWith(
                  color: widget.node.enabled
                      ? theme.colors.foreground
                      : theme.colors.mutedForeground,
                ),
                child: widget.node.label,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
