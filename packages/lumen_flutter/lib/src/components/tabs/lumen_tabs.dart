import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_control_focus.dart';
import '../../foundation/lumen_theme.dart';

/// A single tab and its associated page content.
class LumenTabItem {
  const LumenTabItem({
    required this.label,
    required this.content,
    this.icon,
    this.enabled = true,
  });

  final Widget label;
  final Widget content;
  final Widget? icon;
  final bool enabled;
}

/// A keyboard-accessible tab bar with an associated content panel.
class LumenTabs extends StatefulWidget {
  const LumenTabs({
    required this.tabs,
    this.initialIndex = 0,
    this.selectedIndex,
    this.onChanged,
    this.isScrollable = false,
    this.contentPadding,
    super.key,
  }) : assert(tabs.length > 0);

  final List<LumenTabItem> tabs;
  final int initialIndex;
  final int? selectedIndex;
  final ValueChanged<int>? onChanged;
  final bool isScrollable;
  final EdgeInsetsGeometry? contentPadding;

  @override
  State<LumenTabs> createState() => _LumenTabsState();
}

class _LumenTabsState extends State<LumenTabs> {
  late int _selectedIndex;
  late List<FocusNode> _tabFocusNodes;

  int get _activeIndex {
    final requested = widget.selectedIndex ?? _selectedIndex;
    if (requested >= 0 &&
        requested < widget.tabs.length &&
        widget.tabs[requested].enabled) {
      return requested;
    }
    final firstEnabled = widget.tabs.indexWhere((tab) => tab.enabled);
    return firstEnabled < 0 ? 0 : firstEnabled;
  }

  @override
  void initState() {
    super.initState();
    _selectedIndex = _validIndex(widget.initialIndex);
    _tabFocusNodes = List.generate(widget.tabs.length, (_) => FocusNode());
  }

  @override
  void didUpdateWidget(covariant LumenTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    _selectedIndex = _validIndex(_selectedIndex);
    if (oldWidget.tabs.length != widget.tabs.length) {
      final previous = _tabFocusNodes;
      _tabFocusNodes = List.generate(widget.tabs.length, (index) {
        return index < previous.length ? previous[index] : FocusNode();
      });
      for (var index = widget.tabs.length; index < previous.length; index++) {
        previous[index].dispose();
      }
    }
  }

  @override
  void dispose() {
    for (final node in _tabFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  int _validIndex(int requested) {
    if (requested >= 0 &&
        requested < widget.tabs.length &&
        widget.tabs[requested].enabled) {
      return requested;
    }
    final firstEnabled = widget.tabs.indexWhere((tab) => tab.enabled);
    return firstEnabled < 0 ? 0 : firstEnabled;
  }

  void _select(int index) {
    if (index < 0 ||
        index >= widget.tabs.length ||
        !widget.tabs[index].enabled ||
        index == _activeIndex) {
      return;
    }
    if (widget.selectedIndex == null) {
      setState(() => _selectedIndex = index);
    }
    widget.onChanged?.call(index);
  }

  void _focusAndSelect(int index) {
    if (index < 0 ||
        index >= widget.tabs.length ||
        !widget.tabs[index].enabled) {
      return;
    }
    _select(index);
    _tabFocusNodes[index].requestFocus();
  }

  void _move(int from, int direction) {
    for (var offset = 1; offset <= widget.tabs.length; offset++) {
      final candidate =
          (from + direction * offset + widget.tabs.length) % widget.tabs.length;
      if (widget.tabs[candidate].enabled) {
        _focusAndSelect(candidate);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final selected = _activeIndex;
    final tabBar = Row(
      mainAxisSize: widget.isScrollable ? MainAxisSize.min : MainAxisSize.max,
      children: [
        for (var index = 0; index < widget.tabs.length; index++)
          _LumenTabButton(
            item: widget.tabs[index],
            focusNode: _tabFocusNodes[index],
            selected: selected == index,
            expand: !widget.isScrollable,
            onPressed: () => _select(index),
            onKey: (key) {
              if (key == LogicalKeyboardKey.arrowRight) {
                _move(index, 1);
                return KeyEventResult.handled;
              }
              if (key == LogicalKeyboardKey.arrowLeft) {
                _move(index, -1);
                return KeyEventResult.handled;
              }
              if (key == LogicalKeyboardKey.home) {
                _focusAndSelect(widget.tabs.indexWhere((tab) => tab.enabled));
                return KeyEventResult.handled;
              }
              if (key == LogicalKeyboardKey.end) {
                _focusAndSelect(
                  widget.tabs.lastIndexWhere((tab) => tab.enabled),
                );
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: theme.colors.border)),
          ),
          child: widget.isScrollable
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: tabBar,
                )
              : tabBar,
        ),
        Padding(
          padding:
              widget.contentPadding ?? EdgeInsets.only(top: theme.spacing.md),
          child: IndexedStack(
            index: selected,
            children: [
              for (var index = 0; index < widget.tabs.length; index++)
                TickerMode(
                  enabled: selected == index,
                  child: Offstage(
                    offstage: selected != index,
                    child: widget.tabs[index].content,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LumenTabButton extends StatefulWidget {
  const _LumenTabButton({
    required this.item,
    required this.focusNode,
    required this.selected,
    required this.expand,
    required this.onPressed,
    required this.onKey,
  });

  final LumenTabItem item;
  final FocusNode focusNode;
  final bool selected;
  final bool expand;
  final VoidCallback onPressed;
  final KeyEventResult Function(LogicalKeyboardKey key) onKey;

  @override
  State<_LumenTabButton> createState() => _LumenTabButtonState();
}

class _LumenTabButtonState extends State<_LumenTabButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final enabled = widget.item.enabled;
    final foreground = !enabled
        ? theme.colors.mutedForeground
        : widget.selected
            ? theme.colors.primary
            : theme.colors.mutedForeground;

    return Flexible(
      flex: widget.expand ? 1 : 0,
      fit: widget.expand ? FlexFit.tight : FlexFit.loose,
      child: LumenControlFocus(
        focusNode: widget.focusNode,
        enabled: enabled,
        onActivate: widget.onPressed,
        borderRadius: theme.radius.sm,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent) return widget.onKey(event.logicalKey);
          return KeyEventResult.ignored;
        },
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? widget.onPressed : null,
            child: Semantics(
              button: true,
              selected: widget.selected,
              enabled: enabled,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: theme.spacing.md,
                  vertical: theme.spacing.sm,
                ),
                decoration: BoxDecoration(
                  color: _hovered && enabled && !widget.selected
                      ? theme.colors.accent
                      : const Color(0x00000000),
                  border: Border(
                    bottom: BorderSide(
                      color: widget.selected
                          ? theme.colors.primary
                          : const Color(0x00000000),
                      width: 2,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.item.icon != null) ...[
                      IconTheme(
                        data: IconThemeData(color: foreground, size: 18),
                        child: widget.item.icon!,
                      ),
                      SizedBox(width: theme.spacing.xs),
                    ],
                    Flexible(
                      flex: 0,
                      fit: FlexFit.loose,
                      child: DefaultTextStyle(
                        style: theme.typography.label.copyWith(
                          color: foreground,
                        ),
                        child: widget.item.label,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
