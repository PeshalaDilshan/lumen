import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// A single destination in a [LumenBreadcrumb] hierarchy.
class LumenBreadcrumbItem {
  const LumenBreadcrumbItem({
    required this.label,
    this.onPressed,
    this.current = false,
  }) : assert(!current || onPressed == null);

  final Widget label;
  final VoidCallback? onPressed;
  final bool current;
}

/// A horizontally scrollable navigation hierarchy.
class LumenBreadcrumb extends StatelessWidget {
  const LumenBreadcrumb({
    required this.items,
    this.separator,
    this.semanticLabel = 'Breadcrumb',
    super.key,
  }) : assert(items.length > 0);

  final List<LumenBreadcrumbItem> items;
  final Widget? separator;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final children = <Widget>[];

    for (var index = 0; index < items.length; index++) {
      if (index > 0) {
        children.add(
          Padding(
            padding: EdgeInsets.symmetric(horizontal: theme.spacing.xs),
            child: ExcludeSemantics(
              child: separator ??
                  Text(
                    Directionality.of(context) == TextDirection.rtl
                        ? '‹'
                        : '›',
                    style: theme.typography.label.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
            ),
          ),
        );
      }
      children.add(_BreadcrumbEntry(item: items[index]));
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }
}

class _BreadcrumbEntry extends StatefulWidget {
  const _BreadcrumbEntry({required this.item});

  final LumenBreadcrumbItem item;

  @override
  State<_BreadcrumbEntry> createState() => _BreadcrumbEntryState();
}

class _BreadcrumbEntryState extends State<_BreadcrumbEntry> {
  bool _focused = false;
  bool _hovered = false;

  bool get _interactive =>
      !widget.item.current && widget.item.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);

    return Semantics(
      link: _interactive,
      enabled: _interactive ? true : null,
      selected: widget.item.current,
      onTap: _interactive ? widget.item.onPressed : null,
      child: ExcludeSemantics(
        child: FocusableActionDetector(
          enabled: _interactive,
          onShowFocusHighlight: (value) {
            if (_focused != value) setState(() => _focused = value);
          },
          onShowHoverHighlight: (value) {
            if (_hovered != value) setState(() => _hovered = value);
          },
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (intent) {
                if (_interactive) widget.item.onPressed?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _interactive ? widget.item.onPressed : null,
            child: MouseRegion(
              cursor: _interactive
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              child: AnimatedContainer(
                duration: theme.effectiveMotionDuration,
                constraints: const BoxConstraints(minHeight: 44),
                padding: EdgeInsets.symmetric(horizontal: theme.spacing.xs),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _focused || _hovered
                      ? theme.colors.accent
                      : const Color(0x00000000),
                  borderRadius: BorderRadius.circular(theme.radius.sm),
                  border: _focused
                      ? Border.all(color: theme.colors.focus, width: 1.5)
                      : null,
                ),
                child: DefaultTextStyle(
                  style: theme.typography.label.copyWith(
                    color: widget.item.current
                        ? theme.colors.foreground
                        : theme.colors.mutedForeground,
                    fontWeight: widget.item.current
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                  child: widget.item.label,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
