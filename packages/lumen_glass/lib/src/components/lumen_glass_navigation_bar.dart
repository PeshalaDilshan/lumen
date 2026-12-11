import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import '../layers/lumen_glass_interaction.dart';
import '../layers/lumen_glass_layer.dart';
import '../materials/lumen_glass_appearance.dart';
import '../materials/lumen_glass_material.dart';

/// A destination displayed by [LumenGlassNavigationBar].
class LumenGlassNavigationDestination {
  const LumenGlassNavigationDestination({
    required this.icon,
    required this.label,
    this.semanticLabel,
    this.enabled = true,
  });

  /// Icon or symbol shown above the destination label.
  final Widget icon;

  /// Visible destination label.
  final Widget label;

  /// Optional spoken label when the visible label is not descriptive enough.
  final String? semanticLabel;

  /// Whether this destination can be selected.
  final bool enabled;
}

/// A horizontally scrollable, segmented floating glass navigation bar.
///
/// Selection is controlled by [selectedIndex]. The parent owns navigation
/// state and receives activations through [onDestinationSelected].
class LumenGlassNavigationBar extends StatelessWidget {
  const LumenGlassNavigationBar({
    required this.destinations,
    required this.selectedIndex,
    this.onDestinationSelected,
    this.semanticLabel = 'Primary navigation',
    this.variant = LumenGlassVariant.regular,
    this.padding = const EdgeInsets.all(6),
    this.spacing = 4,
    super.key,
  }) : assert(spacing >= 0);

  final List<LumenGlassNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;
  final String semanticLabel;
  final LumenGlassVariant variant;
  final EdgeInsetsGeometry padding;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final radius = BorderRadius.circular(999);
    final surface = LumenGlassMaterial(
      variant: variant,
      tint: theme.colors.surface,
      tintOpacity: theme.isDark ? 0.16 : 0.20,
      borderColor: theme.colors.border,
      borderOpacity: 0.32,
      borderRadius: radius,
    ).toDefinition();

    final buttonMaterial = theme.surfaceMaterial == null
        ? null
        : const LumenMaterialDefinition(
            type: LumenMaterialType.solid,
            color: Color(0x00000000),
            opacity: 0,
            border: Border.fromBorderSide(
              BorderSide(color: Color(0x00000000)),
            ),
            borderRadius: BorderRadius.all(Radius.circular(999)),
            clipContent: false,
          );
    final children = <Widget>[];
    for (var index = 0; index < destinations.length; index++) {
      final destination = destinations[index];
      final selected = index == selectedIndex;
      final enabled = destination.enabled && onDestinationSelected != null;
      final foreground = !enabled
          ? theme.colors.mutedForeground
          : selected
              ? theme.colors.primary
              : theme.colors.foreground;
      final selectedSurface = selected
          ? LumenGlassMaterial(
              variant: variant,
              tint: theme.isDark
                  ? theme.colors.background
                  : theme.colors.foreground,
              tintOpacity: theme.isDark ? 0.30 : 0.12,
              borderRadius: radius,
            ).toDefinition()
          : null;

      if (index > 0) children.add(SizedBox(width: spacing));

      final button = LumenButton(
        onPressed: enabled ? () => onDestinationSelected!(index) : null,
        variant: LumenButtonVariant.ghost,
        size: LumenButtonSize.small,
        material: buttonMaterial,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTheme(
              data: IconThemeData(color: foreground, size: 22),
              child: ExcludeSemantics(child: destination.icon),
            ),
            const SizedBox(height: 4),
            DefaultTextStyle(
              style: theme.typography.label.copyWith(color: foreground),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: destination.label,
            ),
          ],
        ),
      );

      children.add(
        Semantics(
          label: destination.semanticLabel,
          selected: selected,
          inMutuallyExclusiveGroup: true,
          enabled: enabled,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: theme.effectiveMotionDuration,
                  switchInCurve: theme.motion.standard,
                  switchOutCurve: theme.motion.standard,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.94, end: 1).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: theme.motion.standard,
                        ),
                      ),
                      child: child,
                    ),
                  ),
                  child: selectedSurface == null
                      ? SizedBox.shrink(key: ValueKey('unselected-$index'))
                      : LumenSurface(
                          key: ValueKey('selected-$index'),
                          material: selectedSurface,
                          child: const SizedBox.expand(),
                        ),
                ),
              ),
              button,
            ],
          ),
        ),
      );
    }

    return LumenGlassInteraction(
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        child: LumenGlassBlendGroup(
          blend: 16,
          child: LumenSurface(
            material: surface,
            child: Padding(
              padding: padding,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
