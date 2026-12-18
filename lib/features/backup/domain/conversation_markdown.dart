import 'package:intl/intl.dart';

import '../../chat/domain/entities/chat_message.dart';
import '../../conversations/domain/entities/conversation.dart';

/// Renders a conversation as a Markdown document for sharing.
abstract final class ConversationMarkdown {
  static String format(
    Conversation conversation,
    List<ChatMessage> messages, {
    required DateTime exportedAt,
  }) {
    final out = StringBuffer()
      ..writeln('# ${conversation.title}')
      ..writeln()
      ..write('_Exported from Askwise on ')
      ..write(DateFormat.yMMMd().add_jm().format(exportedAt.toLocal()));
    if (conversation.model case final model?) out.write(' · model: $model');
    out
      ..writeln('_')
      ..writeln();

    if (conversation.systemPrompt case final prompt?) {
      out.writeln('> **Instructions:** ${prompt.replaceAll('\n', '\n> ')}');
      out.writeln();
    }

    for (final m in messages) {
      if (m.role == MessageRole.system || m.content.trim().isEmpty) continue;
      out
        ..writeln('---')
        ..writeln()
        ..writeln(m.isUser ? '### You' : '### Assistant')
        ..writeln()
        ..writeln(m.content.trim());
      if (m.isStopped) out.writeln('\n_(reply stopped)_');
      out.writeln();
    }
    return out.toString();
  }

  /// A file name from [title], e.g. "Dart mixins explained.md".
  static String fileName(String title) {
    final clean = title
        .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final base = clean.isEmpty ? 'Askwise chat' : clean;
    return '${base.length > 60 ? base.substring(0, 60).trim() : base}.md';
  }
}
