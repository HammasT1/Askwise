import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../chat/domain/chat_providers.dart';
import '../../conversations/domain/conversation_providers.dart';
import 'repositories/backup_repository.dart';
import 'usecases/backup_usecases.dart';

part 'backup_providers.g.dart';

/// Override point, see `conversationRepositoryProvider`.
@Riverpod(keepAlive: true)
BackupRepository backupRepository(Ref ref) =>
    throw UnimplementedError('backupRepositoryProvider not overridden');

@riverpod
ExportBackup exportBackupUseCase(Ref ref) => ExportBackup(
  ref.watch(backupRepositoryProvider),
  clock: ref.watch(clockProvider),
);

@riverpod
ImportBackup importBackupUseCase(Ref ref) =>
    ImportBackup(ref.watch(backupRepositoryProvider));

@riverpod
ExportConversationMarkdown exportConversationMarkdownUseCase(Ref ref) =>
    ExportConversationMarkdown(
      ref.watch(conversationRepositoryProvider),
      ref.watch(chatRepositoryProvider),
      clock: ref.watch(clockProvider),
    );
