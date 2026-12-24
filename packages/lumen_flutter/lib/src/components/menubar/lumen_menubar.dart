import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_overlay_surface.dart';
import '../../foundation/lumen_theme.dart';
import '../../foundation/lumen_theme_data.dart';
import '../selection/lumen_menu_item.dart';

/// An action displayed inside a [LumenMenubarMenu].
class LumenMenubarItem {
  const LumenMenubarItem({
    required this.label,
    this.onSelected,
    this.leading,
    this.trailing,
    this.shortcut,
    this.enabled = true,
    this.destructive = false,
  });

  final Widget label;
  final VoidCallback? onSelected;
  final Widget? leading;
  final Widget? trailing;
  final Widget? shortcut;
  final bool enabled;
  final bool destructive;

  bool get isEnabled => enabled && onSelected != null;
}

/// A top-level menu in a [LumenMenubar].
class LumenMenubarMenu {
  const LumenMenubarMenu({
    required this.label,
    required this.items,
    this.enabled = true,
  });

  final Widget label;
  final List<LumenMenubarItem> items;
  final bool enabled;

  bool get canOpen => enabled && items.any((item) => item.isEnabled);
}

/// A horizontal application menu bar with keyboard-operable dropdowns.
///
/// The menubar owns only its open-menu state. Applications retain ownership of
/// commands, navigation, and any state changed by [LumenMenubarItem.onSelected].
class LumenMenubar extends StatefulWidget {
  const LumenMenubar({
    required this.menus,
    this.semanticLabel = 'Application menu',
    this.menuWidth = 240,
    this.itemPadding,
    super.key,
  }) : assert(menuWidth > 0);

  final List<LumenMenubarMenu> menus;
  final String semanticLabel;
  final double menuWidth;
  final EdgeInsetsGeometry? itemPadding;

  @override
  State<LumenMenubar> createState() => _LumenMenubarState();
}

class _LumenMenubarState extends State<LumenMenubar> {
  final List<FocusNode> _triggerFocusNodes = [];
  int? _activeIndex;
  bool _restoreFocusOnClose = false;

  @override
  void initState() {
    super.initState();
    _syncFocusNodes();
  }

  @override
  void didUpdateWidget(covariant LumenMenubar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncFocusNodes();
    if (_activeIndex != null &&
        (_activeIndex! >= widget.menus.length ||
            !widget.menus[_activeIndex!].canOpen)) {
      _close(restoreFocus: false);
    }
  }

  void _syncFocusNodes() {
    while (_triggerFocusNodes.length > widget.menus.length) {
      _triggerFocusNodes.removeLast().dispose();
    }
    while (_triggerFocusNodes.length < widget.menus.length) {
      _triggerFocusNodes.add(FocusNode(debugLabel: 'Lumen menubar trigger'));
    }
  }

  int _nextEnabledIndex(int from, int direction) {
    if (widget.menus.isEmpty) return from;
    var index = from;
    for (var attempt = 0; attempt < widget.menus.length; attempt++) {
      index = (index + direction + widget.menus.length) % widget.menus.length;
      if (widget.menus[index].canOpen) return index;
    }
    return from;
  }

  void _focusMenu(int index) {
    final next = _nextEnabledIndex(index, 1);
    _triggerFocusNodes[next].requestFocus();
    if (_activeIndex != null && widget.menus[next].canOpen) {
      _open(next);
    }
  }

  KeyEventResult _handleTriggerKey(int index, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight:
        _focusMenu(index);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowLeft:
        final previous = _nextEnabledIndex(index, -1);
        _triggerFocusNodes[previous].requestFocus();
        if (_activeIndex != null && widget.menus[previous].canOpen) {
          _open(previous);
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowDown:
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.space:
        if (widget.menus[index].canOpen) _open(index);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        if (_activeIndex == index) {
          _close();
          return KeyEventResult.handled;
        }
    }
    return KeyEventResult.ignored;
  }

  void _open(int index) {
    if (!widget.menus[index].canOpen) return;
    setState(() {
      _activeIndex = index;
      _restoreFocusOnClose = false;
    });
  }

  void _toggle(int index) {
    if (_activeIndex == index) {
      _close();
    } else {
      _open(index);
    }
  }

