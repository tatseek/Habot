abstract class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class LineageException extends AppException {
  const LineageException([String message = 'Missing or invalid predecessor_id. Data lineage cannot be established.'])
      : super(message);
}

class ValidationException extends AppException {
  const ValidationException(String message) : super(message);
}

class ComplianceFailureException extends AppException {
  const ComplianceFailureException([String message = 'API compliance failure. Data quarantined.'])
      : super(message);
}

class FailClosedException extends AppException {
  const FailClosedException(String message) : super(message);
}
