import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/ids.dart';
import '../../../conversations/domain/repositories/conversation_repository.dart';
import '../../../conversations/domain/title_generator.dart';
import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

/// Validates and stores a user message. Creates the conversation on first
/// send, titling it from the message text and applying the
/// `systemPrompt` and `model` chosen before the conversation existed.
final class SendMessage {
  SendMessage(
    this._chat,
    this._conversations, {
    this._clock = systemClock,
    this._idGenerator = generateId,
  });

  final ChatRepository _chat;
  final ConversationRepository _conversations;
  final Clock _clock;
  final IdGenerator _idGenerator;

  static const int maxLength = 32000;

  Future<Result<ChatMessage>> call({
    required String conversationId,
    required String text,
    String? systemPrompt,
    String? model,
  }) async {
    final content = text.trim();
    if (content.isEmpty) {
      return const Err(ValidationFailure('Message is empty'));
    }
    if (content.length > maxLength) {
      return const Err(ValidationFailure('Message is too long'));
    }

    final now = _clock();
    final existing = await _conversations.getConversation(conversationId);
    if (existing case Err(:final failure)) return Err(failure);
    if (existing.valueOrNull == null) {
      final created = await _conversations.createConversation(
        id: conversationId,
        title: TitleGenerator.fromMessage(content),
        createdAt: now,
        systemPrompt: systemPrompt,
        model: model,
      );
      if (created case Err(:final failure)) return Err(failure);
    }

    final message = ChatMessage(
      id: _idGenerator(),
      conversationId: conversationId,
      role: MessageRole.user,
      content: content,
      createdAt: now,
    );
    return (await _chat.saveMessage(message)).flatMap((_) async {
      final touched = await _conversations.touch(
        conversationId,
        preview: TitleGenerator.preview(content),
        at: now,
      );
      return touched.map((_) => message);
    });
  }
}
