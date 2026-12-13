import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../../../../core/config/ai_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/sse_parser.dart';
import '../../domain/entities/chat_chunk.dart';
import '../models/openai_dtos.dart';
import 'ai_provider.dart';

/// Talks to OpenAI or any server implementing its chat-completions API
/// (Azure OpenAI proxies, OpenRouter, Together, Groq, vLLM, Ollama, ...).
final class OpenAiCompatibleProvider implements AiProvider {
  OpenAiCompatibleProvider(this._dio);

  final Dio _dio;

  @override
  Stream<ChatChunk> streamCompletion(
    ChatRequest request,
    CancelToken token,
  ) async* {
    final response = await _dio.post<ResponseBody>(
      '/chat/completions',
      data: request.copyWith(stream: true).toJson(),
      cancelToken: token,
      options: Options(
        responseType: ResponseType.stream,
        headers: {'Accept': 'text/event-stream'},
      ),
    );
    final body = response.data;
    if (body == null) {
      throw const AiStreamException('Empty response body');
    }
    yield* parseCompletionStream(body.stream, token);
  }

  /// Turns a raw SSE byte stream into [ChatChunk]s. Public for tests.
  static Stream<ChatChunk> parseCompletionStream(
    Stream<List<int>> bytes,
    CancelToken token,
  ) async* {
    final events = _untilCancelled(
      bytes,
      token,
    ).transform(utf8.decoder).transform(const SseParser());

    await for (final event in events) {
      if (event.isDone) return;
      if (event.event == 'error') throw _errorFrom(event.data);

      final Object? json;
      try {
        json = jsonDecode(event.data);
      } on FormatException {
        developer.log('Skipping non-JSON SSE payload', name: 'askwise.ai');
        continue;
      }
      if (json is! Map<String, dynamic>) continue;

      final chunk = CompletionChunkDto.fromJson(json);
      if (chunk.error != null) throw _fromApiError(chunk.error!);
      if (chunk.choices.isEmpty) continue;

      final choice = chunk.choices.first;
      final delta = choice.delta?.content ?? '';
      if (delta.isNotEmpty || choice.finishReason != null) {
        yield ChatChunk(delta: delta, finishReason: choice.finishReason);
      }
    }
  }

  @override
  Future<List<ModelInfo>> listModels() async {
    final response = await _dio.get<Map<String, dynamic>>('/models');
    final list = ModelListDto.fromJson(response.data ?? const {});
    return [
      for (final m in list.data) ModelInfo(id: m.id, ownedBy: m.ownedBy),
    ]..sort((a, b) => a.id.compareTo(b.id));
  }

  static AiStreamException _errorFrom(String data) {
    try {
      final json = jsonDecode(data);
      if (json is Map<String, dynamic>) {
        final error = json['error'];
        return _fromApiError(
          ApiErrorDto.fromJson(error is Map<String, dynamic> ? error : json),
        );
      }
    } on FormatException {
      // fall through
    }
    return AiStreamException(data.isEmpty ? 'Stream error' : data);
  }

  static AiStreamException _fromApiError(ApiErrorDto error) {
    final hint = '${error.type ?? ''} ${error.code ?? ''}'.toLowerCase();
    final status = switch (hint) {
      _ when hint.contains('auth') || hint.contains('api_key') => 401,
      _ when hint.contains('rate_limit') || hint.contains('quota') => 429,
      _ when hint.contains('invalid_request') => 400,
      _ => int.tryParse('${error.code}') ?? 500,
    };
    return AiStreamException(
      error.message ?? 'The provider reported an error',
      statusCode: status,
      type: error.type,
    );
  }

  /// Closes the stream as soon as [token] is cancelled, even if the server
  /// has gone quiet, and cancels the underlying HTTP subscription.
  static Stream<T> _untilCancelled<T>(Stream<T> source, CancelToken token) {
    StreamSubscription<T>? sub;
    late final StreamController<T> controller;
    controller = StreamController<T>(
      onListen: () {
        sub = source.listen(
          controller.add,
          onError: controller.addError,
          onDone: controller.close,
        );
        unawaited(
          token.whenCancel.then((_) async {
            await sub?.cancel();
            if (!controller.isClosed) await controller.close();
          }),
        );
      },
      onPause: () => sub?.pause(),
      onResume: () => sub?.resume(),
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }
}
