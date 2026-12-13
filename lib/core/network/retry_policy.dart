import 'dart:math' as math;

import 'package:dio/dio.dart';

import '../error/exception_mapper.dart';

/// Exponential backoff with full-range jitter and an upper bound.
///
/// `delay(n) = min(maxDelay, baseDelay * multiplier^n) * (1 ± jitter)`
final class RetryPolicy {
  RetryPolicy({
    this.maxRetries = 3,
    this.baseDelay = const Duration(milliseconds: 500),
    this.maxDelay = const Duration(seconds: 8),
    this.multiplier = 2.0,
    this.jitter = 0.2,
    math.Random? random,
  }) : assert(maxRetries >= 0),
       assert(jitter >= 0 && jitter < 1),
       _random = random ?? math.Random();

  /// A policy that never retries; useful in tests.
  factory RetryPolicy.none() => RetryPolicy(maxRetries: 0);

  final int maxRetries;
  final Duration baseDelay;
  final Duration maxDelay;
  final double multiplier;
  final double jitter;
  final math.Random _random;

  static const Set<int> retryableStatusCodes = {408, 429, 500, 502, 503, 504};

  /// Delay before retry number [attempt] (0-based).
  Duration delayFor(int attempt, {Duration? retryAfter}) {
    if (retryAfter != null) {
      return retryAfter > maxDelay ? maxDelay : retryAfter;
    }
    final exp = baseDelay.inMicroseconds * math.pow(multiplier, attempt);
    final capped = math.min(exp.toDouble(), maxDelay.inMicroseconds.toDouble());
    final spread = jitter == 0 ? 0.0 : (_random.nextDouble() * 2 - 1) * jitter;
    return Duration(microseconds: (capped * (1 + spread)).round());
  }

  /// Whether [error] should be retried, given [attempt] retries so far.
  bool shouldRetry(DioException error, int attempt) {
    if (attempt >= maxRetries) return false;
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => retryableStatusCodes.contains(
        error.response?.statusCode,
      ),
      // Read timeouts on a streaming body mean the server started answering;
      // replaying would duplicate output, so they are not retried.
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout ||
      DioExceptionType.cancel ||
      DioExceptionType.badCertificate ||
      DioExceptionType.unknown => false,
    };
  }

  Duration? retryAfterOf(DioException error) => ExceptionMapper.parseRetryAfter(
    error.response?.headers.value('retry-after'),
  );
}
