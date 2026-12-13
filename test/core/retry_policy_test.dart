import 'dart:convert';
import 'dart:typed_data';

import 'package:askwise_ai/core/network/dio_client.dart';
import 'package:askwise_ai/core/network/interceptors.dart';
import 'package:askwise_ai/core/network/retry_policy.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException err(DioExceptionType type, {int? status, String? retryAfter}) {
  final o = RequestOptions(path: '/x');
  return DioException(
    requestOptions: o,
    type: type,
    response: status == null
        ? null
        : Response<void>(
            requestOptions: o,
            statusCode: status,
            headers: Headers.fromMap({
              if (retryAfter != null) 'retry-after': [retryAfter],
            }),
          ),
  );
}

/// Serves queued status codes and records each request.
class QueueAdapter implements HttpClientAdapter {
  QueueAdapter(this.statuses);

  final List<int> statuses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final status = statuses.removeAt(0);
    return ResponseBody.fromString(
      jsonEncode({'ok': status}),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('RetryPolicy.delayFor', () {
    final policy = RetryPolicy(jitter: 0);

    test('grows exponentially from the base delay', () {
      expect(policy.delayFor(0), const Duration(milliseconds: 500));
      expect(policy.delayFor(1), const Duration(milliseconds: 1000));
      expect(policy.delayFor(2), const Duration(milliseconds: 2000));
    });

    test('is capped at maxDelay', () {
      expect(policy.delayFor(10), const Duration(seconds: 8));
    });

    test('honours Retry-After, capped at maxDelay', () {
      expect(
        policy.delayFor(0, retryAfter: const Duration(seconds: 3)),
        const Duration(seconds: 3),
      );
      expect(
        policy.delayFor(0, retryAfter: const Duration(minutes: 5)),
        const Duration(seconds: 8),
      );
    });

    test('jitter stays within the configured band', () {
      final jittered = RetryPolicy(jitter: 0.2);
      for (var i = 0; i < 50; i++) {
        final ms = jittered.delayFor(1).inMilliseconds;
        expect(ms, inInclusiveRange(800, 1200));
      }
    });
  });

  group('RetryPolicy.shouldRetry', () {
    final policy = RetryPolicy(maxRetries: 2);

    test('retries transient transport errors', () {
      expect(
        policy.shouldRetry(err(DioExceptionType.connectionError), 0),
        isTrue,
      );
      expect(
        policy.shouldRetry(err(DioExceptionType.connectionTimeout), 0),
        isTrue,
      );
      expect(policy.shouldRetry(err(DioExceptionType.sendTimeout), 0), isTrue);
    });

    test('retries retryable statuses only', () {
      for (final s in [408, 429, 500, 502, 503, 504]) {
        expect(
          policy.shouldRetry(err(DioExceptionType.badResponse, status: s), 0),
          isTrue,
          reason: '$s',
        );
      }
      for (final s in [400, 401, 403, 404]) {
        expect(
          policy.shouldRetry(err(DioExceptionType.badResponse, status: s), 0),
          isFalse,
          reason: '$s',
        );
      }
    });

    test('never retries cancellation, receive timeouts or unknown errors', () {
      expect(policy.shouldRetry(err(DioExceptionType.cancel), 0), isFalse);
      expect(
        policy.shouldRetry(err(DioExceptionType.receiveTimeout), 0),
        isFalse,
      );
      expect(policy.shouldRetry(err(DioExceptionType.unknown), 0), isFalse);
    });

    test('stops after maxRetries', () {
      expect(
        policy.shouldRetry(err(DioExceptionType.connectionError), 2),
        isFalse,
      );
      expect(
        RetryPolicy.none().shouldRetry(
          err(DioExceptionType.connectionError),
          0,
        ),
        isFalse,
      );
    });

    test('reads Retry-After', () {
      expect(
        policy.retryAfterOf(
          err(DioExceptionType.badResponse, status: 429, retryAfter: '2'),
        ),
        const Duration(seconds: 2),
      );
    });
  });

  group('RetryInterceptor', () {
    Dio build(
      QueueAdapter adapter,
      List<Duration> sleeps, {
      int maxRetries = 3,
    }) {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      dio.interceptors.add(
        RetryInterceptor(
          dio: dio,
          policy: RetryPolicy(maxRetries: maxRetries, jitter: 0),
          sleep: (d) async => sleeps.add(d),
        ),
      );
      return dio;
    }

    test('retries until success with exponential backoff', () async {
      final adapter = QueueAdapter([503, 502, 200]);
      final sleeps = <Duration>[];
      final res = await build(adapter, sleeps).get<Object?>('/models');
      expect(res.statusCode, 200);
      expect(adapter.requests, hasLength(3));
      expect(sleeps, [
        const Duration(milliseconds: 500),
        const Duration(seconds: 1),
      ]);
    });

    test('gives up after maxRetries and surfaces the error', () async {
      final adapter = QueueAdapter([500, 500, 500]);
      final dio = build(adapter, [], maxRetries: 2);
      await expectLater(
        dio.get<Object?>('/x'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'status',
            500,
          ),
        ),
      );
      expect(adapter.requests, hasLength(3));
    });

    test('does not retry non-retryable statuses', () async {
      final adapter = QueueAdapter([401]);
      await expectLater(
        build(adapter, []).get<Object?>('/x'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('cancelling during backoff aborts with a cancel error', () async {
      final adapter = QueueAdapter([503, 200]);
      final token = CancelToken();
      final dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(
        RetryInterceptor(
          dio: dio,
          policy: RetryPolicy(jitter: 0),
          sleep: (_) async {
            token.cancel('stop');
            await Future<void>.delayed(const Duration(milliseconds: 10));
          },
        ),
      );
      await expectLater(
        dio.get<Object?>('https://example.test/x', cancelToken: token),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      expect(adapter.requests, hasLength(1));
    });
  });

  group('createDioClient', () {
    test('adds the bearer token at send time and logs safely', () async {
      final adapter = QueueAdapter([200]);
      var key = 'first';
      final dio = createDioClient(
        baseUrl: 'https://example.test/v1',
        apiKey: () => key,
        enableLogging: true,
        adapter: adapter,
      );
      key = 'second';
      await dio.get<Object?>('/models');
      expect(adapter.requests.single.headers['Authorization'], 'Bearer second');
      expect(dio.options.headers.containsKey('Authorization'), isFalse);
    });

    test('omits the header when no key is set', () async {
      final adapter = QueueAdapter([200]);
      final dio = createDioClient(
        baseUrl: 'https://example.test',
        apiKey: () => null,
        enableLogging: false,
        adapter: adapter,
      );
      await dio.get<Object?>('/x');
      expect(
        adapter.requests.single.headers.containsKey('Authorization'),
        isFalse,
      );
    });

    test('logging interceptor passes errors through', () async {
      final adapter = QueueAdapter([404]);
      final dio = createDioClient(
        baseUrl: 'https://example.test',
        enableLogging: true,
        adapter: adapter,
      );
      await expectLater(dio.get<Object?>('/x'), throwsA(isA<DioException>()));
    });
  });

  test('SafeLogInterceptor is an Interceptor', () {
    expect(SafeLogInterceptor(), isA<Interceptor>());
  });
}
