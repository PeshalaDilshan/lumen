import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

enum LumenAvatarShape { circle, square }

/// An image avatar with a deterministic fallback child.
class LumenAvatar extends StatelessWidget {
  const LumenAvatar({
    this.image,
    this.child,
    this.size = 40,
    this.shape = LumenAvatarShape.circle,
    this.backgroundColor,
    super.key,
  }) : assert(image != null || child != null);

  final ImageProvider<Object>? image;
  final Widget? child;
  final double size;
  final LumenAvatarShape shape;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final radius = shape == LumenAvatarShape.circle
        ? BorderRadius.circular(theme.radius.full)
        : BorderRadius.circular(theme.radius.md);
    return Semantics(
      image: true,
      child: ClipRRect(
        borderRadius: radius,
        child: SizedBox(
          width: size,
          height: size,
          child: ColoredBox(
            color: backgroundColor ?? theme.colors.muted,
            child: image == null
                ? Center(
                    child: IconTheme(
                      data: IconThemeData(
                        color: theme.colors.mutedForeground,
                        size: size * 0.48,
                      ),
                      child: DefaultTextStyle(
                        style: theme.typography.label.copyWith(
                          color: theme.colors.foreground,
                        ),
                        child: child!,
                      ),
                    ),
                  )
                : Image(
                    image: image!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
