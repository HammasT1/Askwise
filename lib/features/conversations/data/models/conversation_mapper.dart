import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/conversation.dart';

extension ConversationRowMapper on ConversationRow {
  Conversation toEntity() => Conversation(
    id: id,
    title: title,
    lastMessagePreview: lastMessagePreview,
    systemPrompt: systemPrompt,
    model: model,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt),
  );
}

extension ConversationMapper on Conversation {
  /// A full row, live (not deleted).
  ConversationsCompanion toCompanion() => ConversationsCompanion.insert(
    id: id,
    title: title,
    lastMessagePreview: Value(lastMessagePreview),
    createdAt: createdAt.toUtc().millisecondsSinceEpoch,
    updatedAt: updatedAt.toUtc().millisecondsSinceEpoch,
    isDeleted: const Value(false),
    systemPrompt: Value(systemPrompt),
    model: Value(model),
  );
}
