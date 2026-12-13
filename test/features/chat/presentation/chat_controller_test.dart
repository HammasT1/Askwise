import 'package:askwise_ai/core/error/failure.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_message.dart';
import 'package:askwise_ai/features/chat/domain/entities/reply_event.dart';
import 'package:askwise_ai/features/chat/presentation/controllers/chat_controller.dart';
import 'package:askwise_ai/features/chat/presentation/controllers/chat_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_app.dart';

const conv = 'c1';

void main() {
  late FakeChatRepository chat;
  late FakeConversationRepository conversations;
  late ProviderContainer container;
  late ProviderSubscription<ChatState> sub;

  ChatState state() => container.read(chatControllerProvider(conv));
  ChatController controller() =>
      container.read(chatControllerProvider(conv).notifier);

  /// Lets streams, microtasks and zero-length timers run.
  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  setUp(() async {
    chat = FakeChatRepository(manualReplies: true);
    conversations = FakeConversationRepository();
    container = ProviderContainer.test(
      overrides: testOverrides(chat: chat, conversations: conversations),
      retry: (_, _) => null,
    );
    sub = container.listen(chatControllerProvider(conv), (_, _) {});
    await settle();
  });

  tearDown(() => sub.close());

  test('starts loading, then shows the (empty) history', () async {
    expect(state().isLoading, isFalse);
    expect(state().isEmpty, isTrue);
  });

  test(
    'send stores the user message, streams and completes the reply',
    () async {
      final sending = controller().send('Hi there');
      await settle();
      await sending;

      expect(state().isGenerating, isTrue);
      expect(state().messages.first.content, 'Hi there');
      expect(state().messages.last.isStreaming, isTrue);
      expect(conversations.live.single.title, 'Hi there');

      chat.emit(const ReplyDelta('Hel'));
      await settle();
      expect(state().messages.last.content, 'Hel');

      chat
        ..emit(const ReplyDelta('lo!'))
        ..emit(const ReplyDone());
      await settle();

      expect(state().isGenerating, isFalse);
      final reply = state().messages.last;
      expect(reply.content, 'Hello!');
      expect(reply.status, MessageStatus.complete);
      expect(chat.messagesOf(conv).last.content, 'Hello!');
      expect(
        state().overlay,
        isNull,
        reason: 'overlay is dropped once persisted',
      );
    },
  );

  test(
    'stop cancels the request and keeps the partial reply as stopped',
    () async {
      await controller().send('Tell me a story');
      await settle();
      chat.emit(const ReplyDelta('Once upon'));
      await settle();

      controller().stop();
      await settle();

      expect(chat.cancelled, hasLength(1));
      expect(state().isGenerating, isFalse);
      final reply = state().messages.last;
      expect(reply.status, MessageStatus.stopped);
      expect(reply.content, 'Once upon');
      expect(chat.messagesOf(conv).last.status, MessageStatus.stopped);
    },
  );

  test('regenerate replaces the last reply', () async {
    await controller().send('Q');
    await settle();
    chat
      ..emit(const ReplyDelta('first answer'))
      ..emit(const ReplyDone());
    await settle();
    final firstId = state().messages.last.id;

    await controller().regenerate();
    await settle();
    chat
      ..emit(const ReplyDelta('second answer'))
      ..emit(const ReplyDone());
    await settle();

    final messages = state().messages;
    expect(messages, hasLength(2));
    expect(messages.last.content, 'second answer');
    expect(messages.last.id, isNot(firstId));
  });

  test(
    'a provider error is attached to the reply and retry recovers',
    () async {
      await controller().send('Q');
      await settle();
      chat.emit(const ReplyFailed(RateLimitFailure()));
      await settle();

      final failed = state().messages.last;
      expect(failed.hasError, isTrue);
      expect(failed.failure, isA<RateLimitFailure>());
      expect(state().canRegenerate(failed), isTrue);
      expect(state().isGenerating, isFalse);

      await controller().regenerate();
      await settle();
      chat
        ..emit(const ReplyDelta('ok now'))
        ..emit(const ReplyDone());
      await settle();
      expect(state().messages.last.content, 'ok now');
      expect(state().messages.where((m) => m.hasError), isEmpty);
    },
  );

  test('invalid input surfaces a failure without generating', () async {
    final r = await controller().send('   ');
    expect(r.failureOrNull, isA<ValidationFailure>());
    expect(state().failure, isA<ValidationFailure>());
    expect(state().isGenerating, isFalse);
    controller().dismissFailure();
    expect(state().failure, isNull);
  });

  test('cannot send while a reply is generating', () async {
    await controller().send('one');
    await settle();
    final r = await controller().send('two');
    expect(r.failureOrNull, isA<ValidationFailure>());
    expect(chat.messagesOf(conv).where((m) => m.isUser), hasLength(1));
    controller().stop();
    await settle();
  });

  test('edit replaces the last user message and resends', () async {
    await controller().send('teh question');
    await settle();
    chat
      ..emit(const ReplyDelta('answer'))
      ..emit(const ReplyDone());
    await settle();

    final userId = state().lastUserMessage!.id;
    controller().startEditing(userId);
    expect(state().editingMessageId, userId);
    expect(state().editingMessage!.content, 'teh question');

    await controller().send('the question');
    await settle();
    expect(state().editingMessageId, isNull);
    chat
      ..emit(const ReplyDelta('better answer'))
      ..emit(const ReplyDone());
    await settle();

    expect(state().messages.map((m) => m.content), [
      'the question',
      'better answer',
    ]);
  });

  test('editing is only allowed for the last user message when idle', () async {
    await controller().send('q');
    await settle();
    controller().startEditing(state().lastUserMessage!.id);
    expect(state().editingMessageId, isNull, reason: 'busy generating');
    controller().stop();
    await settle();
    controller().startEditing('missing');
    expect(state().editingMessageId, isNull);
    controller().startEditing(state().lastUserMessage!.id);
    controller().cancelEditing();
    expect(state().editingMessageId, isNull);
  });

  test('disposing mid-reply is prevented by keep-alive until done', () async {
    await controller().send('q');
    await settle();
    sub.close();
    await settle();
    // Still alive and streaming because of the keep-alive link.
    chat
      ..emit(const ReplyDelta('done anyway'))
      ..emit(const ReplyDone());
    await settle();
    expect(chat.messagesOf(conv).last.content, 'done anyway');
    sub = container.listen(chatControllerProvider(conv), (_, _) {});
  });
}
