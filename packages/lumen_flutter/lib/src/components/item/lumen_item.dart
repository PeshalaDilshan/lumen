import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../card/lumen_card.dart';
import '../separator/lumen_separator.dart';

enum LumenItemSize { regular, compact }

/// A themed list row with optional keyboard-operable activation.
///
/// Avoid combining [onPressed] with interactive descendants; use
/// [LumenItemActions] for controls that should remain independently focusable.
class LumenItem extends StatelessWidget {
  const LumenItem({
    required this.child,
    this.onPressed,
    this.enabled = true,
    this.size = LumenItemSize.regular,
    this.padding,
    super.key,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool enabled;
  final LumenItemSize size;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final defaultPadding = switch (size) {
      LumenItemSize.regular => EdgeInsets.all(theme.spacing.md),
      LumenItemSize.compact => EdgeInsets.symmetric(
          horizontal: theme.spacing.md,
          vertical: theme.spacing.sm,
        ),
    };
    final item = LumenCard(
      onTap: enabled ? onPressed : null,
      padding: padding ?? defaultPadding,
      child: child,
    );

    if (onPressed != null && !enabled) {
      return Semantics(button: true, enabled: false, child: item);
    }
    return item;
  }
}

/// Vertically groups related [LumenItem] rows.
class LumenItemGroup extends StatelessWidget {
  const LumenItemGroup({
    required this.children,
    this.spacing,
    super.key,
  });

  final List<Widget> children;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final gap = spacing ?? LumenTheme.of(context).spacing.sm;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0) SizedBox(height: gap),
            children[index],
          ],
        ],
      ),
    );
  }
}

/// A leading or trailing icon, avatar, or other compact item visual.
class LumenItemMedia extends StatelessWidget {
  const LumenItemMedia({
    required this.child,
    this.size = 40,
    this.alignment = Alignment.center,
    super.key,
  });

  final Widget child;
  final double size;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: Align(
        alignment: alignment,
        child: IconTheme(
          data: IconThemeData(
            color: theme.colors.mutedForeground,
            size: size * 0.5,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Lays out the primary and secondary text of an item.
class LumenItemContent extends StatelessWidget {
  const LumenItemContent({
    required this.children,
    this.spacing,
    super.key,
  });

  final List<Widget> children;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final gap = spacing ?? LumenTheme.of(context).spacing.xs;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < children.length; index++) ...[
          if (index > 0) SizedBox(height: gap),
          children[index],
        ],
      ],
    );
  }
}

/// Applies the shared foreground label style to an item title.
class LumenItemTitle extends StatelessWidget {
  const LumenItemTitle({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return DefaultTextStyle(
      style: theme.typography.label.copyWith(
        color: theme.colors.foreground,
        fontWeight: FontWeight.w600,
      ),
      child: child,
    );
  }
}

/// Applies the muted body style to supporting item text.
class LumenItemDescription extends StatelessWidget {
  const LumenItemDescription({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return DefaultTextStyle(
      style:
          theme.typography.body.copyWith(color: theme.colors.mutedForeground),
      child: child,
    );
  }
}

/// Arranges independently interactive trailing controls without squeezing them.
class LumenItemActions extends StatelessWidget {
  const LumenItemActions({
    required this.children,
    this.spacing,
    super.key,
  });

  final List<Widget> children;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final gap = spacing ?? theme.spacing.sm;
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: gap,
      runSpacing: gap,
      children: children,
    );
  }
}

/// Aligns a row of item metadata across the available width.
class LumenItemHeader extends StatelessWidget {
  const LumenItemHeader({
    required this.children,
    this.spacing,
    super.key,
  });

  final List<Widget> children;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: spacing ?? LumenTheme.of(context).spacing.sm,
      runSpacing: LumenTheme.of(context).spacing.xs,
      children: children,
    );
  }
}

/// Aligns a row of secondary item content across the available width.
class LumenItemFooter extends StatelessWidget {
  const LumenItemFooter({
    required this.children,
    this.spacing,
    super.key,
  });

  final List<Widget> children;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: spacing ?? LumenTheme.of(context).spacing.sm,
      runSpacing: LumenTheme.of(context).spacing.xs,
      children: children,
    );
  }
}

/// A themed divider for separating rows in an item group.
class LumenItemSeparator extends StatelessWidget {
  const LumenItemSeparator({this.indent = 0, super.key});

  final double indent;

  @override
  Widget build(BuildContext context) {
    return LumenSeparator(indent: indent);
  }
}
