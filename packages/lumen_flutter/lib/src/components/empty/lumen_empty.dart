import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// A reusable empty, unavailable, or no-results state.
class LumenEmpty extends StatelessWidget {
  const LumenEmpty({
    required this.title,
    this.description,
    this.icon,
    this.action,
    this.footer,
    this.maxWidth = 420,
    super.key,
  }) : assert(maxWidth > 0);

  final Widget title;
  final Widget? description;
  final Widget? icon;
  final Widget? action;
  final Widget? footer;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: EdgeInsets.all(theme.spacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  IconTheme(
                    data: IconThemeData(
                      color: theme.colors.mutedForeground,
                      size: 32,
                    ),
                    child: icon!,
                  ),
                  SizedBox(height: theme.spacing.md),
                ],
                DefaultTextStyle(
                  style: theme.typography.title.copyWith(
                    color: theme.colors.foreground,
                  ),
                  textAlign: TextAlign.center,
                  child: title,
                ),
                if (description != null) ...[
                  SizedBox(height: theme.spacing.sm),
                  DefaultTextStyle(
                    style: theme.typography.body.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                    textAlign: TextAlign.center,
                    child: description!,
                  ),
                ],
                if (action != null) ...[
                  SizedBox(height: theme.spacing.lg),
                  action!,
                ],
                if (footer != null) ...[
                  SizedBox(height: theme.spacing.md),
                  footer!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
