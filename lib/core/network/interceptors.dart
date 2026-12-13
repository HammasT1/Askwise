import 'dart:async';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import 'retry_policy.dart';

typedef Sleeper = Future<void> Function(Duration duration);

/// Retries failed requests according to a [RetryPolicy].
///
/// Waiting is cancellable: if the request's [CancelToken] fires during the
/// backoff the retry is abandoned and the cancellation propagates.
final class RetryInterceptor extends Interceptor {
  RetryInterceptor({required this.dio, required this.policy, Sleeper? sleep})
    : _sleep = sleep ?? Future<void>.delayed;

  final Dio dio;
  final RetryPolicy policy;
  final Sleeper _sleep;

  static const String attemptKey = 'askwise_retry_attempt';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra[attemptKey] as int?) ?? 0;

    if (!policy.shouldRetry(err, attempt)) {
      handler.next(err);
      return;
    }

    final delay = policy.delayFor(
      attempt,
      retryAfter: policy.retryAfterOf(err),
    );
    final token = options.cancelToken;
    await Future.any<void>([
      _sleep(delay),
      if (token != null) token.whenCancel.then((_) {}),
    ]);
    if (token?.isCancelled ?? false) {
      handler.next(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          error: token!.cancelError?.error,
        ),
      );
      return;
    }

    options.extra[attemptKey] = attempt + 1;
    try {
      handler.resolve(await dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}

/// Debug-only request logging. Logs method, path, status and timing; never
/// the host, query string, headers or bodies (which may contain secrets).
final class SafeLogInterceptor extends Interceptor {
  static const String _startKey = 'askwise_log_start';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now().millisecondsSinceEpoch;
    _log('→ ${options.method} ${options.uri.path}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _log(
      '← ${response.statusCode} ${response.requestOptions.uri.path} '
      '(${_elapsed(response.requestOptions)} ms)',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log(
      '✕ ${err.type.name} ${err.response?.statusCode ?? ''} '
      '${err.requestOptions.uri.path} (${_elapsed(err.requestOptions)} ms)',
    );
    handler.next(err);
  }

  int _elapsed(RequestOptions o) {
    final start = o.extra[_startKey] as int?;
    return start == null ? 0 : DateTime.now().millisecondsSinceEpoch - start;
  }

  void _log(String message) => developer.log(message, name: 'askwise.http');
}

/// Adds the bearer token at send time so the key is read lazily and never
/// stored in [BaseOptions] (which would show up when options are printed).
final class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._apiKey);

  final String? Function() _apiKey;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final key = _apiKey();
    if (key != null && key.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $key';
    }
    handler.next(options);
  }
}
