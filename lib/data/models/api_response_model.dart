class ApiResponse<T> {
  final int status;
  final String message;
  final T? data;

  ApiResponse({
    required this.status,
    required this.message,
    this.data,
  });

  bool get isSuccess => status >= 200 && status < 300;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json, {
    required T Function(dynamic) fromJsonT,
  }) {
    return ApiResponse<T>(
      status: json['status'] as int? ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }

  /// For notification-style responses where the envelope uses
  /// {"success": bool, "data": T} instead of the standard envelope.
  factory ApiResponse.fromNotificationJson(
    Map<String, dynamic> json, {
    required T Function(dynamic) fromJsonT,
  }) {
    return ApiResponse<T>(
      status: (json['success'] as bool? ?? false) ? 200 : 400,
      message: json['message'] as String? ?? '',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      if (data != null) 'data': data,
    };
  }

  @override
  String toString() => 'ApiResponse(status: $status, message: $message)';
}

/// Represents a validation error response with field-level errors.
class ApiValidationResponse {
  final int status;
  final String message;
  final Map<String, List<String>> errors;

  ApiValidationResponse({
    required this.status,
    required this.message,
    this.errors = const {},
  });

  factory ApiValidationResponse.fromJson(Map<String, dynamic> json) {
    final rawErrors = json['errors'] as Map<String, dynamic>? ?? {};
    final errors = rawErrors.map<String, List<String>>(
      (key, value) => MapEntry(
        key,
        (value as List<dynamic>).map((e) => e.toString()).toList(),
      ),
    );
    return ApiValidationResponse(
      status: json['status'] as int? ?? 422,
      message: json['message'] as String? ?? 'Validation error',
      errors: errors,
    );
  }

  bool get hasErrors => errors.isNotEmpty;

  String get errorsSummary =>
      errors.entries.map((e) => '${e.key}: ${e.value.join(', ')}').join('\n');

  @override
  String toString() =>
      'ApiValidationResponse(status: $status, message: $message, errors: $errors)';
}
