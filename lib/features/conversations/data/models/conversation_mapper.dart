import '../../../../core/database/app_database.dart';
import '../../domain/entities/conversation.dart';

extension ConversationRowMapper on ConversationRow {
  Conversation toEntity() => Conversation(
    id: id,
    title: title,
    lastMessagePreview: lastMessagePreview,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt),
  );
}
