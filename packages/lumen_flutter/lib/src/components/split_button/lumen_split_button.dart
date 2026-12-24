import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../button/lumen_button.dart';
import '../dropdown_menu/lumen_dropdown_menu.dart';

/// A primary action with a separate menu of related actions.
///
/// The primary callback and menu selection remain application-owned. The
/// control composes the existing button and anchored dropdown primitives so
/// keyboard navigation, focus, dismissal, and viewport collision behavior stay
/// consistent with the rest of the library.
class LumenSplitButton<T> extends StatelessWidget {
  const LumenSplitButton({
    required this.primaryChild,
    required this.onPrimaryPressed,
    required this.items,
    required this.onSelected,
    this.variant = LumenButtonVariant.primary,
    this.size = LumenButtonSize.medium,
    this.moreLabel = 'More actions',
    this.menuWidth = 220,
    super.key,
  });

  final Widget primaryChild;
  final VoidCallback? onPrimaryPressed;
  final List<LumenDropdownMenuItem<T>> items;
  final ValueChanged<T>? onSelected;
  final LumenButtonVariant variant;
  final LumenButtonSize size;
  final String moreLabel;
  final double menuWidth;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LumenButton(
          onPressed: onPrimaryPressed,
          variant: variant,
          size: size,
          child: primaryChild,
        ),
        SizedBox(width: theme.spacing.xxs),
        LumenDropdownMenu<T>(
          items: items,
          onSelected: onSelected,
          width: menuWidth,
          semanticLabel: moreLabel,
          child: Semantics(
            excludeSemantics: true,
            child: _SplitMenuTrigger(size: size, variant: variant),
          ),
        ),
      ],
    );
  }
}

class _SplitMenuTrigger extends StatelessWidget {
  const _SplitMenuTrigger({required this.size, required this.variant});

  final LumenButtonSize size;
  final LumenButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final foreground = switch (variant) {
      LumenButtonVariant.primary => theme.colors.primaryForeground,
      LumenButtonVariant.secondary => theme.colors.secondaryForeground,
      LumenButtonVariant.destructive => theme.colors.destructive,
      LumenButtonVariant.outline ||
      LumenButtonVariant.ghost =>
        theme.colors.foreground,
    };
    final horizontalPadding = switch (size) {
      LumenButtonSize.small => theme.spacing.sm,
      LumenButtonSize.medium => theme.spacing.md,
      LumenButtonSize.large => theme.spacing.lg,
    };
    final background = switch (variant) {
      LumenButtonVariant.primary => theme.colors.primary,
      LumenButtonVariant.secondary => theme.colors.secondary,
      LumenButtonVariant.destructive => theme.colors.destructive,
      LumenButtonVariant.outline ||
      LumenButtonVariant.ghost =>
        theme.colors.surface,
    };
    return SizedBox(
      width: 44,
      height: 44,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(theme.radius.md),
          border: Border.all(color: theme.colors.border),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Center(
            child: Text('⋯', style: TextStyle(color: foreground, fontSize: 18)),
          ),
        ),
      ),
    );
  }
}
