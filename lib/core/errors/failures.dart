/// Base failure class used in the domain/data layers.
///
/// Failures represent error states that have been caught and converted
/// from exceptions so the UI layer can handle them safely.
abstract class Failure {
  final String message;

  const Failure({this.message = 'An error occurred'});

  @override
  String toString() => '$runtimeType: $message';
}

class ServerFailure extends Failure {
  const ServerFailure({super.message = 'Server error occurred'});
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection'});
}

class AuthFailure extends Failure {
  const AuthFailure({super.message = 'Authentication failed'});
}

class ValidationFailure extends Failure {
  const ValidationFailure({super.message = 'Validation failed'});
}

class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Cache error occurred'});
}
