import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/security/fail_closed_guard.dart';
import '../../../../core/security/metadata_generator.dart';
import '../../data/models/verification_request.dart';
import '../../data/services/verification_api_service.dart';
import '../../domain/entities/verification_data.dart';
import '../../domain/validators/verification_validator.dart';

enum SubmissionStatus { idle, processing, success, quarantined }

class SubmissionResult {
  const SubmissionResult({required this.status, required this.message});

  final SubmissionStatus status;
  final String message;
}

class VerificationController {
  VerificationController({
    VerificationValidator? validator,
    VerificationApiService? apiService,
  })  : _validator = validator ?? VerificationValidator(),
        _apiService = apiService ?? VerificationApiService();

  final VerificationValidator _validator;
  final VerificationApiService _apiService;

  Future<SubmissionResult> submit(VerificationData data) async {
    final validationResult = _validator.validate(data);

    try {
      FailClosedGuard.enforce(validationResult);
    } on LineageException catch (e) {
      return SubmissionResult(
        status: SubmissionStatus.quarantined,
        message: e.message,
      );
    } on FailClosedException catch (e) {
      return SubmissionResult(
        status: SubmissionStatus.quarantined,
        message: e.message,
      );
    }

    final metadata = MetadataGenerator.generate(
      predecessorId: data.predecessorId!,
      lsaId: data.lsaId,
      parentConsentCode: data.parentConsentCode,
    );

    final request = VerificationRequest(
      predecessorId: data.predecessorId!,
      lsaId: data.lsaId,
      parentConsentCode: data.parentConsentCode,
      timestampUtc: metadata.timestampUtc,
    );

    try {
      final apiResult = await _apiService.submit(request, metadata);

      if (apiResult.isSuccess) {
        return const SubmissionResult(
          status: SubmissionStatus.success,
          message: 'Verification successful.',
        );
      }

      return SubmissionResult(
        status: SubmissionStatus.quarantined,
        message: apiResult.message ?? 'Data Quarantined – Compliance Failure',
      );
    } on ComplianceFailureException catch (e) {
      return SubmissionResult(
        status: SubmissionStatus.quarantined,
        message: e.message,
      );
    } catch (_) {
      return const SubmissionResult(
        status: SubmissionStatus.quarantined,
        message: 'Data Quarantined – Compliance Failure',
      );
    }
  }

  void dispose() {
    _apiService.dispose();
  }
}
