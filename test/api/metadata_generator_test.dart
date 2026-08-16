import 'package:flutter_test/flutter_test.dart';
import 'package:habot_flutter_assignment/core/security/metadata_generator.dart';

void main() {
  group('MetadataGenerator', () {
    test('generates a non-empty traceId', () {
      final metadata = MetadataGenerator.generate(
        predecessorId: 'PRED-9982-XYZ',
        lsaId: 'LSA-7049',
        parentConsentCode: 'PCC-2026-9901',
      );

      expect(metadata.traceId, isNotEmpty);
    });

    test('traceId is a valid UUID v4 format', () {
      final metadata = MetadataGenerator.generate(
        predecessorId: 'PRED-9982-XYZ',
        lsaId: 'LSA-7049',
        parentConsentCode: 'PCC-2026-9901',
      );

      final uuidPattern = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        caseSensitive: false,
      );
      expect(uuidPattern.hasMatch(metadata.traceId), isTrue);
    });

    test('generates a non-empty logicHash', () {
      final metadata = MetadataGenerator.generate(
        predecessorId: 'PRED-9982-XYZ',
        lsaId: 'LSA-7049',
        parentConsentCode: 'PCC-2026-9901',
      );

      expect(metadata.logicHash, isNotEmpty);
    });

    test('logicHash is a valid SHA-256 hex string (64 chars)', () {
      final metadata = MetadataGenerator.generate(
        predecessorId: 'PRED-9982-XYZ',
        lsaId: 'LSA-7049',
        parentConsentCode: 'PCC-2026-9901',
      );

      expect(metadata.logicHash.length, equals(64));
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(metadata.logicHash), isTrue);
    });

    test('two calls produce different traceIds', () {
      final m1 = MetadataGenerator.generate(
        predecessorId: 'PRED-9982-XYZ',
        lsaId: 'LSA-7049',
        parentConsentCode: 'PCC-2026-9901',
      );
      final m2 = MetadataGenerator.generate(
        predecessorId: 'PRED-9982-XYZ',
        lsaId: 'LSA-7049',
        parentConsentCode: 'PCC-2026-9901',
      );

      expect(m1.traceId, isNot(equals(m2.traceId)));
    });

    test('timestampUtc is a valid ISO 8601 UTC string', () {
      final metadata = MetadataGenerator.generate(
        predecessorId: 'PRED-9982-XYZ',
        lsaId: 'LSA-7049',
        parentConsentCode: 'PCC-2026-9901',
      );

      expect(() => DateTime.parse(metadata.timestampUtc), returnsNormally);
      expect(metadata.timestampUtc.endsWith('Z'), isTrue);
    });
  });
}
