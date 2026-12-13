import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/chat_message.dart';
import 'openai_dtos.dart';

extension MessageRowMapper on MessageRow {
  ChatMessage toEntity() => ChatMessage(
    id: id,
    conversationId: conversationId,
    role: MessageRole.fromName(role),
    content: content,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt, isUtc: true),
    // A message left "streaming" means the app quit mid-reply; show it as
    // stopped so the user can regenerate.
    status: switch (MessageStatus.fromName(status)) {
      MessageStatus.streaming => MessageStatus.stopped,
      final s => s,
    },
    failureCode: failureCode == null ? null : FailureCode.fromName(failureCode),
  );
}

extension ChatMessageMapper on ChatMessage {
  MessagesCompanion toCompanion() => MessagesCompanion.insert(
    id: id,
    conversationId: conversationId,
    role: role.name,
    content: content,
    status: status.name,
    failureCode: Value(failureCode?.name),
    createdAt: createdAt.toUtc().millisecondsSinceEpoch,
  );

  ChatMessageDto toDto() => ChatMessageDto(role: role.name, content: content);
}
