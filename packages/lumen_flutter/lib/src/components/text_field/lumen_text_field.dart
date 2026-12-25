import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_overlay_surface.dart';
import '../../foundation/lumen_theme.dart';
import '../../foundation/lumen_validation.dart';
import '../button/lumen_button.dart';
import '../label/lumen_label.dart';

/// A theme-aware text input built on Flutter's EditableText primitive.
class LumenTextField extends StatefulWidget {
  const LumenTextField({
    this.controller,
    this.focusNode,
    this.label,
    this.showLabel = true,
    this.showDecoration = true,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.validation,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.minLines = 1,
    this.maxLines = 1,
    this.prefix,
    this.suffix,
    this.selectionControls,
    super.key,
  }) : assert(minLines == null || maxLines == null || minLines <= maxLines);

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final bool showLabel;

  /// Whether the field draws its own background, border and internal padding.
  /// Disable this when the field is embedded in [LumenInputGroup].
  final bool showDecoration;
  final String? placeholder;
  final String? helperText;
  final String? errorText;

  /// Optional structured validation state.
  ///
  /// When [errorText] is supplied, it takes precedence over the validation
  /// message. Valid results render no error message.
  final LumenValidationResult? validation;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final int? minLines;
  final int? maxLines;
  final Widget? prefix;
  final Widget? suffix;
  final TextSelectionControls? selectionControls;

  @override
  State<LumenTextField> createState() => _LumenTextFieldState();
}

