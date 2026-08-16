import 'package:uuid/uuid.dart';
import '../utils/hash_utils.dart';

class RequestMetadata {
  const RequestMetadata({
    required this.traceId,
    required this.logicHash,
    required this.timestampUtc,
  });

  final String traceId;
  final String logicHash;
  final String timestampUtc;
}

class MetadataGenerator {
  MetadataGenerator._();

  static final _uuid = const Uuid();

  static RequestMetadata generate({
    required String predecessorId,
    required String lsaId,
    required String parentConsentCode,
  }) {
    final timestamp = DateTime.now().toUtc().toIso8601String();
    final traceId = _uuid.v4();
    final logicHash = HashUtils.generateLogicHash(
      predecessorId: predecessorId,
      lsaId: lsaId,
      parentConsentCode: parentConsentCode,
      timestampUtc: timestamp,
    );

    return RequestMetadata(
      traceId: traceId,
      logicHash: logicHash,
      timestampUtc: timestamp,
    );
  }
}
