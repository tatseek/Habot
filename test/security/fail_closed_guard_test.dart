import 'package:flutter_test/flutter_test.dart';
import 'package:habot_flutter_assignment/core/errors/app_exceptions.dart';
import 'package:habot_flutter_assignment/core/security/fail_closed_guard.dart';

void main() {
  group('FailClosedGuard', () {
    test('does not throw when result is valid', () {
      const result = ValidationResult.valid();
      expect(() => FailClosedGuard.enforce(result), returnsNormally);
    });

    test('throws LineageException when lineage is missing', () {
      const result = ValidationResult.invalid(
        'Missing predecessor_id',
        ValidationFailureReason.lineageMissing,
      );
      expect(() => FailClosedGuard.enforce(result), throwsA(isA<LineageException>()));
    });

    test('throws LineageException when lineage is invalid', () {
      const result = ValidationResult.invalid(
        'Invalid predecessor_id',
        ValidationFailureReason.lineageInvalid,
      );
      expect(() => FailClosedGuard.enforce(result), throwsA(isA<LineageException>()));
    });

    test('throws FailClosedException when required field is missing', () {
      const result = ValidationResult.invalid(
        'Required field missing',
        ValidationFailureReason.requiredFieldMissing,
      );
      expect(() => FailClosedGuard.enforce(result), throwsA(isA<FailClosedException>()));
    });

    test('throws FailClosedException when required field is invalid', () {
      const result = ValidationResult.invalid(
        'Required field invalid',
        ValidationFailureReason.requiredFieldInvalid,
      );
      expect(() => FailClosedGuard.enforce(result), throwsA(isA<FailClosedException>()));
    });

    test('API is never called when guard throws', () {
      bool apiWasCalled = false;

      const result = ValidationResult.invalid(
        'Missing predecessor_id',
        ValidationFailureReason.lineageMissing,
      );

      try {
        FailClosedGuard.enforce(result);
        apiWasCalled = true;
      } on LineageException {
        // expected
      }

      expect(apiWasCalled, isFalse);
    });
  });
}
