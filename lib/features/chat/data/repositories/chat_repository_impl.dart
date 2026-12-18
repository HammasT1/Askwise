import 'package:dio/dio.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/reply_event.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/ai_provider_resolver.dart';
import '../datasources/chat_local_data_source.dart';
import '../models/message_mapper.dart';
import '../models/openai_dtos.dart';

final class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({required this._local, required this._resolver});

  final ChatLocalDataSource _local;
  final AiProviderResolver _resolver;
  final Map<String, CancelToken> _inFlight = {};

  static Failure _storage(Object e, StackTrace _) =>
      StorageFailure('Could not access messages', e);

  @override
  Stream<Result<List<ChatMessage>>> watchMessages(String conversationId) =>
      _local
          .watchMessages(conversationId)
          .map((rows) => [for (final r in rows) r.toEntity()])
          .asResult(onError: _storage);

  @override
  Future<Result<List<ChatMessage>>> getMessages(String conversationId) =>
      Result.guard(() async {
        final rows = await _local.getMessages(conversationId);
        return [for (final r in rows) r.toEntity()];
      }, onError: _storage);

  @override
  Future<Result<Unit>> saveMessage(ChatMessage message) =>
      Result.guard(() async {
        await _local.upsert(message.toCompanion());
        return unit;
      }, onError: _storage);

  @override
  Future<Result<Unit>> deleteMessages(List<String> ids) =>
      Result.guard(() async {
        if (ids.isNotEmpty) await _local.deleteMessages(ids);
        return unit;
      }, onError: _storage);

  /// Startup repair: replies that were still streaming when the app last
  /// exited become "stopped", so they can be regenerated. Must run before
  /// any reply starts, since a live reply is also stored as streaming.
  Future<Result<int>> recoverInterruptedReplies() =>
      Result.guard(_local.stopInterruptedReplies, onError: _storage);

  @override
  Stream<ReplyEvent> streamReply({
    required String requestId,
    required List<ChatMessage> history,
    String? systemPrompt,
    String? model,
  }) async* {
    final token = CancelToken();
    _inFlight[requestId] = token;
    try {
      final resolved = await _resolver.resolve();
      final request = ChatRequest(
        model: (model == null || model.trim().isEmpty) ? resolved.model : model,
        messages: [
          if (systemPrompt != null && systemPrompt.trim().isNotEmpty)
            ChatMessageDto(
              role: MessageRole.system.name,
              content: systemPrompt,
            ),
          for (final m in history) m.toDto(),
        ],
      );
      await for (final chunk in resolved.provider.streamCompletion(
        request,
        token,
      )) {
        if (token.isCancelled) break;
        if (chunk.delta.isNotEmpty) yield ReplyDelta(chunk.delta);
      }
      yield token.isCancelled ? const ReplyCancelled() : const ReplyDone();
    } catch (error, stackTrace) {
      final failure = ExceptionMapper.map(error, stackTrace);
      yield failure is CancelledFailure || token.isCancelled
          ? const ReplyCancelled()
          : ReplyFailed(failure);
    } finally {
      _inFlight.remove(requestId);
    }
  }

  @override
  void cancelReply(String requestId) =>
      _inFlight[requestId]?.cancel('Stopped by user');
}
