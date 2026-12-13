/// Stable identifiers for failures. Persisted alongside failed messages, so
/// never rename existing values.
enum FailureCode {
  network,
  unauthorized,
  rateLimited,
  server,
  cancelled,
  storage,
  validation,
  unknown;

  static FailureCode fromName(String? name) => FailureCode.values.firstWhere(
    (c) => c.name == name,
    orElse: () => FailureCode.unknown,
  );
}

/// Base type for every expected error that crosses a layer boundary.
///
/// Failures are values: they are returned inside a `Result`, never thrown.
sealed class Failure {
  const Failure(this.message, {this.cause});

  /// Developer-facing description. Never contains secrets.
  final String message;

  /// Original error, kept for diagnostics only.
  final Object? cause;

  FailureCode get code;

  /// Whether retrying the same operation might succeed.
  bool get isRetryable => switch (code) {
    FailureCode.network ||
    FailureCode.rateLimited ||
    FailureCode.server ||
    FailureCode.unknown => true,
    _ => false,
  };

  /// Builds a failure from a persisted [FailureCode].
  static Failure fromCode(FailureCode code, [String? message]) =>
      switch (code) {
        FailureCode.network => NetworkFailure(message),
        FailureCode.unauthorized => UnauthorizedFailure(message),
        FailureCode.rateLimited => RateLimitFailure(message: message),
        FailureCode.server => ServerFailure(message: message),
        FailureCode.cancelled => const CancelledFailure(),
        FailureCode.storage => StorageFailure(message),
        FailureCode.validation => ValidationFailure(message ?? 'Invalid input'),
        FailureCode.unknown => UnknownFailure(message),
      };

  @override
  bool operator ==(Object other) =>
      other is Failure &&
      other.runtimeType == runtimeType &&
      other.message == message;

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @override
  String toString() => '$runtimeType($message)';
}

final class NetworkFailure extends Failure {
  const NetworkFailure([String? message, Object? cause])
    : super(message ?? 'Network unavailable', cause: cause);

  @override
  FailureCode get code => FailureCode.network;
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([String? message, Object? cause])
    : super(message ?? 'Invalid or missing API key', cause: cause);

  @override
  FailureCode get code => FailureCode.unauthorized;
}

final class RateLimitFailure extends Failure {
  const RateLimitFailure({String? message, this.retryAfter, super.cause})
    : super(message ?? 'Rate limit reached');

  final Duration? retryAfter;

  @override
  FailureCode get code => FailureCode.rateLimited;
}

final class ServerFailure extends Failure {
  const ServerFailure({String? message, this.statusCode, super.cause})
    : super(message ?? 'The server returned an error');

  final int? statusCode;

  @override
  FailureCode get code => FailureCode.server;
}

final class CancelledFailure extends Failure {
  const CancelledFailure() : super('Request cancelled');

  @override
  FailureCode get code => FailureCode.cancelled;
}

final class StorageFailure extends Failure {
  const StorageFailure([String? message, Object? cause])
    : super(message ?? 'Local storage error', cause: cause);

  @override
  FailureCode get code => FailureCode.storage;
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);

  @override
  FailureCode get code => FailureCode.validation;
}

final class UnknownFailure extends Failure {
  const UnknownFailure([String? message, Object? cause])
    : super(message ?? 'Something went wrong', cause: cause);

  @override
  FailureCode get code => FailureCode.unknown;
}
