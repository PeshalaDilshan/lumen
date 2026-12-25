import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import '../layers/lumen_glass_interaction.dart';
import '../materials/lumen_glass_appearance.dart';
import '../materials/lumen_glass_material.dart';

/// A circular, accessible glass action button.
class LumenGlassIconButton extends StatelessWidget {
  const LumenGlassIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 56,
    this.variant = LumenGlassVariant.regular,
    this.autofocus = false,
    super.key,
  }) : assert(size >= 48);

  /// Icon or symbol displayed by the button.
  final Widget icon;

  /// Accessible name for this icon-only action.
  final String tooltip;

  /// Called when the action is activated. Null disables the button.
  final VoidCallback? onPressed;

  /// Diameter of the circular hit target (at least 48 logical pixels).
  final double size;

  /// Optical profile used by this control.
  final LumenGlassVariant variant;

  /// Whether this control receives initial keyboard focus.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final radius = BorderRadius.circular(size / 2);
    final material = LumenGlassMaterial(
      variant: variant,
      tint: theme.colors.surface,
      tintOpacity: theme.isDark ? 0.16 : 0.20,
      borderColor: theme.colors.border,
      borderOpacity: 0.32,
      borderRadius: radius,
    ).toDefinition();
    final buttonMaterial = theme.surfaceMaterial == null
        ? null
        : LumenMaterialDefinition(
            type: LumenMaterialType.solid,
            color: const Color(0x00000000),
            opacity: 0,
            border: const Border.fromBorderSide(
              BorderSide(color: Color(0x00000000)),
            ),
            borderRadius: radius,
            clipContent: false,
          );

    return LumenGlassInteraction(
      child: Semantics(
        label: tooltip,
        child: SizedBox.square(
          dimension: size,
          child: LumenSurface(
            material: material,
            child: LumenButton(
              onPressed: onPressed,
              autofocus: autofocus,
              variant: LumenButtonVariant.ghost,
              size: LumenButtonSize.small,
              material: buttonMaterial,
              child: SizedBox.square(
                dimension: 24,
                child: ExcludeSemantics(
                  child: IconTheme(
                    data: IconThemeData(
                      color: onPressed == null
                          ? theme.colors.mutedForeground
                          : theme.colors.foreground,
                      size: 24,
                    ),
                    child: icon,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
