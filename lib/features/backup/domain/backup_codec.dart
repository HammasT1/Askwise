import 'dart:convert';

import '../../../core/error/failure.dart';
import '../../chat/domain/entities/chat_message.dart';
import '../../conversations/domain/entities/conversation.dart';
import 'conversation_archive.dart';

/// The Askwise backup file format (JSON). Settings and secrets are never
/// part of a backup.
///
/// ```json
/// {"format": "askwise-backup", "version": 1, "exportedAt": "...",
///  "conversations": [{"id": "...", "title": "...", "messages": [...]}]}
/// ```
abstract final class BackupCodec {
  static const String format = 'askwise-backup';
  static const int version = 1;

  static String encode(
    List<ConversationArchive> archives, {
    required DateTime exportedAt,
  }) => const JsonEncoder.withIndent('  ').convert({
    'format': format,
    'version': version,
    'exportedAt': _time(exportedAt),
    'conversations': [for (final a in archives) _conversation(a)],
  });

  /// Throws a [ValidationFailure] when [source] is not a backup this
  /// version can read.
  static List<ConversationArchive> decode(String source) {
    try {
      final json = jsonDecode(source);
      if (json is! Map<String, dynamic> || json['format'] != format) {
        throw const FormatException('not a backup');
      }
      final fileVersion = json['version'];
      if (fileVersion is! int || fileVersion > version) {
        throw const ValidationFailure(
          'This backup was made by a newer version of Askwise',
        );
      }
      return [
        for (final c in json['conversations'] as List<dynamic>)
          _readConversation(c as Map<String, dynamic>),
      ];
    } on ValidationFailure {
      rethrow;
    } catch (_) {
      throw const ValidationFailure('This file is not a valid Askwise backup');
    }
  }

  static String _time(DateTime d) => d.toUtc().toIso8601String();

  /// Local time, like timestamps read from the database.
  static DateTime _parseTime(Object? value) =>
      DateTime.parse(value! as String).toLocal();

  static Map<String, Object?> _conversation(ConversationArchive a) {
    final c = a.conversation;
    return {
      'id': c.id,
      'title': c.title,
      'createdAt': _time(c.createdAt),
      'updatedAt': _time(c.updatedAt),
      'lastMessagePreview': ?c.lastMessagePreview,
      'systemPrompt': ?c.systemPrompt,
      'model': ?c.model,
      'messages': [
        for (final m in a.messages)
          {
            'id': m.id,
            'role': m.role.name,
            'content': m.content,
            // A reply still streaming is saved as what it will become if
            // the app stops now.
            'status': m.isStreaming
                ? MessageStatus.stopped.name
                : m.status.name,
            'failureCode': ?m.failureCode?.name,
            'createdAt': _time(m.createdAt),
          },
      ],
    };
  }

  static ConversationArchive _readConversation(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final conversation = Conversation(
      id: id,
      title: json['title'] as String,
      createdAt: _parseTime(json['createdAt']),
      updatedAt: _parseTime(json['updatedAt']),
      lastMessagePreview: json['lastMessagePreview'] as String?,
      systemPrompt: json['systemPrompt'] as String?,
      model: json['model'] as String?,
    );
    final messages = [
      for (final raw in json['messages'] as List<dynamic>)
        _readMessage(raw as Map<String, dynamic>, id),
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return ConversationArchive(conversation: conversation, messages: messages);
  }

  static ChatMessage _readMessage(Map<String, dynamic> json, String convId) {
    final status = MessageStatus.fromName(json['status'] as String);
    final failure = json['failureCode'] as String?;
    return ChatMessage(
      id: json['id'] as String,
      conversationId: convId,
      role: MessageRole.fromName(json['role'] as String),
      content: json['content'] as String,
      createdAt: _parseTime(json['createdAt']),
      status: status == MessageStatus.streaming
          ? MessageStatus.stopped
          : status,
      failureCode: failure == null ? null : FailureCode.fromName(failure),
    );
  }
}
