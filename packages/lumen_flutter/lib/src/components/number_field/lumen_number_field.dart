import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_validation.dart';
import '../text_field/lumen_text_field.dart';

/// A numeric input composed from [LumenTextField].
///
/// The caller owns the optional controller. [onChanged] receives the parsed
/// value, or `null` while the text is empty or cannot currently be parsed.
/// Values outside [min] and [max] are reported as `null`; the field does not
/// mutate the user's text by clamping it.
class LumenNumberField extends StatelessWidget {
  const LumenNumberField({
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
    this.textInputAction,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.allowDecimal = true,
    this.min,
    this.max,
    this.prefix,
    this.suffix,
    super.key,
  }) : assert(min == null || max == null || min <= max);

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final bool showLabel;
  final bool showDecoration;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final LumenValidationResult? validation;
  final ValueChanged<double?>? onChanged;
  final ValueChanged<double?>? onSubmitted;
  final TextInputAction? textInputAction;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool allowDecimal;
  final double? min;
  final double? max;
  final Widget? prefix;
  final Widget? suffix;

  double? _parse(String text) {
    if (text.trim().isEmpty) return null;
    final value = double.tryParse(text);
    if (value == null) return null;
    if (min != null && value < min!) return null;
    if (max != null && value > max!) return null;
    return value;
  }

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
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      prefix: prefix,
      suffix: suffix,
    );
  }
}
