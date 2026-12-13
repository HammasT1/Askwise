import 'dart:async';

import 'package:dio/dio.dart';

import 'exceptions.dart';
import 'failure.dart';

/// Converts thrown exceptions from any layer into [Failure] values.
abstract final class ExceptionMapper {
  static Failure map(Object error, [StackTrace? stackTrace]) => switch (error) {
    Failure() => error,
    DioException() => _fromDio(error),
    AiStreamException() => _fromStatus(error.statusCode, error.message, error),
    StorageException() => StorageFailure(error.message, error),
    TimeoutException() => NetworkFailure('Request timed out', error),
    FormatException() => UnknownFailure('Malformed response', error),
    _ => UnknownFailure(null, error),
  };

  static Failure _fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.cancel:
        return const CancelledFailure();
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return NetworkFailure('Connection timed out', error);
      case DioExceptionType.connectionError:
        return NetworkFailure('Could not reach the server', error);
      case DioExceptionType.badCertificate:
        return NetworkFailure('Untrusted server certificate', error);
      case DioExceptionType.badResponse:
        final response = error.response;
        return _fromStatus(
          response?.statusCode,
          _extractMessage(response?.data),
          error,
          retryAfter: parseRetryAfter(response?.headers.value('retry-after')),
        );
      case DioExceptionType.unknown:
        final inner = error.error;
        if (inner is AiStreamException) return map(inner);
        // Socket errors land here on native platforms; dart:io is not
        // imported so the mapper stays web-compatible.
        if (inner != null && '${inner.runtimeType}'.contains('Socket')) {
          return NetworkFailure('Could not reach the server', error);
        }
        return UnknownFailure(null, error);
    }
  }

  static Failure _fromStatus(
    int? status,
    String? message,
    Object cause, {
    Duration? retryAfter,
  }) => switch (status) {
    401 || 403 => UnauthorizedFailure(message, cause),
    429 => RateLimitFailure(
      message: message,
      retryAfter: retryAfter,
      cause: cause,
    ),
    final int s when s >= 500 => ServerFailure(
      message: message,
      statusCode: s,
      cause: cause,
    ),
    final int s => ServerFailure(message: message, statusCode: s, cause: cause),
    null => UnknownFailure(message, cause),
  };

  /// Pulls a human-readable message out of an OpenAI-style error body.
  /// Stream bodies are not read (they may be huge or already consumed).
  static String? _extractMessage(Object? data) {
    if (data is Map) {
      final err = data['error'];
      if (err is Map && err['message'] is String) {
        return err['message'] as String;
      }
      if (data['message'] is String) return data['message'] as String;
    }
    return null;
  }

  /// Parses a `Retry-After` header given in seconds.
  static Duration? parseRetryAfter(String? value) {
    final seconds = int.tryParse(value?.trim() ?? '');
    return seconds == null ? null : Duration(seconds: seconds);
  }
}
