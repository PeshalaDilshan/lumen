import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// Controls when the scroll thumb is shown.
enum LumenScrollbarVisibility {
  /// Follows the platform's normal scrollbar interaction behavior.
  automatic,

  /// Keeps the scrollbar thumb visible.
  always,

  /// Hides the scrollbar thumb.
  never,
}

/// A themed, single-child scroll area with a customizable native scrollbar.
///
/// This component is intended for finite content. For large or lazily built
/// collections, use a [ListView] or [CustomScrollView] with a Flutter
/// [RawScrollbar] so the collection can build only the visible children.
///
/// The [controller] is attached to the scroll view owned by this widget. Do
/// not attach the same controller to another scrollable at the same time.
class LumenScrollArea extends StatefulWidget {
  const LumenScrollArea({
    required this.child,
    this.axis = Axis.vertical,
    this.controller,
    this.physics,
    this.padding = EdgeInsets.zero,
    this.reverse = false,
    this.scrollbarVisibility = LumenScrollbarVisibility.automatic,
    this.showTrack = false,
    this.interactive = true,
    this.thickness = 6,
    this.minThumbLength = 36,
    this.mainAxisMargin = 2,
    this.crossAxisMargin = 2,
    this.clipBehavior = Clip.hardEdge,
    super.key,
  })  : assert(thickness > 0),
        assert(minThumbLength > 0),
        assert(mainAxisMargin >= 0),
        assert(crossAxisMargin >= 0);

  /// The finite content to scroll.
  final Widget child;

  /// The direction in which the content scrolls.
  final Axis axis;

  /// An optional controller for the scroll view.
  ///
  /// When omitted, the scroll area creates and disposes its own controller.
  final ScrollController? controller;

  /// The physics used by the underlying scroll view.
  final ScrollPhysics? physics;

  /// Padding around the scrollable content.
  final EdgeInsetsGeometry padding;

  /// Whether the scroll direction is reversed.
  final bool reverse;

  /// Controls whether the scrollbar thumb is shown automatically, always,
  /// or never.
  final LumenScrollbarVisibility scrollbarVisibility;

  /// Whether to paint a track behind the scrollbar thumb.
  final bool showTrack;

  /// Whether the scrollbar can be dragged or activated by tapping its track.
  final bool interactive;

  /// The cross-axis thickness of the scrollbar in logical pixels.
  final double thickness;

  /// The minimum length of the scrollbar thumb in logical pixels.
  final double minThumbLength;

  /// The inset from the main-axis edges of the scrollable.
  final double mainAxisMargin;

  /// The inset from the cross-axis edge of the scrollable.
  final double crossAxisMargin;

  /// The clipping behavior of the scroll view.
  final Clip clipBehavior;

  @override
  State<LumenScrollArea> createState() => _LumenScrollAreaState();
}

class _LumenScrollAreaState extends State<LumenScrollArea> {
  ScrollController? _ownedController;

  ScrollController get _effectiveController =>
      widget.controller ?? _ownedController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _ownedController = ScrollController();
    }
  }

  @override
  void didUpdateWidget(covariant LumenScrollArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller &&
        widget.controller == null) {
      _ownedController ??= ScrollController();
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = LumenTheme.maybeOf(context)?.colors;
    final thumbVisibility = switch (widget.scrollbarVisibility) {
      LumenScrollbarVisibility.automatic => null,
      LumenScrollbarVisibility.always => true,
      LumenScrollbarVisibility.never => false,
    };

    return RawScrollbar(
      controller: _effectiveController,
      thumbVisibility: thumbVisibility,
      trackVisibility: widget.showTrack &&
          widget.scrollbarVisibility != LumenScrollbarVisibility.never,
      interactive: widget.interactive,
      thickness: widget.thickness,
      minThumbLength: widget.minThumbLength,
      radius: const Radius.circular(999),
      mainAxisMargin: widget.mainAxisMargin,
      crossAxisMargin: widget.crossAxisMargin,
      thumbColor: colors?.mutedForeground ?? const Color(0xFF737373),
      trackColor: colors?.muted ?? const Color(0xFFE5E5E5),
      trackBorderColor: colors?.border ?? const Color(0xFFD4D4D4),
      child: SingleChildScrollView(
        controller: _effectiveController,
        scrollDirection: widget.axis,
        physics: widget.physics,
        padding: widget.padding,
        reverse: widget.reverse,
        clipBehavior: widget.clipBehavior,
        child: widget.child,
      ),
    );
  }
}
