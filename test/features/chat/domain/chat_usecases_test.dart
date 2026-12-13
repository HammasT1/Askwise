import 'package:askwise_ai/core/error/failure.dart';
import 'package:askwise_ai/core/error/result.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_message.dart';
import 'package:askwise_ai/features/chat/domain/entities/reply_event.dart';
import 'package:askwise_ai/features/chat/domain/usecases/cancel_reply.dart';
import 'package:askwise_ai/features/chat/domain/usecases/edit_message.dart';
import 'package:askwise_ai/features/chat/domain/usecases/get_messages.dart';
import 'package:askwise_ai/features/chat/domain/usecases/regenerate_reply.dart';
import 'package:askwise_ai/features/chat/domain/usecases/send_message.dart';
import 'package:askwise_ai/features/chat/domain/usecases/stream_reply.dart';
import 'package:askwise_ai/features/conversations/domain/entities/conversation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/mocks.dart';
import '../../../helpers/test_app.dart';

const conv = 'c1';

ChatMessage msg(
  String id,
  MessageRole role,
  String content, {
  int second = 0,
  MessageStatus status = MessageStatus.complete,
}) => ChatMessage(
  id: id,
  conversationId: conv,
  role: role,
  content: content,
  createdAt: testNow.add(Duration(seconds: second)),
  status: status,
);

