import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../../materials/lumen_material_definition.dart';
import '../../rendering/lumen_surface.dart';

/// A destination in a [LumenNavigationMenu].
class LumenNavigationMenuItem {
  const LumenNavigationMenuItem({
    required this.label,
    this.leading,
    this.trailing,
    this.selected = false,
    this.enabled = true,
    this.onPressed,
  });

  final Widget label;
  final Widget? leading;
  final Widget? trailing;
  final bool selected;
  final bool enabled;
  final VoidCallback? onPressed;
}

/// A responsive, composable row or column of navigation destinations.
class LumenNavigationMenu extends StatelessWidget {
  const LumenNavigationMenu({
    required this.items,
    this.axis = Axis.horizontal,
    this.semanticLabel = 'Navigation',
    this.itemPadding,
    this.material,
    super.key,
  });

  final List<LumenNavigationMenuItem> items;
  final Axis axis;
  final String semanticLabel;
  final EdgeInsetsGeometry? itemPadding;

  /// Optional material for the navigation menu's shared background.
  final LumenMaterialDefinition? material;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final children = <Widget>[];
    for (final item in items) {
      children.add(
        _NavigationMenuEntry(
          item: item,
          padding:
              itemPadding ??
              EdgeInsets.symmetric(
                horizontal: theme.spacing.md,
                vertical: theme.spacing.sm,
              ),
        ),
      );
    }
    Widget navigation = Flex(
      direction: axis,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: children,
    );
    final effectiveMaterial = material ?? theme.surfaceMaterial;
    if (effectiveMaterial != null) {
      navigation = LumenSurface(
        material: effectiveMaterial.copyWith(
          borderRadius:
              effectiveMaterial.borderRadius ??
              BorderRadius.circular(theme.radius.lg),
          color: effectiveMaterial.color ?? theme.colors.surface,
          border:
              effectiveMaterial.border ??
              Border.all(color: theme.colors.border),
        ),
        child: navigation,
      );
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: navigation,
    );
  }
}

class _NavigationMenuEntry extends StatefulWidget {
  const _NavigationMenuEntry({required this.item, required this.padding});

  final LumenNavigationMenuItem item;
  final EdgeInsetsGeometry padding;

  @override
  State<_NavigationMenuEntry> createState() => _NavigationMenuEntryState();
}

class _NavigationMenuEntryState extends State<_NavigationMenuEntry> {
  bool _focused = false;
  bool _hovered = false;

  bool get _interactive => widget.item.enabled && widget.item.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final selected = widget.item.selected;
    final highlighted = selected || _focused || _hovered;
    final foreground = !widget.item.enabled
        ? theme.colors.mutedForeground
        : selected
        ? theme.colors.primary
        : theme.colors.foreground;
    return Semantics(
      link: true,
      enabled: _interactive,
      selected: selected,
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
                padding: widget.padding,
                constraints: const BoxConstraints(minHeight: 44),
                decoration: BoxDecoration(
                  color: highlighted
                      ? theme.colors.accent
                      : const Color(0x00000000),
                  borderRadius: BorderRadius.circular(theme.radius.md),
                  border: _focused
                      ? Border.all(color: theme.colors.focus, width: 1.5)
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.item.leading != null) ...[
                      IconTheme(
                        data: IconThemeData(color: foreground),
                        child: widget.item.leading!,
                      ),
                      SizedBox(width: theme.spacing.sm),
                    ],
                    DefaultTextStyle(
                      style: theme.typography.label.copyWith(color: foreground),
                      child: widget.item.label,
                    ),
                    if (widget.item.trailing != null) ...[
                      SizedBox(width: theme.spacing.sm),
                      widget.item.trailing!,
                    ],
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
