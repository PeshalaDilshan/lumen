import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_validation.dart';
import '../text_field/lumen_text_field.dart';

/// A date input composed from [LumenTextField].
///
/// The text contract is ISO `yyyy-MM-dd`. The caller owns the optional
/// controller, and callbacks receive the parsed date or `null` while the text
/// is empty, invalid, or outside the optional range.
class LumenDateField extends StatelessWidget {
  const LumenDateField({
    this.controller,
    this.focusNode,
    this.label,
    this.showLabel = true,
    this.showDecoration = true,
    this.placeholder = 'yyyy-mm-dd',
    this.helperText,
    this.errorText,
    this.validation,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.min,
    this.max,
    this.prefix,
    this.suffix,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final bool showLabel;
  final bool showDecoration;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final LumenValidationResult? validation;
  final ValueChanged<DateTime?>? onChanged;
  final ValueChanged<DateTime?>? onSubmitted;
  final TextInputAction? textInputAction;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final DateTime? min;
  final DateTime? max;
  final Widget? prefix;
  final Widget? suffix;

  DateTime? _parse(String text) {
    if (text.trim().isEmpty) return null;
    final value = DateTime.tryParse(text.trim());
    if (value == null || value.year.toString().length != 4) return null;
    final date = DateTime(value.year, value.month, value.day);
    if (min != null && date.isBefore(_dateOnly(min!))) return null;
    if (max != null && date.isAfter(_dateOnly(max!))) return null;
    return date;
  }

  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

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
      onChanged: onChanged == null ? null : (text) => onChanged!(_parse(text)),
      onSubmitted:
          onSubmitted == null ? null : (text) => onSubmitted!(_parse(text)),
      textInputAction: textInputAction,
      keyboardType: TextInputType.datetime,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      prefix: prefix,
      suffix: suffix,
    );
  }
}