  void _close({bool restoreFocus = true}) {
    if (_activeIndex == null) return;
    final previous = _activeIndex!;
    setState(() {
      _activeIndex = null;
      _restoreFocusOnClose = restoreFocus;
    });
    if (restoreFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && previous < _triggerFocusNodes.length) {
          _triggerFocusNodes[previous].requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    for (final node in _triggerFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < widget.menus.length; index++)
              _LumenMenubarEntry(
                key: ValueKey(index),
                menu: widget.menus[index],
                focusNode: _triggerFocusNodes[index],
                isOpen: _activeIndex == index,
                menuWidth: widget.menuWidth,
                itemPadding: widget.itemPadding,
                restoreFocusOnClose: _restoreFocusOnClose,
                onKeyEvent: (event) => _handleTriggerKey(index, event),
                onPressed: () => _toggle(index),
                onHover: () {
                  if (_activeIndex != null && widget.menus[index].canOpen) {
                    _open(index);
                  }
                },
                onClose: ({bool restoreFocus = true}) =>
                    _close(restoreFocus: restoreFocus),
              ),
          ],
        ),
      ),
    );
  }
}

class _LumenMenubarEntry extends StatefulWidget {
  const _LumenMenubarEntry({
    required this.menu,
    required this.focusNode,
    required this.isOpen,
    required this.menuWidth,
    required this.restoreFocusOnClose,
    required this.onKeyEvent,
    required this.onPressed,
    required this.onHover,
    required this.onClose,
    this.itemPadding,
    super.key,
  });

  final LumenMenubarMenu menu;
  final FocusNode focusNode;
  final bool isOpen;
  final double menuWidth;
  final EdgeInsetsGeometry? itemPadding;
  final bool restoreFocusOnClose;
  final KeyEventResult Function(KeyEvent event) onKeyEvent;
  final VoidCallback onPressed;
  final VoidCallback onHover;
  final void Function({bool restoreFocus}) onClose;

  @override
  State<_LumenMenubarEntry> createState() => _LumenMenubarEntryState();
}

class _LumenMenubarEntryState extends State<_LumenMenubarEntry> {
  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  final GlobalKey _targetKey = GlobalKey();
  final FocusScopeNode _menuFocusScope = FocusScopeNode(
    debugLabel: 'Lumen menubar menu',
  );
  bool _hovered = false;
  bool _focused = false;
  bool _alignRight = false;
  bool _openAbove = false;
  double _width = 240;
  double _maxHeight = 280;

