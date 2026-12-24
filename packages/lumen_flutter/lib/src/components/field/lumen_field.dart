import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../../foundation/lumen_theme_data.dart';
import '../../foundation/lumen_validation.dart';
import '../label/lumen_label.dart';

/// Layout strategy for [LumenField].
enum LumenFieldOrientation {
  /// Places the label above the control.
  vertical,

  /// Places the label beside the control.
  horizontal,

  /// Uses horizontal layout when there is enough available width.
  responsive,
}

/// A composable form-field layout for labels, descriptions, controls and errors.
///
/// The control remains responsible for its own interaction and accessibility
/// semantics. Pass the same label text to the control's own label API when it
/// provides one, so assistive technology receives the control's accessible name.
class LumenField extends StatelessWidget {
  const LumenField({
    required this.label,
    required this.child,
    this.description,
    this.error,
    this.validation,
    this.orientation = LumenFieldOrientation.vertical,
    this.isRequired = false,
    this.isDisabled = false,
    this.labelWidth = 160,
    super.key,
  }) : assert(labelWidth > 0);

  /// Visible label shown alongside or above the control.
  final Widget label;

  /// The interactive control or content associated with this field.
  final Widget child;

  /// Optional supporting text displayed with the label.
  final Widget? description;

  /// Optional validation content announced as a live region.
  final Widget? error;

  /// Optional structured validation state.
  ///
  /// When [error] is also supplied, the explicit widget takes precedence.
  /// Valid results render no error content.
  final LumenValidationResult? validation;

  /// Controls whether the label is above or beside the control.
  final LumenFieldOrientation orientation;

  /// Shows a required marker beside the label.
  final bool isRequired;

  /// Applies the disabled label treatment. The child must also be disabled
  /// through its own API.
  final bool isDisabled;

  /// Preferred label width for horizontal layouts.
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final validationError = validation != null && !validation!.isValid
        ? Text(validation!.message!)
        : null;
    final effectiveError = error ?? validationError;

    return LayoutBuilder(
      builder: (context, constraints) {
        final useHorizontal = switch (orientation) {
          LumenFieldOrientation.vertical => false,
          LumenFieldOrientation.horizontal => true,
          LumenFieldOrientation.responsive => constraints.hasBoundedWidth &&
              constraints.maxWidth >= theme.breakpoints.compact,
        };

        if (!useHorizontal) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLabel(theme),
              SizedBox(height: theme.spacing.xs),
              child,
              if (effectiveError != null) ...[
                SizedBox(height: theme.spacing.xs),
                _buildError(theme, effectiveError),
              ],
            ],
          );
        }

        final availableLabelWidth = constraints.hasBoundedWidth
            ? math.min(labelWidth, constraints.maxWidth * 0.38).toDouble()
            : labelWidth;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: availableLabelWidth, child: _buildLabel(theme)),
            SizedBox(width: theme.spacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  child,
                  if (effectiveError != null) ...[
                    SizedBox(height: theme.spacing.xs),
                    _buildError(theme, effectiveError),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLabel(LumenThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        LumenLabel(
          isRequired: isRequired,
          isDisabled: isDisabled,
          child: label,
        ),
        if (description != null) ...[
          SizedBox(height: theme.spacing.xxs),
          DefaultTextStyle(
            style: theme.typography.label.copyWith(
              color: theme.colors.mutedForeground,
              fontWeight: FontWeight.w400,
            ),
            child: description!,
          ),
        ],
      ],
    );
  }

  Widget _buildError(LumenThemeData theme, Widget error) {
    return Semantics(
      liveRegion: true,
      child: DefaultTextStyle(
        style: theme.typography.label.copyWith(
          color: theme.colors.destructive,
          fontWeight: FontWeight.w400,
        ),
        child: error,
      ),
    );
  }
}

/// Groups related fields with consistent vertical spacing.
class LumenFieldGroup extends StatelessWidget {
  const LumenFieldGroup({required this.children, this.spacing, super.key});

  /// Fields and other widgets displayed in this group.
  final List<Widget> children;

  /// Overrides the theme's large spacing token between fields.
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final gap = spacing ?? theme.spacing.xl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < children.length; index++) ...[
          if (index > 0) SizedBox(height: gap),
          children[index],
        ],
      ],
    );
  }
}