void main() {
  setUpAll(() {
    registerFallbackValue(msg('fallback', MessageRole.user, 'x'));
    registerFallbackValue(DateTime(2000));
  });

  late FakeChatRepository chat;
  late FakeConversationRepository conversations;
  late SendMessage send;
  late StreamReply reply;

  setUp(() {
    chat = FakeChatRepository();
    conversations = FakeConversationRepository();
    send = SendMessage(
      chat,
      conversations,
      clock: steppingClock(),
      idGenerator: sequentialIds(),
    );
    reply = StreamReply(
      chat,
      conversations,
      clock: () => testNow,
      idGenerator: sequentialIds(),
    );
  });

  group('SendMessage', () {
    test('rejects empty and oversized messages', () async {
      expect(
        (await send(conversationId: conv, text: '  \n')).failureOrNull,
        isA<ValidationFailure>(),
      );
      expect(
        (await send(
          conversationId: conv,
          text: 'x' * (SendMessage.maxLength + 1),
        )).failureOrNull,
        isA<ValidationFailure>(),
      );
      expect(chat.messagesOf(conv), isEmpty);
    });

    test(
      'creates the conversation with a generated title on first send',
      () async {
        final result = await send(
          conversationId: conv,
          text: '  explain monads simply  ',
        );
        final message = result.valueOrNull!;
        expect(message.content, 'explain monads simply');
        expect(message.role, MessageRole.user);
        expect(chat.messagesOf(conv), [message]);
        final created = conversations.live.single;
        expect(created.title, 'Explain monads simply');
        expect(created.lastMessagePreview, 'explain monads simply');
      },
    );

    test('keeps the existing title on later sends', () async {
      await send(conversationId: conv, text: 'first question');
      await send(conversationId: conv, text: 'second question');
      expect(conversations.live.single.title, 'First question');
      expect(conversations.live.single.lastMessagePreview, 'second question');
      expect(chat.messagesOf(conv), hasLength(2));
    });

    test('propagates repository failures', () async {
      final chatRepo = MockChatRepository();
      final convRepo = MockConversationRepository();
      when(() => convRepo.getConversation(any()))
          .thenAnswer((_) async => const Err(StorageFailure()));
      final r = await SendMessage(chatRepo, convRepo)(
        conversationId: conv,
        text: 'hi',
      );
      expect(r.failureOrNull, isA<StorageFailure>());
      verifyNever(() => chatRepo.saveMessage(any()));
    });

    test('propagates conversation creation failures', () async {
      final chatRepo = MockChatRepository();
      final convRepo = MockConversationRepository();
      when(() => convRepo.getConversation(any()))
          .thenAnswer((_) async => const Ok(null));
      when(
        () => convRepo.createConversation(
          id: any(named: 'id'),
          title: any(named: 'title'),
          createdAt: any(named: 'createdAt'),
        ),
      ).thenAnswer((_) async => const Err(StorageFailure()));
      final r = await SendMessage(chatRepo, convRepo)(
        conversationId: conv,
        text: 'hi',
      );
      expect(r.failureOrNull, isA<StorageFailure>());
    });
  });

  group('StreamReply', () {
    setUp(
      () => conversations.createConversation(
        id: conv,
        title: 't',
        createdAt: testNow,
      ),
    );

    test('requires a trailing user message', () async {
      expect((await reply(conv)).failureOrNull, isA<ValidationFailure>());
      chat.seed([
        msg('u', MessageRole.user, 'q'),
        msg('a', MessageRole.assistant, 'a', second: 1),
      ]);
      expect((await reply(conv)).failureOrNull, isA<ValidationFailure>());
    });

    test('streams snapshots and persists the completed reply', () async {
      chat.seed([msg('u', MessageRole.user, 'question')]);
      final session = (await reply(conv)).valueOrNull!;
      final updates = await session.updates.toList();

      expect(updates.first.status, MessageStatus.streaming);
      expect(updates.first.content, '');
      expect(
        updates.map((m) => m.content),
        containsAllInOrder(['Hello', 'Hello there']),
      );
      expect(updates.last.status, MessageStatus.complete);

      final stored = chat.messagesOf(conv).last;
      expect(stored.content, 'Hello there');
      expect(stored.status, MessageStatus.complete);
      expect(
        stored.createdAt.isAfter(chat.messagesOf(conv).first.createdAt),
        isTrue,
      );
      expect(conversations.live.single.lastMessagePreview, 'Hello there');
    });

    test('sends only usable history and trims to maxHistory', () async {
      chat.seed([
        for (var i = 0; i < 6; i++)
          msg('u$i', MessageRole.user, 'q$i', second: i * 2),
        msg(
          'bad',
          MessageRole.assistant,
          '',
          second: 3,
          status: MessageStatus.error,
        ),
      ]);
      final limited = StreamReply(
        chat,
        conversations,
        maxHistory: 3,
        clock: () => testNow,
      );
      await (await limited(conv)).valueOrNull!.updates.drain<void>();
      final history = chat.requestedHistories.single;
      expect(history.map((m) => m.id), ['u3', 'u4', 'u5']);
    });

    test('marks stopped replies and keeps partial content', () async {
      chat
        ..seed([msg('u', MessageRole.user, 'q')])
        ..script = const [ReplyDelta('partial'), ReplyCancelled()];
      final updates = await (await reply(conv)).valueOrNull!.updates.toList();
      expect(updates.last.status, MessageStatus.stopped);
      expect(chat.messagesOf(conv).last.content, 'partial');
    });

    test('marks failures with their code', () async {
      chat
        ..seed([msg('u', MessageRole.user, 'q')])
        ..script = const [ReplyFailed(UnauthorizedFailure())];
      final last = await (await reply(conv)).valueOrNull!.updates.last;
      expect(last.status, MessageStatus.error);
      expect(last.failureCode, FailureCode.unauthorized);
      expect(last.failure, isA<UnauthorizedFailure>());
    });

    test('an empty completed reply is reported as a server error', () async {
      chat
        ..seed([msg('u', MessageRole.user, 'q')])
        ..script = const [ReplyDone()];
      final last = await (await reply(conv)).valueOrNull!.updates.last;
      expect(last.status, MessageStatus.error);
      expect(last.failureCode, FailureCode.server);
    });

    test('a stream that ends without a terminal event completes', () async {
      chat
        ..seed([msg('u', MessageRole.user, 'q')])
        ..script = const [ReplyDelta('abc')];
      final last = await (await reply(conv)).valueOrNull!.updates.last;
      expect(last.status, MessageStatus.complete);
    });

    test(
      'fails when messages cannot be loaded or the placeholder saved',
      () async {
        final chatRepo = MockChatRepository();
        when(() => chatRepo.getMessages(conv))
            .thenAnswer((_) async => const Err(StorageFailure()));
        expect(
          (await StreamReply(chatRepo, conversations)(conv)).failureOrNull,
          isA<StorageFailure>(),
        );

        when(() => chatRepo.getMessages(conv))
            .thenAnswer((_) async => Ok([msg('u', MessageRole.user, 'q')]));
        when(() => chatRepo.saveMessage(any()))
            .thenAnswer((_) async => const Err(StorageFailure()));
        expect(
          (await StreamReply(chatRepo, conversations)(conv)).failureOrNull,
          isA<StorageFailure>(),
        );
      },
    );
  });

  group('RegenerateReply', () {
    late RegenerateReply regenerate;
    setUp(() async {
      await conversations.createConversation(
        id: conv,
        title: 't',
        createdAt: testNow,
      );
      regenerate = RegenerateReply(chat, reply);
    });

    test('drops replies after the last user message and asks again', () async {
      chat.seed([
        msg('u1', MessageRole.user, 'q1'),
        msg('a1', MessageRole.assistant, 'old', second: 1),
      ]);
      final session = (await regenerate(conv)).valueOrNull!;
      await session.updates.drain<void>();
      final ids = chat.messagesOf(conv).map((m) => m.id).toList();
      expect(ids, isNot(contains('a1')));
      expect(chat.messagesOf(conv).last.content, 'Hello there');
    });

    test('fails without any user message', () async {
      expect((await regenerate(conv)).failureOrNull, isA<ValidationFailure>());
    });
  });

  group('EditMessage', () {
    late EditMessage edit;
    setUp(() async {
      await conversations.createConversation(
        id: conv,
        title: 't',
        createdAt: testNow,
      );
      // Edits happen after the seeded history.
      final later = testNow.add(const Duration(hours: 1));
      edit = EditMessage(
        chat,
        SendMessage(chat, conversations, clock: () => later),
      );
    });

    test('replaces the last user message and drops what followed', () async {
      chat.seed([
        msg('u1', MessageRole.user, 'first'),
        msg('a1', MessageRole.assistant, 'a', second: 1),
        msg('u2', MessageRole.user, 'typo', second: 2),
        msg('a2', MessageRole.assistant, 'b', second: 3),
      ]);
      final r = await edit(
        conversationId: conv,
        messageId: 'u2',
        newText: 'fixed',
      );
      expect(r.valueOrNull!.content, 'fixed');
      expect(chat.messagesOf(conv).map((m) => m.content), [
        'first',
        'a',
        'fixed',
      ]);
    });

    test('only the last user message can be edited', () async {
      chat.seed([
        msg('u1', MessageRole.user, 'first'),
        msg('u2', MessageRole.user, 'second', second: 1),
      ]);
      expect(
        (await edit(
          conversationId: conv,
          messageId: 'u1',
          newText: 'x',
        )).failureOrNull,
        isA<ValidationFailure>(),
      );
      expect(
        (await edit(
          conversationId: conv,
          messageId: 'missing',
          newText: 'x',
        )).failureOrNull,
        isA<ValidationFailure>(),
      );
      expect(
        (await edit(
          conversationId: conv,
          messageId: 'u2',
          newText: ' ',
        )).failureOrNull,
        isA<ValidationFailure>(),
      );
    });
  });

  test('GetMessages watches and CancelReply delegates', () async {
    chat.seed([msg('u', MessageRole.user, 'q')]);
    final first = await GetMessages(chat)(conv).first;
    expect(first.valueOrNull, hasLength(1));
    CancelReply(chat)('req-1');
    expect(chat.cancelled, ['req-1']);
  });

  test('ChatMessage helpers', () {
    final m = msg(
      'a',
      MessageRole.assistant,
      ' ',
      status: MessageStatus.streaming,
    );
    expect(m.isStreaming, isTrue);
    expect(m.isUsableAsContext, isFalse);
    expect(m.failure, isNull);
    expect(MessageRole.fromName('nope'), MessageRole.assistant);
    expect(MessageStatus.fromName('nope'), MessageStatus.complete);
    final c = Conversation(
      id: 'x',
      title: 't',
      createdAt: testNow,
      updatedAt: testNow,
    );
    expect(c.title, 't');
  });
}
