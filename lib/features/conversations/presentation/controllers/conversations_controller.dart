import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../domain/conversation_providers.dart';
import '../../domain/entities/conversation.dart';

part 'conversations_controller.g.dart';

/// Current (already debounced) search query.
@Riverpod(keepAlive: true)
class ConversationSearch extends _$ConversationSearch {
  @override
  String build() => '';

  void set(String query) => state = query.trim();
}

@riverpod
Stream<List<Conversation>> conversationList(Ref ref) {
  final query = ref.watch(conversationSearchProvider);
  return ref
      .watch(watchConversationsUseCaseProvider)(query: query)
      .map(
        (result) => switch (result) {
          Ok(:final value) => value,
          Err(:final failure) => throw failure,
        },
      );
}

@riverpod
Stream<Conversation?> conversation(Ref ref, String id) => ref
    .watch(watchConversationUseCaseProvider)(id)
    .map((result) => result.valueOrNull);

/// Commands on conversations. Stateless: results are returned to the caller
/// (the UI shows snackbars), and lists update through the watch streams.
@Riverpod(keepAlive: true)
class ConversationActions extends _$ConversationActions {
  @override
  void build() {}

  Future<Result<Unit>> rename(String id, String title) =>
      ref.read(renameConversationUseCaseProvider)(id, title);

  Future<Result<Unit>> delete(String id) =>
      ref.read(deleteConversationUseCaseProvider)(id);

  Future<Result<Unit>> undoDelete(String id) =>
      ref.read(restoreConversationUseCaseProvider)(id);

  /// Called when the undo window closes.
  Future<Result<Unit>> commitDelete(String id) =>
      ref.read(purgeDeletedConversationsUseCaseProvider)(id: id);
}
