/// Base exception for all app-specific errors.
class AppException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const AppException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'AppException: $message (statusCode: $statusCode)';
}

/// Thrown when a network-related error occurs (no connectivity, timeout, etc.).
class NetworkException extends AppException {
  const NetworkException({super.message = 'No internet connection', super.statusCode, super.data});
}

/// Thrown on authentication failures (login, token expiry, etc.).
class AuthException extends AppException {
  const AuthException({super.message = 'Authentication failed', super.statusCode = 401, super.data});
}

/// Thrown when the server returns a 5xx status code.
class ServerException extends AppException {
  const ServerException({super.message = 'Server error', super.statusCode = 500, super.data});
}

/// Thrown when input data fails validation.
class ValidationException extends AppException {
  const ValidationException({super.message = 'Validation failed', super.statusCode = 422, super.data});
}

/// Catch-all for unexpected / unclassified errors.
class ApiException extends AppException {
  const ApiException({super.message = 'An unexpected error occurred', super.statusCode, super.data});
}
