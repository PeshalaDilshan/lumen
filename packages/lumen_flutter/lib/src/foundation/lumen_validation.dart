/// The result of validating one Lumen control or field.
///
/// A valid result has no message. An invalid result requires a user-facing
/// message and may include an application-owned code for mapping or logging.
class LumenValidationResult {
  const LumenValidationResult._({
    required this.isValid,
    this.message,
    this.code,
  });

  /// Creates a successful validation result.
  const LumenValidationResult.valid() : this._(isValid: true);

  /// Creates a failed validation result with a user-facing message.
  const LumenValidationResult.invalid(String message, {String? code})
      : this._(isValid: false, message: message, code: code);

  /// Whether the value passed validation.
  final bool isValid;

  /// The message to show and announce when validation failed.
  final String? message;

  /// An optional application-owned identifier for the validation failure.
  final String? code;
}
