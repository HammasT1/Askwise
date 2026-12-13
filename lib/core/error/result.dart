import 'dart:async';

import 'exception_mapper.dart';
import 'failure.dart';

/// Value used where a successful result carries no data.
final class Unit {
  const Unit._();

  @override
  String toString() => 'unit';
}

const unit = Unit._();

/// Outcome of an operation that can fail in an expected way.
///
/// Every async boundary between layers returns a [Result] instead of throwing.
sealed class Result<T> {
  const Result();

  /// Runs [body] and converts any thrown error into an [Err].
  ///
  /// [onError] lets callers pick a more specific failure than the default
  /// [ExceptionMapper] mapping (e.g. local data sources map to storage).
  static Future<Result<T>> guard<T>(
    Future<T> Function() body, {
    Failure Function(Object error, StackTrace stackTrace)? onError,
  }) async {
    try {
      return Ok(await body());
    } catch (error, stackTrace) {
      return Err(
        onError?.call(error, stackTrace) ??
            ExceptionMapper.map(error, stackTrace),
      );
    }
  }

  bool get isOk => this is Ok<T>;
  bool get isErr => this is Err<T>;

  T? get valueOrNull => switch (this) {
    Ok(:final value) => value,
    Err() => null,
  };

  Failure? get failureOrNull => switch (this) {
    Ok() => null,
    Err(:final failure) => failure,
  };

  R fold<R>(R Function(T value) onOk, R Function(Failure failure) onErr) =>
      switch (this) {
        Ok(:final value) => onOk(value),
        Err(:final failure) => onErr(failure),
      };

  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Ok(:final value) => Ok(transform(value)),
    Err(:final failure) => Err(failure),
  };

  Future<Result<R>> flatMap<R>(
    Future<Result<R>> Function(T value) transform,
  ) async => switch (this) {
    Ok(:final value) => transform(value),
    Err(:final failure) => Err(failure),
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;

  @override
  bool operator ==(Object other) => other is Ok<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Ok($value)';
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) => other is Err<T> && other.failure == failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'Err($failure)';
}

extension ResultStreamX<T> on Stream<T> {
  /// Wraps each event in [Ok] and turns stream errors into [Err] events, so
  /// listeners never see a raw exception.
  Stream<Result<T>> asResult({
    Failure Function(Object error, StackTrace stackTrace)? onError,
  }) => transform(
    StreamTransformer<T, Result<T>>.fromHandlers(
      handleData: (data, sink) => sink.add(Ok(data)),
      handleError: (error, stackTrace, sink) => sink.add(
        Err(
          onError?.call(error, stackTrace) ??
              ExceptionMapper.map(error, stackTrace),
        ),
      ),
    ),
  );
}
