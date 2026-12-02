import '../error/failure.dart';

/// The outcome of an operation that can fail in an expected way.
///
/// Repositories and use cases return a [Result] instead of throwing, so
/// callers are forced by the type system to handle the failure path.
sealed class Result<T> {
  const Result();

  bool get isOk => this is Ok<T>;

  /// The value, or `null` when this is an [Err].
  T? get valueOrNull => switch (this) {
        Ok<T>(:final value) => value,
        Err<T>() => null,
      };

  /// The failure, or `null` when this is an [Ok].
  Failure? get failureOrNull => switch (this) {
        Ok<T>() => null,
        Err<T>(:final failure) => failure,
      };

  R fold<R>({
    required R Function(Failure failure) err,
    required R Function(T value) ok,
  }) =>
      switch (this) {
        Ok<T>(:final value) => ok(value),
        Err<T>(:final failure) => err(failure),
      };

  Result<R> map<R>(R Function(T value) transform) => switch (this) {
        Ok<T>(:final value) => Ok(transform(value)),
        Err<T>(:final failure) => Err(failure),
      };

  /// Chains another fallible async step that runs only on success.
  Future<Result<R>> flatMap<R>(Future<Result<R>> Function(T value) next) async =>
      switch (this) {
        Ok<T>(:final value) => next(value),
        Err<T>(:final failure) => Err<R>(failure),
      };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
