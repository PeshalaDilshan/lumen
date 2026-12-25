import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../button/lumen_button.dart';

/// Visual treatment for [LumenToast].
enum LumenToastVariant { standard, destructive }

/// A compact notification surface with optional action and dismissal.
class LumenToast extends StatelessWidget {
  const LumenToast({
    required this.title,
    this.description,
    this.leading,
    this.action,
    this.onDismiss,
    this.variant = LumenToastVariant.standard,
    this.semanticLabel,
    this.liveRegion = true,
    super.key,
  });

  final Widget title;
  final Widget? description;
  final Widget? leading;
  final Widget? action;
  final VoidCallback? onDismiss;
  final LumenToastVariant variant;
  final String? semanticLabel;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final destructive = variant == LumenToastVariant.destructive;
    final foreground =
        destructive ? theme.colors.destructive : theme.colors.foreground;
    final border = destructive ? theme.colors.destructive : theme.colors.border;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: liveRegion,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.surface,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(theme.radius.lg),
          boxShadow: theme.shadows.level2,
        ),
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leading != null) ...[
                IconTheme(
                  data: IconThemeData(color: foreground, size: 20),
                  child: leading!,
                ),
                SizedBox(width: theme.spacing.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DefaultTextStyle(
                      style: theme.typography.label.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                      child: title,
                    ),
                    if (description != null) ...[
                      SizedBox(height: theme.spacing.xs),
                      DefaultTextStyle(
                        style: theme.typography.body.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                        child: description!,
                      ),
                    ],
                    if (action != null) ...[
                      SizedBox(height: theme.spacing.sm),
                      action!,
                    ],
                  ],
                ),
              ),
              if (onDismiss != null) ...[
                SizedBox(width: theme.spacing.xs),
                Semantics(
                  label: 'Dismiss notification',
                  button: true,
                  onTap: onDismiss,
                  child: ExcludeSemantics(
                    child: LumenButton(
                      variant: LumenButtonVariant.ghost,
                      size: LumenButtonSize.small,
                      onPressed: onDismiss,
                      child: const Text('×'),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Positions and stacks caller-managed toast widgets in an overlay [Stack].
///
/// This layout does not create a queue or apply a timeout. The application
/// owns notification lifetime and should remove dismissed entries.
class LumenToastRegion extends StatelessWidget {
  const LumenToastRegion({
    required this.toasts,
    this.alignment = AlignmentDirectional.bottomEnd,
    this.maxWidth = 380,
    this.spacing = 8,
    super.key,
  })  : assert(maxWidth > 0),
        assert(spacing >= 0);

  final List<Widget> toasts;
  final AlignmentGeometry alignment;
  final double maxWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (toasts.isEmpty) return const SizedBox.shrink();

    final theme = LumenTheme.of(context);
    final media = MediaQuery.of(context);
    final availableHeight = (media.size.height -
            media.padding.vertical -
            media.viewInsets.bottom -
            theme.spacing.xl * 2)
        .clamp(0.0, double.infinity)
        .toDouble();
    return Align(
      alignment: alignment,
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: (MediaQuery.sizeOf(context).width - 32)
                .clamp(0.0, maxWidth)
                .toDouble(),
            maxHeight: availableHeight,
          ),
          child: Padding(
            padding: EdgeInsets.all(theme.spacing.lg),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < toasts.length; index++) ...[
                    if (index > 0) SizedBox(height: spacing),
                    toasts[index],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
