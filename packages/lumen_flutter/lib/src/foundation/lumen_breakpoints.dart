/// Responsive layout breakpoints in logical pixels.
class LumenBreakpoints {
  const LumenBreakpoints({
    this.compact = 600,
    this.medium = 840,
    this.expanded = 1200,
  });

  final double compact;
  final double medium;
  final double expanded;

  /// Returns whether [width] is below the compact layout threshold.
  ///
  /// Set [compact] to `768` to use a `max-width: 767px` mobile rule. The
  /// default remains Lumen's existing 600 logical pixel threshold for
  /// compatibility.
  bool isCompact(double width) => width < compact;

  /// Returns a named size class for the available width.
  LumenWindowSize classify(double width) {
    if (isCompact(width)) return LumenWindowSize.compact;
    if (width < medium) return LumenWindowSize.medium;
    if (width < expanded) return LumenWindowSize.expanded;
    return LumenWindowSize.large;
  }
}

/// Named responsive size classes.
enum LumenWindowSize { compact, medium, expanded, large }
