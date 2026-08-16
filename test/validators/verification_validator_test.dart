import 'package:flutter_test/flutter_test.dart';
import 'package:habot_flutter_assignment/core/security/fail_closed_guard.dart';
import 'package:habot_flutter_assignment/features/lsa_verification/domain/entities/verification_data.dart';
import 'package:habot_flutter_assignment/features/lsa_verification/domain/validators/verification_validator.dart';

void main() {
  late VerificationValidator validator;

  setUp(() {
    validator = VerificationValidator();
  });

  group('Case 1 – Valid Submission', () {
    test('returns valid when all fields are correct', () {
      final data = VerificationData(
        lsaId: 'LSA-7049',
        parentConsentCode: 'PCC-2026-9901',
        predecessorId: 'PRED-9982-XYZ',
      );

      final result = validator.validate(data);

      expect(result.isValid, isTrue);
    });
  });

  group('Case 2 – Missing Lineage', () {
    test('fails when predecessorId is null', () {
      final data = VerificationData(
        lsaId: 'LSA-7049',
        parentConsentCode: 'PCC-2026-9901',
        predecessorId: null,
      );

      final result = validator.validate(data);

      expect(result.isValid, isFalse);
      expect(result.failureReason, ValidationFailureReason.lineageMissing);
    });

    test('fails when predecessorId is empty string', () {
      final data = VerificationData(
        lsaId: 'LSA-7049',
        parentConsentCode: 'PCC-2026-9901',
        predecessorId: '',
      );

      final result = validator.validate(data);

      expect(result.isValid, isFalse);
      expect(result.failureReason, ValidationFailureReason.lineageMissing);
    });

    test('fails when predecessorId does not start with PRED-', () {
      final data = VerificationData(
        lsaId: 'LSA-7049',
        parentConsentCode: 'PCC-2026-9901',
        predecessorId: 'INVALID-ID',
      );

      final result = validator.validate(data);

      expect(result.isValid, isFalse);
      expect(result.failureReason, ValidationFailureReason.lineageInvalid);
    });
  });

  group('Case 3 – Fail-Closed on Required Fields', () {
    test('fails when lsaId is empty', () {
      final data = VerificationData(
        lsaId: '',
        parentConsentCode: 'PCC-2026-9901',
        predecessorId: 'PRED-9982-XYZ',
      );

      final result = validator.validate(data);

      expect(result.isValid, isFalse);
      expect(result.failureReason, ValidationFailureReason.requiredFieldMissing);
    });

    test('fails when parentConsentCode is empty', () {
      final data = VerificationData(
        lsaId: 'LSA-7049',
        parentConsentCode: '',
        predecessorId: 'PRED-9982-XYZ',
      );

      final result = validator.validate(data);

      expect(result.isValid, isFalse);
      expect(result.failureReason, ValidationFailureReason.requiredFieldMissing);
    });

    test('fails when parentConsentCode has invalid format', () {
      final data = VerificationData(
        lsaId: 'LSA-7049',
        parentConsentCode: 'WRONG-FORMAT',
        predecessorId: 'PRED-9982-XYZ',
      );

      final result = validator.validate(data);

      expect(result.isValid, isFalse);
      expect(result.failureReason, ValidationFailureReason.requiredFieldInvalid);
    });
  });
}
