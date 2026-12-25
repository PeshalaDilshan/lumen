import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_validation.dart';

/// Application-owned form status and field-level validation store.
class LumenFormController extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  final Map<String, LumenValidationResult> _results = {};

  bool get isSubmitting => _isSubmitting;
  Map<String, LumenValidationResult> get results =>
      Map<String, LumenValidationResult>.unmodifiable(_results);

  void setSubmitting(bool value) {
    if (_isSubmitting == value) return;
    _isSubmitting = value;
    notifyListeners();
  }

  void setResult(String field, LumenValidationResult result) {
    _results[field] = result;
    notifyListeners();
  }

  void clearResult(String field) {
    if (_results.remove(field) != null) notifyListeners();
  }

  void clearResults() {
    if (_results.isEmpty) return;
    _results.clear();
    notifyListeners();
  }

  /// Validates all registered [FormField] descendants.
  bool validate() => formKey.currentState?.validate() ?? false;

  /// Saves all registered [FormField] descendants.
  void save() => formKey.currentState?.save();

  /// Resets all registered [FormField] descendants and stored validation.
  void reset() {
    formKey.currentState?.reset();
    clearResults();
  }
}

/// A semantics and layout boundary for an application-owned form.
class LumenForm extends StatelessWidget {
  const LumenForm({
    required this.child,
    this.controller,
    this.onChanged,
    this.onSubmit,
    this.autovalidateMode = AutovalidateMode.disabled,
    super.key,
  });

  final Widget child;
  final LumenFormController? controller;
  final VoidCallback? onChanged;
  final VoidCallback? onSubmit;
  final AutovalidateMode autovalidateMode;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller?.formKey ?? key,
      autovalidateMode: autovalidateMode,
      onChanged: onChanged,
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.enter &&
              onSubmit != null) {
            onSubmit!();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Semantics(container: true, child: child),
      ),
    );
  }
}
