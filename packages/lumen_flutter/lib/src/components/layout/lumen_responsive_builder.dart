import 'package:flutter/widgets.dart';

import '../../foundation/lumen_breakpoints.dart';
import '../../foundation/lumen_theme.dart';

/// Builds content from the available width and the nearest Lumen window size.
///
/// This is the Flutter-native equivalent of a viewport media-query hook. It
/// listens to incoming layout constraints rather than the physical screen, so
/// it also works correctly in split views, side panels, dialogs, and tests.
class LumenResponsiveBuilder extends StatelessWidget {
  const LumenResponsiveBuilder({required this.builder, super.key});

  final Widget Function(BuildContext context, LumenWindowSize size) builder;

  @override
  Widget build(BuildContext context) {
    final breakpoints =
        LumenTheme.maybeOf(context)?.breakpoints ?? const LumenBreakpoints();
    return LayoutBuilder(
      builder: (context, constraints) {
        return builder(context, breakpoints.classify(constraints.maxWidth));
      },
    );
  }
}
