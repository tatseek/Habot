class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.habotconnect.com';
  static const String verifyEndpoint = '/v1/compliance/verify';
  static const String fullVerifyUrl = '$baseUrl$verifyEndpoint';

  static const String headerTraceId = 'x-trace-id';
  static const String headerLogicHash = 'x-logic-hash';
  static const String headerContentType = 'Content-Type';
  static const String contentTypeJson = 'application/json';

  static const int timeoutSeconds = 10;
}