class _LumenTextFieldState extends State<LumenTextField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _ownsController = false;
  bool _ownsFocusNode = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _useController(widget.controller);
    _useFocusNode(widget.focusNode);
  }

  void _useController(TextEditingController? controller) {
    _ownsController = controller == null;
    _controller = controller ?? TextEditingController();
  }

  void _useFocusNode(FocusNode? focusNode) {
    _ownsFocusNode = focusNode == null;
    _focusNode = focusNode ?? FocusNode();
    _focusNode.addListener(_handleFocusChange);
    _focused = _focusNode.hasFocus;
  }

  void _handleFocusChange() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void didUpdateWidget(covariant LumenTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      final oldController = _controller;
      final disposeOldController = _ownsController;
      _useController(widget.controller);
      if (disposeOldController) oldController.dispose();
    }

    if (widget.focusNode != oldWidget.focusNode) {
      final oldFocusNode = _focusNode;
      final disposeOldFocusNode = _ownsFocusNode;
      oldFocusNode.removeListener(_handleFocusChange);
      _useFocusNode(widget.focusNode);
      if (disposeOldFocusNode) oldFocusNode.dispose();
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    if (_ownsFocusNode) _focusNode.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final colors = theme.colors;
    final validationMessage =
        widget.validation != null && !widget.validation!.isValid
            ? widget.validation!.message
            : null;
    final effectiveErrorText = widget.errorText ?? validationMessage;
    final invalid = effectiveErrorText != null;
    final borderColor = !widget.enabled
        ? colors.border
        : invalid
            ? colors.destructive
            : _focused
                ? colors.focus
                : colors.input;
    final semanticHint = effectiveErrorText ?? widget.helperText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null && widget.showLabel) ...[
          LumenLabel(isDisabled: !widget.enabled, child: Text(widget.label!)),
          SizedBox(height: theme.spacing.xs),
        ],
        Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown:
              widget.enabled ? (_) => _focusNode.requestFocus() : null,
          child: AnimatedContainer(
            duration: theme.effectiveMotionDuration,
            curve: theme.motion.standard,
            padding: widget.showDecoration
                ? EdgeInsets.symmetric(
                    horizontal: theme.spacing.md,
                    vertical: theme.spacing.sm,
                  )
                : EdgeInsets.zero,
            decoration: widget.showDecoration
                ? BoxDecoration(
                    color: widget.enabled ? colors.surface : colors.muted,
                    borderRadius: BorderRadius.circular(theme.radius.md),
                    border: Border.all(
                      color: borderColor,
                      width: _focused ? 1.5 : 1,
                    ),
                  )
                : null,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (widget.prefix != null) ...[
                  widget.prefix!,
                  SizedBox(width: theme.spacing.sm),
                ],
                Expanded(
                  child: Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [
                      Semantics(
                        label: widget.label,
                        hint: semanticHint,
                        enabled: widget.enabled,
                        readOnly: widget.readOnly,
                        obscured: widget.obscureText,
                        child: EditableText(
                          controller: _controller,
                          focusNode: _focusNode,
                          style: theme.typography.body.copyWith(
                            color: widget.enabled
                                ? colors.foreground
                                : colors.mutedForeground,
                          ),
                          cursorColor: colors.focus,
                          backgroundCursorColor: colors.mutedForeground,
                          selectionColor: colors.focus.withValues(alpha: 0.25),
                          keyboardType: widget.keyboardType,
                          textInputAction: widget.textInputAction,
                          inputFormatters: widget.inputFormatters,
                          obscureText: widget.obscureText,
                          readOnly: widget.readOnly || !widget.enabled,
                          autofocus: widget.autofocus,
                          minLines: widget.minLines,
                          maxLines: widget.maxLines,
                          onChanged: widget.onChanged,
                          onSubmitted: widget.onSubmitted,
                          enableInteractiveSelection: widget.enabled,
                          selectionControls: widget.selectionControls ??
                              _LumenTextSelectionControls(),
                          contextMenuBuilder: _buildTextSelectionToolbar,
                          textCapitalization: TextCapitalization.none,
                        ),
                      ),
                      if (widget.placeholder != null)
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _controller,
                          builder: (context, value, child) => value.text.isEmpty
                              ? IgnorePointer(child: child)
                              : const SizedBox.shrink(),
                          child: Text(
                            widget.placeholder!,
                            style: theme.typography.body.copyWith(
                              color: colors.mutedForeground,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (widget.suffix != null) ...[
                  SizedBox(width: theme.spacing.sm),
                  widget.suffix!,
                ],
              ],
            ),
          ),
        ),
        if (semanticHint != null) ...[
          SizedBox(height: theme.spacing.xs),
          Semantics(
            liveRegion: invalid,
            child: Text(
              semanticHint,
              style: theme.typography.label.copyWith(
                color: invalid ? colors.destructive : colors.mutedForeground,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Multi-line variant of [LumenTextField].
class LumenTextArea extends StatelessWidget {
  const LumenTextArea({
    this.controller,
    this.focusNode,
    this.label,
    this.showLabel = true,
    this.showDecoration = true,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.validation,
    this.onChanged,
    this.minLines = 3,
    this.maxLines = 6,
    this.enabled = true,
    this.selectionControls,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final bool showLabel;

  /// Whether the field draws its own background, border and internal padding.
  /// Disable this when the field is embedded in [LumenInputGroup].
  final bool showDecoration;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final LumenValidationResult? validation;
  final ValueChanged<String>? onChanged;
  final int minLines;
  final int maxLines;
  final bool enabled;
  final TextSelectionControls? selectionControls;

  @override
  Widget build(BuildContext context) {
    return LumenTextField(
      controller: controller,
      focusNode: focusNode,
      label: label,
      showLabel: showLabel,
      showDecoration: showDecoration,
      placeholder: placeholder,
      helperText: helperText,
      errorText: errorText,
      validation: validation,
      onChanged: onChanged,
      minLines: minLines,
      maxLines: maxLines,
      enabled: enabled,
      selectionControls: selectionControls,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
    );
  }
}

Widget _buildTextSelectionToolbar(
  BuildContext context,
  EditableTextState editableTextState,
) {
  if (SystemContextMenu.isSupported(context)) {
    return SystemContextMenu.editableText(editableTextState: editableTextState);
  }

  final items = editableTextState.contextMenuButtonItems;
  if (items.isEmpty) return const SizedBox.shrink();

  final theme = LumenTheme.of(context);
  final anchors = editableTextState.contextMenuAnchors;
  return CustomSingleChildLayout(
    delegate: TextSelectionToolbarLayoutDelegate(
      anchorAbove: anchors.primaryAnchor,
      anchorBelow: anchors.secondaryAnchor ?? anchors.primaryAnchor,
    ),
    child: LumenOverlaySurface(
      padding: EdgeInsets.all(theme.spacing.xs),
      child: Wrap(
        spacing: theme.spacing.xs,
        children: [
          for (final item in items)
            if (_textSelectionLabel(item) case final label?
                when label.isNotEmpty)
              LumenButton(
                size: LumenButtonSize.small,
                variant: LumenButtonVariant.ghost,
                onPressed: item.onPressed,
                child: Text(label),
              ),
        ],
      ),
    ),
  );
}

String? _textSelectionLabel(ContextMenuButtonItem item) =>
    item.label ??
    switch (item.type) {
      ContextMenuButtonType.cut => 'Cut',
      ContextMenuButtonType.copy => 'Copy',
      ContextMenuButtonType.paste => 'Paste',
      ContextMenuButtonType.selectAll => 'Select all',
      ContextMenuButtonType.delete => 'Delete',
      _ => null,
    };

class _LumenTextSelectionControls extends TextSelectionControls
    with TextSelectionHandleControls {
  _LumenTextSelectionControls();

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final color = LumenTheme.of(context).colors.primary;
    return SizedBox(
      width: 18,
      height: 24,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onTap,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(width: 2, height: 16, color: color),
            Positioned(
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: const SizedBox.square(dimension: 8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      switch (type) {
        TextSelectionHandleType.left => const Offset(18, 0),
        TextSelectionHandleType.right => Offset.zero,
        TextSelectionHandleType.collapsed => const Offset(9, 0),
      };

  @override
  Size getHandleSize(double textLineHeight) => const Size(18, 24);
}
