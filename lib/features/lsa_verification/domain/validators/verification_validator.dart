import '../../../../core/security/fail_closed_guard.dart';
import '../entities/verification_data.dart';

class VerificationValidator {
  ValidationResult validate(VerificationData data) {
    if (data.predecessorId == null || data.predecessorId!.trim().isEmpty) {
      return const ValidationResult.invalid(
        'predecessor_id is missing. Data lineage cannot be established.',
        ValidationFailureReason.lineageMissing,
      );
    }

    if (!_isValidPredecessorId(data.predecessorId!)) {
      return const ValidationResult.invalid(
        'predecessor_id is invalid. Expected format: PRED-XXXX-XXX.',
        ValidationFailureReason.lineageInvalid,
      );
    }

    if (data.lsaId.trim().isEmpty) {
      return const ValidationResult.invalid(
        'lsa_id is required and cannot be empty.',
        ValidationFailureReason.requiredFieldMissing,
      );
    }

    if (data.parentConsentCode.trim().isEmpty) {
      return const ValidationResult.invalid(
        'parent_consent_code is required and cannot be empty.',
        ValidationFailureReason.requiredFieldMissing,
      );
    }

    if (!_isValidConsentCode(data.parentConsentCode)) {
      return const ValidationResult.invalid(
        'parent_consent_code format is invalid. Expected format: PCC-YYYY-NNNN.',
        ValidationFailureReason.requiredFieldInvalid,
      );
    }

    return const ValidationResult.valid();
  }

  bool _isValidPredecessorId(String value) {
    final trimmed = value.trim();
    return trimmed.isNotEmpty && trimmed.startsWith('PRED-');
  }

  bool _isValidConsentCode(String value) {
    final trimmed = value.trim();
    final pattern = RegExp(r'^PCC-\d{4}-\d{4}$');
    return pattern.hasMatch(trimmed);
  }
}
