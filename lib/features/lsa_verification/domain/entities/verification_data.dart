class VerificationData {
  const VerificationData({
    required this.lsaId,
    required this.parentConsentCode,
    required this.predecessorId,
  });

  final String lsaId;
  final String parentConsentCode;
  final String? predecessorId;

  VerificationData copyWith({
    String? lsaId,
    String? parentConsentCode,
    String? predecessorId,
  }) {
    return VerificationData(
      lsaId: lsaId ?? this.lsaId,
      parentConsentCode: parentConsentCode ?? this.parentConsentCode,
      predecessorId: predecessorId ?? this.predecessorId,
    );
  }
}
