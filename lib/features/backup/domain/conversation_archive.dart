import '../../chat/domain/entities/chat_message.dart';
import '../../conversations/domain/entities/conversation.dart';

/// A conversation together with its messages, oldest first.
final class ConversationArchive {
  const ConversationArchive({
    required this.conversation,
    required this.messages,
  });

  final Conversation conversation;
  final List<ChatMessage> messages;
}

/// How much a restore brought in.
typedef ImportSummary = ({int conversations, int messages});
