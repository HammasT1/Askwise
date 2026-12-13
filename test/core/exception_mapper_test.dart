import 'dart:async';

import 'package:askwise_ai/core/error/exception_mapper.dart';
import 'package:askwise_ai/core/error/exceptions.dart';
import 'package:askwise_ai/core/error/failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException dio(
  DioExceptionType type, {
  int? status,
  Object? data,
  Map<String, List<String>>? headers,
  Object? error,
}) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: type,
    error: error,
    response: status == null
        ? null
        : Response<Object?>(
            requestOptions: options,
            statusCode: status,
            data: data,
            headers: Headers.fromMap(headers ?? {}),
          ),
  );
}

void main() {
  group('ExceptionMapper', () {
    test('passes failures through unchanged', () {
      const f = RateLimitFailure();
      expect(ExceptionMapper.map(f), same(f));
    });

    test('maps dio transport errors to NetworkFailure', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.transformTimeout,
        DioExceptionType.connectionError,
        DioExceptionType.badCertificate,
      ]) {
        expect(
          ExceptionMapper.map(dio(type)),
          isA<NetworkFailure>(),
          reason: '$type',
        );
      }
    });

    test('maps cancellation', () {
      expect(
        ExceptionMapper.map(dio(DioExceptionType.cancel)),
        isA<CancelledFailure>(),
      );
    });

    test('maps HTTP statuses', () {
      expect(
        ExceptionMapper.map(dio(DioExceptionType.badResponse, status: 401)),
        isA<UnauthorizedFailure>(),
      );
      expect(
        ExceptionMapper.map(dio(DioExceptionType.badResponse, status: 403)),
        isA<UnauthorizedFailure>(),
      );
      expect(
        ExceptionMapper.map(dio(DioExceptionType.badResponse, status: 503)),
        isA<ServerFailure>(),
      );
      final bad = ExceptionMapper.map(
        dio(DioExceptionType.badResponse, status: 400),
      );
      expect(bad, isA<ServerFailure>());
      expect((bad as ServerFailure).statusCode, 400);
    });

    test('429 carries Retry-After and the server message', () {
      final f = ExceptionMapper.map(
        dio(
          DioExceptionType.badResponse,
          status: 429,
          data: {
            'error': {'message': 'Slow down'},
          },
          headers: {
            'retry-after': ['7'],
          },
        ),
      );
      expect(f, isA<RateLimitFailure>());
      expect((f as RateLimitFailure).retryAfter, const Duration(seconds: 7));
      expect(f.message, 'Slow down');
    });

    test('reads top-level message fields', () {
      final f = ExceptionMapper.map(
        dio(
          DioExceptionType.badResponse,
          status: 500,
          data: {'message': 'oops'},
        ),
      );
      expect(f.message, 'oops');
    });

    test('unknown dio errors: socket → network, stream error → mapped, else unknown', () {
      expect(
        ExceptionMapper.map(
          dio(DioExceptionType.unknown, error: const _FakeSocketException()),
        ),
        isA<NetworkFailure>(),
      );
      expect(
        ExceptionMapper.map(
          dio(
            DioExceptionType.unknown,
            error: const AiStreamException('k', statusCode: 401),
          ),
        ),
        isA<UnauthorizedFailure>(),
      );
      expect(
        ExceptionMapper.map(dio(DioExceptionType.unknown)),
        isA<UnknownFailure>(),
      );
    });

    test('maps AiStreamException by status', () {
      expect(
        ExceptionMapper.map(const AiStreamException('x', statusCode: 429)),
        isA<RateLimitFailure>(),
      );
      expect(
        ExceptionMapper.map(const AiStreamException('x')),
        isA<UnknownFailure>(),
      );
    });

    test('maps other exception types', () {
      expect(
        ExceptionMapper.map(const StorageException('x')),
        isA<StorageFailure>(),
      );
      expect(ExceptionMapper.map(TimeoutException('t')), isA<NetworkFailure>());
      expect(
        ExceptionMapper.map(const FormatException('f')),
        isA<UnknownFailure>(),
      );
      expect(ExceptionMapper.map(StateError('s')), isA<UnknownFailure>());
    });

    test('parseRetryAfter', () {
      expect(
        ExceptionMapper.parseRetryAfter(' 12 '),
        const Duration(seconds: 12),
      );
      expect(ExceptionMapper.parseRetryAfter('Wed, 21 Oct 2015'), isNull);
      expect(ExceptionMapper.parseRetryAfter(null), isNull);
    });

    test('exception toStrings are informative', () {
      expect(
        const AiStreamException('m', statusCode: 1, type: 't').toString(),
        contains('m'),
      );
      expect(const StorageException('s').toString(), contains('s'));
    });
  });
}

class _FakeSocketException implements Exception {
  const _FakeSocketException();
}
