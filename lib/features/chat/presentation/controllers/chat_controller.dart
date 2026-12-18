import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show KeepAliveLink;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../conversations/domain/conversation_providers.dart';
import '../../../conversations/domain/usecases/conversation_usecases.dart';
import '../../domain/chat_providers.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/usecases/stream_reply.dart';
import 'chat_state.dart';

part 'chat_controller.g.dart';

/// UI update interval while streaming. Overridable in tests.
@Riverpod(keepAlive: true)
Duration streamThrottle(Ref ref) => AppConstants.streamUiThrottle;

/// Per-conversation chat state and commands.
///
/// Orchestrates domain use cases; it holds no business rules of its own
/// beyond UI concerns (throttling, keeping alive while streaming).
@riverpod
class ChatController extends _$ChatController {
  StreamSubscription<Result<List<ChatMessage>>>? _messagesSub;
  StreamSubscription<ChatMessage>? _replySub;
  KeepAliveLink? _keepAlive;
  String? _requestId;
  Timer? _throttle;
  ChatMessage? _pending;

  @override
  ChatState build(String conversationId) {
    _messagesSub = ref
        .watch(getMessagesUseCaseProvider)(conversationId)
        .listen(_onMessages);

    // Ref can't be used inside onDispose, so capture what cleanup needs.
    final cancelReply = ref.read(cancelReplyUseCaseProvider);
    ref.onDispose(() {
      unawaited(_messagesSub?.cancel());
      unawaited(_replySub?.cancel());
      _throttle?.cancel();
      final id = _requestId;
      if (id != null) cancelReply(id);
    });
    return ChatState(conversationId: conversationId);
  }

  // ---------------------------------------------------------------------------
  // Commands
  // ---------------------------------------------------------------------------

  /// Sends [text] (or the edited version of the message being edited) and
  /// starts streaming a reply.
  Future<Result<Unit>> send(String text) async {
    if (state.isGenerating) {
      return const Err(ValidationFailure('Wait for the reply to finish'));
    }
    final editing = state.editingMessageId;
    final sent = editing == null
        ? await ref.read(sendMessageUseCaseProvider)(
            conversationId: conversationId,
            text: text,
            systemPrompt: state.draftSystemPrompt,
            model: state.draftModel,
          )
        : await ref.read(editMessageUseCaseProvider)(
            conversationId: conversationId,
            messageId: editing,
            newText: text,
          );
    if (!ref.mounted) return const Ok(unit);

    if (sent case Err(:final failure)) {
      state = state.copyWith(failure: failure);
      return Err(failure);
    }
    state = state.copyWith(editingMessageId: null, failure: null);
    return _startReply(
      () => ref.read(streamReplyUseCaseProvider)(conversationId),
    );
  }

  /// Replaces the last assistant reply (also used as "retry" on errors).
  Future<Result<Unit>> regenerate() {
    if (state.isGenerating) return Future.value(const Ok(unit));
    return _startReply(
      () => ref.read(regenerateReplyUseCaseProvider)(conversationId),
    );
  }

  /// Stops generation; the partial reply is kept and marked stopped.
  void stop() {
    final id = _requestId;
    if (id != null) ref.read(cancelReplyUseCaseProvider)(id);
  }

  /// Sets the conversation's custom instructions (`null` or blank clears
  /// them). Before the first message they are kept as a draft.
  Future<Result<Unit>> setSystemPrompt(String? prompt) async {
    final normalized = SetSystemPrompt.normalize(prompt);
    if (normalized case Err(:final failure)) return Err(failure);
    final value = normalized.valueOrNull;
    state = state.copyWith(draftSystemPrompt: value);
    // Updates nothing while the conversation doesn't exist yet.
    return ref.read(setSystemPromptUseCaseProvider)(conversationId, value);
  }

  /// Picks the model for this conversation (`null` or blank uses the
  /// default from settings). Before the first message it is a draft.
  Future<Result<Unit>> setModel(String? model) {
    final value = SetConversationModel.normalize(model);
    state = state.copyWith(draftModel: value);
    return ref.read(setConversationModelUseCaseProvider)(conversationId, value);
  }

  void startEditing(String messageId) {
    final message = state.messages.where((m) => m.id == messageId).firstOrNull;
    if (message == null || !state.canEdit(message)) return;
    state = state.copyWith(editingMessageId: messageId);
  }

  void cancelEditing() => state = state.copyWith(editingMessageId: null);

  void dismissFailure() => state = state.copyWith(failure: null);

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  void _onMessages(Result<List<ChatMessage>> result) {
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(
          persisted: value,
          overlay: state.isGenerating
              ? state.overlay
              : _reconcile(state.overlay, value),
          isLoading: false,
        );
      case Err(:final failure):
        state = state.copyWith(isLoading: false, failure: failure);
    }
  }

  Future<Result<Unit>> _startReply(
    Future<Result<ReplySession>> Function() start,
  ) async {
    state = state.copyWith(isGenerating: true, failure: null);
    // Keep streaming even if the user navigates away mid-reply.
    _keepAlive ??= ref.keepAlive();

    final result = await start();
    if (!ref.mounted) return const Ok(unit);

    switch (result) {
      case Err(:final failure):
        state = state.copyWith(isGenerating: false, failure: failure);
        _release();
        return Err(failure);
      case Ok(value: (:final requestId, :final updates)):
        _requestId = requestId;
        _replySub = updates.listen(_onReplyUpdate, onDone: _onReplyDone);
        return const Ok(unit);
    }
  }

  void _onReplyUpdate(ChatMessage message) {
    if (!ref.mounted) return;
    if (message.isStreaming) {
      _pending = message;
      if (_throttle?.isActive ?? false) return;
      _flushPending();
      _throttle = Timer(ref.read(streamThrottleProvider), _flushPending);
      return;
    }
    // Terminal snapshot: show immediately. It is already persisted, so the
    // database may have caught up before this arrives.
    _throttle?.cancel();
    _pending = null;
    state = state.copyWith(
      overlay: _reconcile(message, state.persisted),
      isGenerating: false,
    );
  }

  /// Returns [overlay] while the database still lags behind it. The overlay
  /// is dropped once [persisted] holds the same version, or no longer holds
  /// the message at all (finished replies are saved before they are
  /// emitted, so a missing row means it was deleted, e.g. by regenerate).
  static ChatMessage? _reconcile(
    ChatMessage? overlay,
    List<ChatMessage> persisted,
  ) {
    if (overlay == null) return null;
    final stored = persisted.where((m) => m.id == overlay.id).firstOrNull;
    if (stored == null) return null;
    final caughtUp =
        stored.status == overlay.status && stored.content == overlay.content;
    return caughtUp ? null : overlay;
  }

  void _flushPending() {
    final pending = _pending;
    if (pending == null || !ref.mounted || !state.isGenerating) return;
    _pending = null;
    if (pending != state.overlay) state = state.copyWith(overlay: pending);
  }

  void _onReplyDone() {
    _replySub = null;
    _requestId = null;
    if (ref.mounted && state.isGenerating) {
      state = state.copyWith(isGenerating: false);
    }
    _release();
  }

  void _release() {
    _keepAlive?.close();
    _keepAlive = null;
  }
}
