import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'repositories/conversation_repository.dart';
import 'usecases/conversation_usecases.dart';

part 'conversation_providers.g.dart';

/// Override point: the composition root (`lib/bootstrap.dart`) supplies the
/// data-layer implementation; tests supply fakes.
@Riverpod(keepAlive: true)
ConversationRepository conversationRepository(Ref ref) =>
    throw UnimplementedError('conversationRepositoryProvider not overridden');

@riverpod
WatchConversations watchConversationsUseCase(Ref ref) =>
    WatchConversations(ref.watch(conversationRepositoryProvider));

@riverpod
WatchConversation watchConversationUseCase(Ref ref) =>
    WatchConversation(ref.watch(conversationRepositoryProvider));

@riverpod
RenameConversation renameConversationUseCase(Ref ref) =>
    RenameConversation(ref.watch(conversationRepositoryProvider));

@riverpod
SetSystemPrompt setSystemPromptUseCase(Ref ref) =>
    SetSystemPrompt(ref.watch(conversationRepositoryProvider));

@riverpod
SetConversationModel setConversationModelUseCase(Ref ref) =>
    SetConversationModel(ref.watch(conversationRepositoryProvider));

@riverpod
DeleteConversation deleteConversationUseCase(Ref ref) =>
    DeleteConversation(ref.watch(conversationRepositoryProvider));

@riverpod
RestoreConversation restoreConversationUseCase(Ref ref) =>
    RestoreConversation(ref.watch(conversationRepositoryProvider));

@riverpod
PurgeDeletedConversations purgeDeletedConversationsUseCase(Ref ref) =>
    PurgeDeletedConversations(ref.watch(conversationRepositoryProvider));
