import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_color_scheme.dart';
import '../../foundation/lumen_theme.dart';
import '../../materials/lumen_material_definition.dart';
import '../../rendering/lumen_surface.dart';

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

  /// Optional rendering material for the button's existing surface.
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
  void didUpdateWidget(covariant LumenButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _hovered = false;
      _focused = false;
      _pressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final colors = theme.colors;
    final palette = _buttonPalette(colors);
    final enabled = _enabled;
    final hovered = enabled && _hovered;
    final focused = enabled && _focused;
    final pressed = enabled && _pressed;
    final background = !enabled
        ? widget.variant == LumenButtonVariant.ghost
            ? const Color(0x00000000)
            : colors.muted
        : pressed
            ? _interactionColor(palette.background, theme.isDark, 0.14)
            : hovered
                ? _interactionColor(palette.background, theme.isDark, 0.08)
                : palette.background;
    final foreground = enabled ? palette.foreground : colors.mutedForeground;
    final borderColor = focused
        ? colors.focus
        : widget.variant == LumenButtonVariant.outline
            ? colors.border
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

    Widget surface = AnimatedContainer(
      duration: theme.effectiveMotionDuration,
      curve: theme.motion.standard,
      width: widget.fullWidth ? double.infinity : null,
      constraints: const BoxConstraints(minHeight: 44),
      padding: padding,
      decoration: (widget.material ?? theme.surfaceMaterial) == null
          ? BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(theme.radius.md),
              border: Border.all(
                color: borderColor,
                width: focused ? 1.5 : 1,
              ),
            )
          : const BoxDecoration(),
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

    final material = widget.material ?? theme.surfaceMaterial;
    if (material != null) {
      surface = LumenSurface(
        material: material.copyWith(
          color: background,
          borderRadius: material.borderRadius ??
              BorderRadius.circular(theme.radius.md),
          border: focused
              ? Border.all(color: colors.focus, width: 1.5)
              : material.border ?? Border.all(color: borderColor),
        ),
        child: surface,
      );
    }

    if (!enabled) {
      return Semantics(
        button: true,
        enabled: false,
        child: MouseRegion(
          cursor: SystemMouseCursors.basic,
          child: surface,
        ),
      );
    }

    return Semantics(
      button: true,
      enabled: true,
      child: FocusableActionDetector(
        enabled: true,
        autofocus: widget.autofocus,
        onShowFocusHighlight: (value) {
          if (_focused != value) setState(() => _focused = value);
        },
        onShowHoverHighlight: (value) {
          if (_hovered != value) setState(() => _hovered = value);
        },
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
          onTap: widget.onPressed,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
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
