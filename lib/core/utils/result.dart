/// A discriminated union that represents either a successful value or a failure.
sealed class Result<T> {
  const Result();

  /// Convenience factory for a success value.
  factory Result.success(T data) = Success<T>;

  /// Convenience factory for a failure.
  factory Result.failure(String message, [int? statusCode]) =
      Failure<T>;
}

/// Represents a successful computation carrying [data].
final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

/// Represents a failed computation carrying a human-readable [message] and an
/// optional HTTP [statusCode].
final class Failure<T> extends Result<T> {
  const Failure(this.message, [this.statusCode]);

  final String message;
  final int? statusCode;
}

// ---------------------------------------------------------------------------
// Extension helpers
// ---------------------------------------------------------------------------

extension ResultX<T> on Result<T> {
  /// `true` when this is a [Success].
  bool get isSuccess => this is Success<T>;

  /// `true` when this is a [Failure].
  bool get isFailure => this is Failure<T>;

  /// The payload if this is a [Success]; otherwise `null`.
  T? get data {
    final self = this;
    return self is Success<T> ? self.data : null;
  }

  /// The error message if this is a [Failure]; otherwise `null`.
  String? get errorMessage {
    final self = this;
    return self is Failure<T> ? self.message : null;
  }
}
