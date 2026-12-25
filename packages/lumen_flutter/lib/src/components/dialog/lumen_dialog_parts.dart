import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// Aligns dialog heading content and an optional trailing action.
class LumenDialogHeader extends StatelessWidget {
  const LumenDialogHeader({
    required this.child,
    this.action,
    this.padding,
    super.key,
  });

  final Widget child;
  final Widget? action;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Padding(
      padding: padding ?? EdgeInsets.only(bottom: theme.spacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: child),
          if (action != null) ...[
            SizedBox(width: theme.spacing.md),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Applies the shared title typography to a dialog heading.
class LumenDialogTitle extends StatelessWidget {
  const LumenDialogTitle({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return DefaultTextStyle(
      style: theme.typography.title.copyWith(color: theme.colors.foreground),
      child: child,
    );
  }
}

/// Applies the muted body style to supporting dialog text.
class LumenDialogDescription extends StatelessWidget {
  const LumenDialogDescription({required this.child, super.key});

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

/// Places dialog actions in a responsive, trailing-aligned footer.
class LumenDialogFooter extends StatelessWidget {
  const LumenDialogFooter({
    required this.actions,
    this.padding,
    super.key,
  });

  final List<Widget> actions;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Padding(
      padding: padding ?? EdgeInsets.only(top: theme.spacing.lg),
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: theme.spacing.sm,
        runSpacing: theme.spacing.sm,
        children: actions,
      ),
    );
  }
}
