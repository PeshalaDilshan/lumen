import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// Displays overlapping avatars with a summarized overflow count.
class LumenAvatarGroup extends StatelessWidget {
  const LumenAvatarGroup({
    required this.avatars,
    this.maxVisible = 4,
    this.size = 40,
    this.overlap = 8,
    this.semanticLabel,
    super.key,
  })  : assert(maxVisible > 0),
        assert(size > 0),
        assert(overlap >= 0 && overlap < size);

  final List<Widget> avatars;
  final int maxVisible;
  final double size;
  final double overlap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (avatars.isEmpty) return const SizedBox.shrink();
    final theme = LumenTheme.of(context);
    final visibleCount = math.min(avatars.length, maxVisible);
    final overflowCount = avatars.length - visibleCount;
    final slotCount = visibleCount + (overflowCount > 0 ? 1 : 0);
    final step = size - overlap;
    final width = size + ((slotCount - 1) * step).toDouble();

    Widget frame(Widget child) {
      final radius = BorderRadius.circular(theme.radius.full);
      return Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: theme.colors.surface,
          borderRadius: radius,
        ),
        child: ClipRRect(borderRadius: radius, child: child),
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel ?? '${avatars.length} people',
      child: SizedBox(
        width: width,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (var index = 0; index < visibleCount; index++)
              PositionedDirectional(
                start: (index * step).toDouble(),
                child: frame(avatars[index]),
              ),
            if (overflowCount > 0)
              PositionedDirectional(
                start: (visibleCount * step).toDouble(),
                child: LumenAvatarGroupOverflow(
                  count: overflowCount,
                  size: size,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shows the number of people omitted from an [LumenAvatarGroup].
class LumenAvatarGroupOverflow extends StatelessWidget {
  const LumenAvatarGroupOverflow({
    required this.count,
    this.size = 40,
    super.key,
  })  : assert(count > 0),
        assert(size > 0);

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Semantics(
      label: '$count more people',
      image: true,
      child: ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.colors.muted,
            borderRadius: BorderRadius.circular(theme.radius.full),
            border: Border.all(color: theme.colors.surface, width: 2),
          ),
          child: DefaultTextStyle(
            style: theme.typography.label.copyWith(
              color: theme.colors.mutedForeground,
            ),
            child: Text('+$count'),
          ),
        ),
      ),
    );
  }
}
