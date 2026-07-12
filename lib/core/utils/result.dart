/// Pattern Result/Either pour une gestion typée des erreurs.
///
/// Permet de retourner soit un succès ([Success]) contenant une valeur,
/// soit une erreur ([Error]) contenant un [Failure].
///
/// Exemple d'utilisation :
/// ```dart
/// final result = await repository.getUser();
/// result.fold(
///   onSuccess: (user) => print(user.name),
///   onError: (failure) => print(failure.message),
/// );
/// ```
library;

import '../errors/failures.dart';

/// Résultat typé d'une opération.
sealed class Result<T> {
  const Result();

  /// Crée un résultat de succès.
  const factory Result.success(T data) = Success<T>;

  /// Crée un résultat d'erreur.
  const factory Result.error(Failure failure) = Error<T>;

  /// Indique si le résultat est un succès.
  bool get isSuccess => this is Success<T>;

  /// Indique si le résultat est une erreur.
  bool get isError => this is Error<T>;

  /// Applique [onSuccess] ou [onError] selon le cas.
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onError,
  });

  /// Transforme la valeur de succès.
  Result<R> map<R>(R Function(T data) transform) {
    return fold(
      onSuccess: (data) => Result<R>.success(transform(data)),
      onError: (failure) => Result<R>.error(failure),
    );
  }

  /// Transforme la valeur de succès en un autre Result (chaînage).
  Result<R> flatMap<R>(Result<R> Function(T data) transform) {
    return fold(
      onSuccess: transform,
      onError: (failure) => Result<R>.error(failure),
    );
  }

  /// Retourne la valeur de succès ou [defaultValue] en cas d'erreur.
  T getOrElse(T defaultValue) {
    return fold(
      onSuccess: (data) => data,
      onError: (_) => defaultValue,
    );
  }

  /// Retourne la valeur de succès ou lève une exception en cas d'erreur.
  T getOrThrow() {
    return fold(
      onSuccess: (data) => data,
      onError: (failure) => throw Exception(failure.message),
    );
  }
}

/// Résultat de succès contenant une valeur.
class Success<T> extends Result<T> {
  final T data;

  const Success(this.data);

  @override
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onError,
  }) {
    return onSuccess(data);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Success<T> &&
              runtimeType == other.runtimeType &&
              data == other.data;

  @override
  int get hashCode => data.hashCode;

  @override
  String toString() => 'Success($data)';
}

/// Résultat d'erreur contenant un [Failure].
class Error<T> extends Result<T> {
  final Failure failure;

  const Error(this.failure);

  @override
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onError,
  }) {
    return onError(failure);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Error<T> &&
              runtimeType == other.runtimeType &&
              failure == other.failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'Error($failure)';
}