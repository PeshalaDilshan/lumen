import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_color_scheme.dart';
import '../../foundation/lumen_theme.dart';
import '../../rendering/lumen_surface.dart';
import '../../rendering/material_definition.dart';

/// Visual treatment for [LumenButton].
enum LumenButtonVariant { primary, secondary, outline, ghost, destructive }

/// Density presets for [LumenButton].
enum LumenButtonSize { small, medium, large }

/// A Material-free button with pointer, keyboard, and semantic support.
class LumenButton extends StatefulWidget {
  const LumenButton({
    required this.onPressed,
    required this.child,
    this.variant = LumenButtonVariant.primary,
    this.size = LumenButtonSize.medium,
    this.isLoading = false,
    this.fullWidth = false,
    this.autofocus = false,
    this.material,
    super.key,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final LumenButtonVariant variant;
  final LumenButtonSize size;
  final bool isLoading;
  final bool fullWidth;
  final bool autofocus;

  /// Optional surface material rendered by the active Lumen renderer.
  final LumenMaterialDefinition? material;

  @override
  State<LumenButton> createState() => _LumenButtonState();
}

class _LumenButtonState extends State<LumenButton> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final colors = theme.colors;
    final palette = _buttonPalette(colors);
    final disabled = !_enabled;

    final background = disabled
        ? colors.muted
        : _pressed
            ? _interactionColor(palette.background, theme.isDark, 0.14)
            : _hovered
                ? _interactionColor(palette.background, theme.isDark, 0.08)
                : palette.background;
    final foreground =
        disabled ? colors.mutedForeground : palette.foreground;
    final borderColor = widget.variant == LumenButtonVariant.outline
        ? colors.border
        : _focused
            ? colors.focus
            : background;

    final padding = switch (widget.size) {
      LumenButtonSize.small =>
        EdgeInsets.symmetric(horizontal: theme.spacing.md, vertical: 7),
      LumenButtonSize.medium =>
        EdgeInsets.symmetric(horizontal: theme.spacing.lg, vertical: 10),
      LumenButtonSize.large =>
        EdgeInsets.symmetric(horizontal: theme.spacing.xl, vertical: 14),
    };

    final textStyle = theme.typography.label.copyWith(
      color: foreground,
      fontWeight: FontWeight.w600,
    );

    final radius = BorderRadius.circular(theme.radius.md);
    final surfaceMaterial = widget.material?.copyWith(
      color: widget.material?.color ?? background,
    );

    final buttonSurface = AnimatedContainer(
      duration: theme.effectiveMotionDuration,
      curve: Curves.easeOut,
      width: widget.fullWidth ? double.infinity : null,
      constraints: BoxConstraints(
        minHeight: switch (widget.size) {
          LumenButtonSize.small => 36,
          LumenButtonSize.medium => 44,
          LumenButtonSize.large => 48,
        },
      ),
      padding: padding,
      decoration: BoxDecoration(
        color: surfaceMaterial == null
            ? background
            : const Color(0x00000000),
        borderRadius: radius,
        border: surfaceMaterial == null
            ? Border.all(
                color: borderColor,
                width: _focused ? 1.5 : 1,
              )
            : _focused
                ? Border.all(color: colors.focus, width: 1.5)
                : null,
      ),
      child: DefaultTextStyle(
        style: textStyle,
        textAlign: TextAlign.center,
        child: IconTheme(
          data: IconThemeData(color: foreground, size: 18),
          child: Row(
            mainAxisSize:
                widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading) ...[
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CustomPaint(
                    painter: _LumenSpinnerPainter(foreground),
                  ),
                ),
                SizedBox(width: theme.spacing.sm),
              ],
              widget.child,
            ],
          ),
        ),
      ),
    );

    final surface = surfaceMaterial == null
        ? buttonSurface
        : LumenSurface(
            material: surfaceMaterial,
            borderRadius: radius,
            child: buttonSurface,
          );

    return Semantics(
      button: true,
      enabled: _enabled,
      child: FocusableActionDetector(
        enabled: _enabled,
        autofocus: widget.autofocus,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (intent) {
              if (_enabled) widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _enabled ? widget.onPressed : null,
          onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: () => setState(() => _pressed = false),
          child: MouseRegion(
            cursor: _enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            child: surface,
          ),
        ),
      ),
    );
  }

  _ButtonPalette _buttonPalette(LumenColorScheme colors) {
    return switch (widget.variant) {
      LumenButtonVariant.primary => _ButtonPalette(
          colors.primary,
          colors.primaryForeground,
        ),
      LumenButtonVariant.secondary => _ButtonPalette(
          colors.secondary,
          colors.secondaryForeground,
        ),
      LumenButtonVariant.outline => _ButtonPalette(
          colors.background,
          colors.foreground,
        ),
      LumenButtonVariant.ghost => _ButtonPalette(
          const Color(0x00000000),
          colors.foreground,
        ),
      LumenButtonVariant.destructive => _ButtonPalette(
          colors.destructive,
          colors.destructiveForeground,
        ),
    };
  }
}

Color _interactionColor(Color color, bool isDark, double amount) {
  return Color.lerp(
    color,
    isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
    amount,
  )!;
}

class _ButtonPalette {
  const _ButtonPalette(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

class _LumenSpinnerPainter extends CustomPainter {
  const _LumenSpinnerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final bounds = Offset.zero & size;
    canvas.drawArc(
      bounds.deflate(1),
      -math.pi / 2,
      math.pi * 1.45,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_LumenSpinnerPainter oldDelegate) =>
      color != oldDelegate.color;
}
