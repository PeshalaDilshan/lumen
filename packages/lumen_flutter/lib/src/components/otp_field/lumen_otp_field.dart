import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../text_field/lumen_text_field.dart';

/// A numeric one-time-code field with digit and length input constraints.
class LumenOtpField extends StatelessWidget {
  const LumenOtpField({
    this.controller,
    this.focusNode,
    this.codeLength = 6,
    this.label = 'Verification code',
    this.showLabel = true,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.enabled = true,
    this.autofocus = false,
    this.showDecoration = true,
    super.key,
  }) : assert(codeLength > 0);

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final int codeLength;
  final String label;
  final bool showLabel;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final bool autofocus;
  final bool showDecoration;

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
      onChanged: onChanged,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(codeLength),
      ],
      enabled: enabled,
      autofocus: autofocus,
    );
  }
}
