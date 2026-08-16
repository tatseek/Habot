import 'dart:convert';
import 'package:crypto/crypto.dart';

class HashUtils {
  HashUtils._();

  static String generateLogicHash({
    required String predecessorId,
    required String lsaId,
    required String parentConsentCode,
    required String timestampUtc,
  }) {
    final canonical = '$predecessorId|$lsaId|$parentConsentCode|$timestampUtc';
    final bytes = utf8.encode(canonical);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
