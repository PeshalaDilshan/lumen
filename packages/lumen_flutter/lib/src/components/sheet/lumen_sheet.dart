import 'package:flutter/widgets.dart';

import '../../foundation/lumen_overlay_surface.dart';
import '../../foundation/lumen_theme.dart';
import '../../materials/lumen_material_definition.dart';

/// Edge from which a [LumenSheet] enters the screen.
enum LumenSheetSide { bottom, left, right }

/// A modal surface for secondary content and mobile-friendly workflows.
class LumenSheet extends StatelessWidget {
  const LumenSheet({
    required this.child,
    this.title,
    this.description,
    this.side = LumenSheetSide.bottom,
    this.width = 420,
    this.maxHeightFactor = 0.9,
    this.showDragHandle = true,
    this.semanticLabel = 'Sheet',
    this.material,
    super.key,
  });

  final Widget child;
  final Widget? title;
  final Widget? description;
  final LumenSheetSide side;
  final double width;
  final double maxHeightFactor;
  final bool showDragHandle;
  final String semanticLabel;

  /// Optional rendering material for the sheet surface.
  final LumenMaterialDefinition? material;

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    LumenSheetSide side = LumenSheetSide.bottom,
    bool barrierDismissible = true,
    String barrierLabel = 'Dismiss sheet',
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
          child: SafeArea(child: builder(context)),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final begin = switch (side) {
          LumenSheetSide.bottom => const Offset(0, 1),
          LumenSheetSide.left => const Offset(-1, 0),
          LumenSheetSide.right => const Offset(1, 0),
        };
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: begin,
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final availableHeight =
        (mediaQuery.size.height - mediaQuery.viewInsets.vertical)
            .clamp(0.0, double.infinity)
            .toDouble();
    final isBottom = side == LumenSheetSide.bottom;
    final alignment = switch (side) {
      LumenSheetSide.bottom => Alignment.bottomCenter,
      LumenSheetSide.left => Alignment.centerLeft,
      LumenSheetSide.right => Alignment.centerRight,
    };

    return Align(
      alignment: alignment,
      child: SafeArea(
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          label: semanticLabel,
          explicitChildNodes: true,
          child: LumenOverlaySurface(
            width: isBottom ? double.infinity : width,
            maxWidth: isBottom ? double.infinity : width,
            maxHeight:
                availableHeight *
                (isBottom ? maxHeightFactor.clamp(0.1, 1.0).toDouble() : 1.0),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(
                side == LumenSheetSide.left ? 0 : theme.radius.lg,
              ),
              topRight: Radius.circular(
                side == LumenSheetSide.right ? 0 : theme.radius.lg,
              ),
              bottomLeft: Radius.circular(
                side == LumenSheetSide.right ? theme.radius.lg : 0,
              ),
              bottomRight: Radius.circular(
                side == LumenSheetSide.left ? theme.radius.lg : 0,
              ),
            ),
            padding: EdgeInsets.all(theme.spacing.lg),
            material: material,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showDragHandle && isBottom)
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: EdgeInsets.only(bottom: theme.spacing.md),
                        decoration: BoxDecoration(
                          color: theme.colors.mutedForeground.withValues(
                            alpha: 0.4,
                          ),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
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
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
