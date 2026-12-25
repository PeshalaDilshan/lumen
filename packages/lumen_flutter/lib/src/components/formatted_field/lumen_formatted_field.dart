import 'package:flutter/widgets.dart';

import '../../foundation/lumen_validation.dart';
import '../text_field/lumen_text_field.dart';

/// An immutable 24-hour clock value used by [LumenTimeField].
class LumenTimeValue {
  const LumenTimeValue({required this.hour, required this.minute})
      : assert(hour >= 0 && hour < 24),
        assert(minute >= 0 && minute < 60);

  final int hour;
  final int minute;

  @override
  bool operator ==(Object other) =>
      other is LumenTimeValue && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}

/// A currency input using a caller-selected currency prefix and numeric value.
/// Formatting and persistence remain application-owned.
class LumenCurrencyField extends StatelessWidget {
  const LumenCurrencyField({
    this.controller,
    this.focusNode,
    this.label,
    this.showLabel = true,
    this.showDecoration = true,
    this.placeholder,
    this.currencySymbol = r'$',
    this.helperText,
    this.errorText,
    this.validation,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final bool showLabel;
  final bool showDecoration;
  final String? placeholder;
  final String currencySymbol;
  final String? helperText;
  final String? errorText;
  final LumenValidationResult? validation;
  final ValueChanged<double?>? onChanged;
  final ValueChanged<double?>? onSubmitted;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;

  double? _parse(String value) =>
      value.trim().isEmpty ? null : double.tryParse(value.trim());

  @override
  Widget build(BuildContext context) => LumenTextField(
        controller: controller,
        focusNode: focusNode,
        label: label,
        showLabel: showLabel,
        showDecoration: showDecoration,
        placeholder: placeholder,
        helperText: helperText,
        errorText: errorText,
        validation: validation,
        prefix: Text(currencySymbol),
        onChanged:
            onChanged == null ? null : (value) => onChanged!(_parse(value)),
        onSubmitted:
            onSubmitted == null ? null : (value) => onSubmitted!(_parse(value)),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        enabled: enabled,
        readOnly: readOnly,
        autofocus: autofocus,
      );
}

/// A 24-hour `HH:mm` time input with parsed [LumenTimeValue] callbacks.
class LumenTimeField extends StatelessWidget {
  const LumenTimeField({
    this.controller,
    this.focusNode,
    this.label,
    this.showLabel = true,
    this.showDecoration = true,
    this.placeholder = 'HH:mm',
    this.helperText,
    this.errorText,
    this.validation,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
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
  final ValueChanged<LumenTimeValue?>? onChanged;
  final ValueChanged<LumenTimeValue?>? onSubmitted;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;

  LumenTimeValue? _parse(String value) {
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(value.trim());
    if (match == null) return null;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    return hour > 23 || minute > 59
        ? null
        : LumenTimeValue(hour: hour, minute: minute);
  }

  @override
  Widget build(BuildContext context) => LumenTextField(
        controller: controller,
        focusNode: focusNode,
        label: label,
        showLabel: showLabel,
        showDecoration: showDecoration,
        placeholder: placeholder,
        helperText: helperText,
        errorText: errorText,
        validation: validation,
        onChanged:
            onChanged == null ? null : (value) => onChanged!(_parse(value)),
        onSubmitted:
            onSubmitted == null ? null : (value) => onSubmitted!(_parse(value)),
        keyboardType: TextInputType.datetime,
        enabled: enabled,
        readOnly: readOnly,
        autofocus: autofocus,
      );
}

/// An ISO date-time input with parsed [DateTime] callbacks.
class LumenDateTimeField extends StatelessWidget {
  const LumenDateTimeField({
    this.controller,
    this.focusNode,
    this.label,
    this.showLabel = true,
    this.showDecoration = true,
    this.placeholder = 'yyyy-mm-dd HH:mm',
    this.helperText,
    this.errorText,
    this.validation,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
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
  final bool enabled;
  final bool readOnly;
  final bool autofocus;

  DateTime? _parse(String value) {
    if (value.trim().isEmpty) return null;
    return DateTime.tryParse(value.trim().replaceFirst(' ', 'T'));
  }

  @override
  Widget build(BuildContext context) => LumenTextField(
        controller: controller,
        focusNode: focusNode,
        label: label,
        showLabel: showLabel,
        showDecoration: showDecoration,
        placeholder: placeholder,
        helperText: helperText,
        errorText: errorText,
        validation: validation,
        onChanged:
            onChanged == null ? null : (value) => onChanged!(_parse(value)),
        onSubmitted:
            onSubmitted == null ? null : (value) => onSubmitted!(_parse(value)),
        keyboardType: TextInputType.datetime,
        enabled: enabled,
        readOnly: readOnly,
        autofocus: autofocus,
      );
}
