import '../errors/app_exceptions.dart';

enum ValidationFailureReason {
  lineageMissing,
  lineageInvalid,
  requiredFieldMissing,
  requiredFieldInvalid,
}

class ValidationResult {
  const ValidationResult.valid() : isValid = true, reason = null, failureReason = null;
  const ValidationResult.invalid(String this.reason, this.failureReason) : isValid = false;

  final bool isValid;
  final String? reason;
  final ValidationFailureReason? failureReason;
}

class FailClosedGuard {
  FailClosedGuard._();

  static void enforce(ValidationResult result) {
    if (result.isValid) return;

    switch (result.failureReason) {
      case ValidationFailureReason.lineageMissing:
      case ValidationFailureReason.lineageInvalid:
        throw LineageException(result.reason ?? 'Lineage validation failed.');
      case ValidationFailureReason.requiredFieldMissing:
      case ValidationFailureReason.requiredFieldInvalid:
        throw FailClosedException(result.reason ?? 'Required field validation failed.');
      case null:
        throw FailClosedException(result.reason ?? 'Validation failed.');
    }
  }
}
