import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../button/lumen_button.dart';
import '../text_field/lumen_text_field.dart';

/// A text field with an accessible password visibility toggle.
class LumenPasswordField extends StatefulWidget {
  const LumenPasswordField({
    this.controller,
    this.focusNode,
    this.label = 'Password',
    this.showLabel = true,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.enabled = true,
    this.autofocus = false,
    this.showDecoration = true,
    this.showPasswordLabel = 'Show password',
    this.hidePasswordLabel = 'Hide password',
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String label;
  final bool showLabel;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final bool enabled;
  final bool autofocus;
  final bool showDecoration;
  final String showPasswordLabel;
  final String hidePasswordLabel;

  @override
  State<LumenPasswordField> createState() => _LumenPasswordFieldState();
}

class _LumenPasswordFieldState extends State<LumenPasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return LumenTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      label: widget.label,
      showLabel: widget.showLabel,
      showDecoration: widget.showDecoration,
      placeholder: widget.placeholder,
      helperText: widget.helperText,
      errorText: widget.errorText,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: widget.textInputAction,
      obscureText: _obscured,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      suffix: LumenButton(
        onPressed: widget.enabled
            ? () => setState(() => _obscured = !_obscured)
            : null,
        variant: LumenButtonVariant.ghost,
        size: LumenButtonSize.small,
        child: Text(
          _obscured ? widget.showPasswordLabel : widget.hidePasswordLabel,
        ),
      ),
    );
  }
}
