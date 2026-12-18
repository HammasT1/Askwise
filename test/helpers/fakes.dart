import 'dart:async';

import 'package:askwise_ai/core/error/result.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_message.dart';
import 'package:askwise_ai/features/chat/domain/entities/reply_event.dart';
import 'package:askwise_ai/features/chat/domain/repositories/chat_repository.dart';
import 'package:askwise_ai/features/conversations/domain/entities/conversation.dart';
import 'package:askwise_ai/features/conversations/domain/repositories/conversation_repository.dart';

/// In-memory [ConversationRepository] with live streams.
class FakeConversationRepository implements ConversationRepository {
  FakeConversationRepository([List<Conversation> seed = const []]) {
    for (final c in seed) {
      _rows[c.id] = (c, false);
    }
  }

  final Map<String, (Conversation, bool)> _rows = {};
  final StreamController<void> _changes = StreamController.broadcast();

  /// Message text per conversation, so search can match contents.
  final Map<String, List<String>> messageText = {};

  List<Conversation> get live => [
    for (final (c, deleted) in _rows.values)
      if (!deleted) c,
  ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  bool isSoftDeleted(String id) => _rows[id]?.$2 ?? false;
  bool exists(String id) => _rows.containsKey(id);

  void _notify() => _changes.add(null);

  List<Conversation> _query(String query) {
    if (query.isEmpty) return live;
    final q = query.toLowerCase();
    return [
      for (final c in live)
        if (c.title.toLowerCase().contains(q) ||
            (messageText[c.id] ?? const []).any(
              (m) => m.toLowerCase().contains(q),
            ))
          c,
    ];
  }

  @override
  Stream<Result<List<Conversation>>> watchConversations({
    String query = '',
  }) async* {
    yield Ok(_query(query));
    await for (final _ in _changes.stream) {
      yield Ok(_query(query));
    }
  }

  @override
  Stream<Result<Conversation?>> watchConversation(String id) async* {
    Conversation? current() => (_rows[id]?.$2 ?? true) ? null : _rows[id]!.$1;
    yield Ok(current());
    await for (final _ in _changes.stream) {
      yield Ok(current());
    }
  }

  @override
  Future<Result<Conversation?>> getConversation(String id) async {
    final row = _rows[id];
    return Ok(row == null || row.$2 ? null : row.$1);
  }

  @override
  Future<Result<Conversation>> createConversation({
    required String id,
    required String title,
    required DateTime createdAt,
    String? systemPrompt,
    String? model,
  }) async {
    final c = Conversation(
      id: id,
      title: title,
      createdAt: createdAt,
      updatedAt: createdAt,
      systemPrompt: systemPrompt,
      model: model,
    );
    _rows[id] = (c, false);
    _notify();
    return Ok(c);
  }

  @override
  Future<Result<Unit>> touch(
    String id, {
    required String preview,
    required DateTime at,
  }) async {
    final row = _rows[id];
    if (row != null) {
      _rows[id] = (
        row.$1.copyWith(lastMessagePreview: preview, updatedAt: at),
        row.$2,
      );
      _notify();
    }
    return const Ok(unit);
  }

  @override
  Future<Result<Unit>> setSystemPrompt(String id, String? systemPrompt) async {
    final row = _rows[id];
    if (row != null) {
      _rows[id] = (row.$1.copyWith(systemPrompt: systemPrompt), row.$2);
      _notify();
    }
    return const Ok(unit);
  }

  @override
  Future<Result<Unit>> setModel(String id, String? model) async {
    final row = _rows[id];
    if (row != null) {
      _rows[id] = (row.$1.copyWith(model: model), row.$2);
      _notify();
    }
    return const Ok(unit);
  }

  @override
  Future<Result<Unit>> rename(String id, String title) async {
    final row = _rows[id]!;
    _rows[id] = (row.$1.copyWith(title: title), row.$2);
    _notify();
    return const Ok(unit);
  }

  @override
  Future<Result<Unit>> softDelete(String id) async {
    _rows[id] = (_rows[id]!.$1, true);
    _notify();
    return const Ok(unit);
  }

  @override
  Future<Result<Unit>> restore(String id) async {
    _rows[id] = (_rows[id]!.$1, false);
    _notify();
    return const Ok(unit);
  }

  @override
  Future<Result<Unit>> purgeDeleted({String? id}) async {
    _rows.removeWhere((key, row) => row.$2 && (id == null || key == id));
    _notify();
    return const Ok(unit);
  }
}

/// In-memory [ChatRepository]. Replies are either scripted ([script]) or,
/// with [manualReplies], driven step by step through [emit]/[finish].
class FakeChatRepository implements ChatRepository {
  FakeChatRepository({this.manualReplies = false});

  bool manualReplies;

  /// Events for each automatic reply; defaults to a short answer.
  List<ReplyEvent> script = const [
    ReplyDelta('Hello'),
    ReplyDelta(' there'),
    ReplyDone(),
  ];

  final Map<String, ChatMessage> _messages = {};
  final StreamController<String> _changes = StreamController.broadcast();
  StreamController<ReplyEvent>? _live;

  final List<List<ChatMessage>> requestedHistories = [];
  final List<String?> requestedSystemPrompts = [];
  final List<String?> requestedModels = [];
  final List<String> cancelled = [];

  List<ChatMessage> messagesOf(String conversationId) =>
      _messages.values.where((m) => m.conversationId == conversationId).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  void seed(List<ChatMessage> messages) {
    for (final m in messages) {
      _messages[m.id] = m;
    }
  }

  @override
  Stream<Result<List<ChatMessage>>> watchMessages(
    String conversationId,
  ) async* {
    yield Ok(messagesOf(conversationId));
    await for (final changed in _changes.stream) {
      if (changed == conversationId) yield Ok(messagesOf(conversationId));
    }
  }

  @override
  Future<Result<List<ChatMessage>>> getMessages(String conversationId) async =>
      Ok(messagesOf(conversationId));

  @override
  Future<Result<Unit>> saveMessage(ChatMessage message) async {
    _messages[message.id] = message;
    _changes.add(message.conversationId);
    return const Ok(unit);
  }

  @override
  Future<Result<Unit>> deleteMessages(List<String> ids) async {
    final conversations = {for (final id in ids) _messages[id]?.conversationId};
    for (final id in ids) {
      _messages.remove(id);
    }
    conversations.whereType<String>().forEach(_changes.add);
    return const Ok(unit);
  }

  @override
  Stream<ReplyEvent> streamReply({
    required String requestId,
    required List<ChatMessage> history,
    String? systemPrompt,
    String? model,
  }) {
    requestedHistories.add(history);
    requestedSystemPrompts.add(systemPrompt);
    requestedModels.add(model);
    if (!manualReplies) return Stream.fromIterable(script);
    _live = StreamController<ReplyEvent>();
    return _live!.stream;
  }

  bool get hasLiveReply => _live != null && !_live!.isClosed;

  void emit(ReplyEvent event) {
    _live!.add(event);
    if (event is! ReplyDelta) unawaited(_live!.close());
  }

  @override
  void cancelReply(String requestId) {
    cancelled.add(requestId);
    if (hasLiveReply) emit(const ReplyCancelled());
  }
}