  @override
  void didUpdateWidget(covariant _LumenMenubarEntry oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOpen != widget.isOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.isOpen) {
          _portal.show();
          _schedulePlacement();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && widget.isOpen) _menuFocusScope.requestFocus();
          });
        } else {
          _portal.hide();
          if (widget.restoreFocusOnClose) {
            widget.focusNode.requestFocus();
          }
        }
      });
    }
    if (oldWidget.menuWidth != widget.menuWidth) _schedulePlacement();
  }

  void _schedulePlacement() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.isOpen) _measurePlacement();
    });
  }

  void _measurePlacement() {
    final object = _targetKey.currentContext?.findRenderObject();
    if (object is! RenderBox || !object.hasSize) return;
    final media = MediaQuery.of(context);
    final origin = object.localToGlobal(Offset.zero);
    final size = object.size;
    final safeTop = media.padding.top + 8;
    final safeBottom =
        media.size.height -
        (media.viewInsets.bottom > media.padding.bottom
            ? media.viewInsets.bottom
            : media.padding.bottom) -
        8;
    final safeRight = media.size.width - media.padding.right - 8;
    final maxWidth = (media.size.width - media.padding.horizontal - 16)
        .clamp(1.0, double.infinity)
        .toDouble();
    final nextWidth = widget.menuWidth.clamp(1.0, maxWidth).toDouble();
    final nextAlignRight = origin.dx + nextWidth > safeRight;
    final below = (safeBottom - origin.dy - size.height - 4)
        .clamp(0.0, double.infinity)
        .toDouble();
    final above = (origin.dy - safeTop - 4)
        .clamp(0.0, double.infinity)
        .toDouble();
    final nextOpenAbove = below < 200 && above > below;
    final nextMaxHeight = (nextOpenAbove ? above : below)
        .clamp(1.0, 360.0)
        .toDouble();
    if (_width == nextWidth &&
        _alignRight == nextAlignRight &&
        _openAbove == nextOpenAbove &&
        _maxHeight == nextMaxHeight) {
      return;
    }
    setState(() {
      _width = nextWidth;
      _alignRight = nextAlignRight;
      _openAbove = nextOpenAbove;
      _maxHeight = nextMaxHeight;
    });
  }

  @override
  void dispose() {
    _menuFocusScope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final foreground = widget.menu.enabled
        ? theme.colors.foreground
        : theme.colors.mutedForeground;
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => widget.onClose(restoreFocus: false),
              child: const SizedBox.expand(),
            ),
          ),
          CompositedTransformFollower(
            link: _link,
            showWhenUnlinked: false,
            targetAnchor: Alignment(_alignRight ? 1 : -1, _openAbove ? -1 : 1),
            followerAnchor: Alignment(
              _alignRight ? 1 : -1,
              _openAbove ? 1 : -1,
            ),
            offset: Offset(0, _openAbove ? -4 : 4),
            child: FocusScope(
              node: _menuFocusScope,
              child: LumenOverlaySurface(
                width: _width,
                maxHeight: _maxHeight,
                borderRadius: BorderRadius.circular(theme.radius.md),
                child: _buildMenuItems(theme),
              ),
            ),
          ),
        ],
      ),
      child: CompositedTransformTarget(
        key: _targetKey,
        link: _link,
        child: MouseRegion(
          onEnter: (_) {
            setState(() => _hovered = true);
            widget.onHover();
          },
          onExit: (_) => setState(() => _hovered = false),
          child: Focus(
            focusNode: widget.focusNode,
            canRequestFocus: widget.menu.canOpen,
            onKeyEvent: (node, event) => widget.onKeyEvent(event),
            onFocusChange: (value) => setState(() => _focused = value),
            child: Semantics(
              button: true,
              enabled: widget.menu.canOpen,
              expanded: widget.isOpen,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.menu.canOpen ? widget.onPressed : null,
                child: AnimatedContainer(
                  duration: theme.effectiveMotionDuration,
                  curve: theme.motion.standard,
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: EdgeInsets.symmetric(
                    horizontal: theme.spacing.md,
                    vertical: theme.spacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: widget.isOpen || _hovered || _focused
                        ? theme.colors.accent
                        : const Color(0x00000000),
                    borderRadius: BorderRadius.circular(theme.radius.md),
                    border: _focused
                        ? Border.all(color: theme.colors.focus, width: 1.5)
                        : null,
                  ),
                  child: DefaultTextStyle(
                    style: theme.typography.label.copyWith(color: foreground),
                    child: widget.menu.label,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItems(LumenThemeData theme) {
    final firstEnabled = widget.menu.items.indexWhere((item) => item.isEnabled);
    return Padding(
      padding: widget.itemPadding ?? EdgeInsets.all(theme.spacing.xs),
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < widget.menu.items.length; index++)
                LumenMenuItem(
                  index: index,
                  autofocus: index == firstEnabled,
                  enabled: widget.menu.items[index].isEnabled,
                  onPressed: () {
                    widget.menu.items[index].onSelected?.call();
                    widget.onClose();
                  },
                  child: _buildItemContent(theme, widget.menu.items[index]),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemContent(LumenThemeData theme, LumenMenubarItem item) {
    final color = !item.isEnabled
        ? theme.colors.mutedForeground
        : item.destructive
        ? theme.colors.destructive
        : theme.colors.foreground;
    return Row(
      children: [
        if (item.leading != null) ...[
          IconTheme(
            data: IconThemeData(color: color, size: 18),
            child: item.leading!,
          ),
          SizedBox(width: theme.spacing.sm),
        ],
        Expanded(
          child: DefaultTextStyle(
            style: theme.typography.body.copyWith(color: color),
            child: item.label,
          ),
        ),
        if (item.shortcut != null) ...[
          SizedBox(width: theme.spacing.md),
          item.shortcut!,
        ],
        if (item.trailing != null) ...[
          SizedBox(width: theme.spacing.sm),
          item.trailing!,
        ],
      ],
    );
  }
}
