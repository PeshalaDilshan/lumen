import 'package:flutter/widgets.dart';

import '../../foundation/lumen_overlay_surface.dart';
import '../../foundation/lumen_theme.dart';
import '../../materials/lumen_material_definition.dart';

/// A themed modal dialog with an optional title, description, and actions.
class LumenDialog extends StatelessWidget {
  const LumenDialog({
    this.title,
    this.description,
    this.content,
    this.actions = const [],
    this.width = 440,
    this.semanticLabel = 'Dialog',
    this.material,
    super.key,
  });

  final Widget? title;
  final Widget? description;
  final Widget? content;
  final List<Widget> actions;
  final double width;
  final String semanticLabel;

  /// Optional rendering material for the dialog surface.
  final LumenMaterialDefinition? material;

  /// Presents a dialog using the nearest Navigator.
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    String barrierLabel = 'Dismiss dialog',
    bool useRootNavigator = true,
  }) {
    final theme = LumenTheme.of(context);
    return showGeneralDialog<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: const Color(0x66000000),
      transitionDuration: theme.effectiveMotionDuration,
      pageBuilder: (context, animation, secondaryAnimation) {
        return AnimatedPadding(
          padding: MediaQuery.viewInsetsOf(context),
          duration: theme.effectiveMotionDuration,
          curve: theme.motion.standard,
          child: SafeArea(child: Center(child: builder(context))),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final availableHeight = (mediaQuery.size.height -
            mediaQuery.viewInsets.vertical -
            32)
        .clamp(0.0, double.infinity)
        .toDouble();
    return LumenOverlaySurface(
      width: width,
      maxWidth: width,
      maxHeight: availableHeight,
      padding: EdgeInsets.all(theme.spacing.lg),
      borderRadius: BorderRadius.circular(theme.radius.lg),
      elevation: 2,
      material: material,
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        label: semanticLabel,
        explicitChildNodes: true,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null) ...[
                DefaultTextStyle(
                  style: theme.typography.title.copyWith(
                    color: theme.colors.foreground,
                  ),
                  child: title!,
                ),
                SizedBox(height: theme.spacing.xs),
              ],
              if (description != null) ...[
                DefaultTextStyle(
                  style: theme.typography.body.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                  child: description!,
                ),
                SizedBox(height: theme.spacing.md),
              ],
              if (content != null) content!,
              if (actions.isNotEmpty) ...[
                SizedBox(height: theme.spacing.lg),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: theme.spacing.sm,
                  runSpacing: theme.spacing.sm,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
