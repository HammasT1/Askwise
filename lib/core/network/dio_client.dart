import 'package:dio/dio.dart';

import '../config/env.dart';
import 'interceptors.dart';
import 'retry_policy.dart';

/// Builds a configured [Dio] instance.
///
/// Interceptor order matters: auth runs first so retries resend the header,
/// logging sees the final outcome, and retry wraps everything.
Dio createDioClient({
  required String baseUrl,
  String? Function()? apiKey,
  RetryPolicy? retryPolicy,
  bool? enableLogging,
  HttpClientAdapter? adapter,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 30),
      // Generous: reasoning models can pause for a long time mid-stream.
      receiveTimeout: const Duration(seconds: 120),
      headers: {'Content-Type': 'application/json'},
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;

  dio.interceptors.addAll([
    if (apiKey != null) AuthInterceptor(apiKey),
    if (enableLogging ?? Env.enableHttpLogging) SafeLogInterceptor(),
    RetryInterceptor(dio: dio, policy: retryPolicy ?? RetryPolicy()),
  ]);
  return dio;
}
