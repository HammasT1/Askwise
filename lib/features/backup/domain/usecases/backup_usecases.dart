import 'package:intl/intl.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/ids.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../../../conversations/domain/repositories/conversation_repository.dart';
import '../backup_codec.dart';
import '../conversation_archive.dart';
import '../conversation_markdown.dart';
import '../repositories/backup_repository.dart';

/// Text to write to a file, with a suggested name.
typedef ExportedFile = ({String fileName, String content});

/// Serializes every conversation into a backup file.
final class ExportBackup {
  const ExportBackup(this._repository, {this._clock = systemClock});

  final BackupRepository _repository;
  final Clock _clock;

  Future<Result<ExportedFile>> call() async {
    final loaded = await _repository.readAll();
    if (loaded case Err(:final failure)) return Err(failure);
    final archives = loaded.valueOrNull!;
    if (archives.isEmpty) {
      return const Err(ValidationFailure('There are no chats to back up'));
    }
    final now = _clock();
    return Ok((
      fileName: 'askwise-backup-${DateFormat('yyyy-MM-dd').format(now)}.json',
      content: BackupCodec.encode(archives, exportedAt: now),
    ));
  }
}

/// Reads a backup file and adds its conversations.
final class ImportBackup {
  const ImportBackup(this._repository);

  final BackupRepository _repository;

  Future<Result<ImportSummary>> call(String source) async {
    final List<ConversationArchive> archives;
    try {
      archives = BackupCodec.decode(source);
    } on ValidationFailure catch (failure) {
      return Err(failure);
    }
    if (archives.isEmpty) {
      return const Err(ValidationFailure('This backup has no chats'));
    }
    final written = await _repository.writeAll(archives);
    return written.map(
      (_) => (
        conversations: archives.length,
        messages: archives.fold(0, (sum, a) => sum + a.messages.length),
      ),
    );
  }
}

/// Renders one conversation as Markdown.
final class ExportConversationMarkdown {
  const ExportConversationMarkdown(
    this._conversations,
    this._chat, {
    this._clock = systemClock,
  });

  final ConversationRepository _conversations;
  final ChatRepository _chat;
  final Clock _clock;

  Future<Result<ExportedFile>> call(String conversationId) async {
    final found = await _conversations.getConversation(conversationId);
    if (found case Err(:final failure)) return Err(failure);
    final conversation = found.valueOrNull;
    if (conversation == null) {
      return const Err(ValidationFailure('Chat not found'));
    }
    final messages = await _chat.getMessages(conversationId);
    return messages.map(
      (list) => (
        fileName: ConversationMarkdown.fileName(conversation.title),
        content: ConversationMarkdown.format(
          conversation,
          list,
          exportedAt: _clock(),
        ),
      ),
    );
  }
}
