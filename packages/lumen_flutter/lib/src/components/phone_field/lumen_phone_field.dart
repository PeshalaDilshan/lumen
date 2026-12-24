import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_validation.dart';
import '../text_field/lumen_text_field.dart';

/// A phone input with caller-owned formatting and a normalized callback value.
/// The callback receives digits and an optional leading `+`; no locale is
/// assumed and the user's visible text is never rewritten.
class LumenPhoneField extends StatelessWidget {
  const LumenPhoneField({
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
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;

  String _normalize(String value) => value.replaceAll(RegExp(r'[^0-9+]'), '');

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
            onChanged == null ? null : (value) => onChanged!(_normalize(value)),
        onSubmitted: onSubmitted == null
            ? null
            : (value) => onSubmitted!(_normalize(value)),
        keyboardType: TextInputType.phone,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ()-]')),
        ],
        enabled: enabled,
        readOnly: readOnly,
        autofocus: autofocus,
      );
}
