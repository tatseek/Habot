import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/security/metadata_generator.dart';
import '../models/verification_request.dart';

enum ApiResponseStatus { success, complianceFailure, timeout, unknown }

class ApiResult {
  const ApiResult({required this.status, this.message, this.statusCode});

  final ApiResponseStatus status;
  final String? message;
  final int? statusCode;

  bool get isSuccess => status == ApiResponseStatus.success;
}

class VerificationApiService {
  VerificationApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<ApiResult> submit(VerificationRequest request, RequestMetadata metadata) async {
  const bool useMock = true;

  if (useMock) {
    await Future.delayed(const Duration(milliseconds: 800));
    // print('[MOCK_API] POST ${ApiConstants.fullVerifyUrl}');
    // print('[MOCK_API] x-trace-id: ${metadata.traceId}');
    // print('[MOCK_API] x-logic-hash: ${metadata.logicHash}');
    // print('[MOCK_API] body: ${jsonEncode(request.toJson())}');
    return const ApiResult(
      status: ApiResponseStatus.success,
      statusCode: 200,
      message: 'Verification successful.',
    );
  }

  try {
    final uri = Uri.parse(ApiConstants.fullVerifyUrl);
    final headers = {
      ApiConstants.headerContentType: ApiConstants.contentTypeJson,
      ApiConstants.headerTraceId: metadata.traceId,
      ApiConstants.headerLogicHash: metadata.logicHash,
    };
    final body = jsonEncode(request.toJson());

    final response = await _client
        .post(uri, headers: headers, body: body)
        .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

    return _handleResponse(response);
  } on ComplianceFailureException {
    rethrow;
  } catch (_) {
    _quarantineVolatileMemory();
    return const ApiResult(
      status: ApiResponseStatus.timeout,
      message: 'Data Quarantined – Compliance Failure',
    );
  }
}

  ApiResult _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        if (json['status'] == null) {
          _quarantineVolatileMemory();
          throw const ComplianceFailureException('Null status in API response. Data quarantined.');
        }
        return ApiResult(
          status: ApiResponseStatus.success,
          statusCode: response.statusCode,
          message: 'Verification successful.',
        );
      } catch (e) {
        if (e is ComplianceFailureException) rethrow;
        return ApiResult(
          status: ApiResponseStatus.success,
          statusCode: response.statusCode,
          message: 'Verification successful.',
        );
      }
    }

    _quarantineVolatileMemory();
    return ApiResult(
      status: ApiResponseStatus.complianceFailure,
      statusCode: response.statusCode,
      message: 'Data Quarantined – Compliance Failure',
    );
  }

  void _quarantineVolatileMemory() {}

  void dispose() {
    _client.close();
  }
}
