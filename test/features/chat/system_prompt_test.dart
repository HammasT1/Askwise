import 'package:askwise_ai/core/database/app_database.dart';
import 'package:askwise_ai/core/error/failure.dart';
import 'package:askwise_ai/features/chat/data/datasources/mock_ai_provider.dart';
import 'package:askwise_ai/features/chat/data/models/openai_dtos.dart';
import 'package:askwise_ai/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_chunk.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_message.dart';
import 'package:askwise_ai/features/chat/domain/usecases/send_message.dart';
import 'package:askwise_ai/features/chat/domain/usecases/stream_reply.dart';
import 'package:askwise_ai/features/conversations/data/datasources/conversation_local_data_source.dart';
import 'package:askwise_ai/features/conversations/data/repositories/conversation_repository_impl.dart';
import 'package:askwise_ai/features/conversations/domain/personas.dart';
import 'package:askwise_ai/features/conversations/domain/usecases/conversation_usecases.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mocks.dart';
import '../../helpers/test_app.dart';

/// Opens a database whose file was created by schema version 1.
AppDatabase openV1Database() => AppDatabase(
  NativeDatabase.memory(
    setup: (raw) {
      raw
        ..execute(
          'CREATE TABLE conversations (id TEXT NOT NULL, title TEXT NOT NULL, '
          'last_message_preview TEXT NULL, created_at INTEGER NOT NULL, '
          'updated_at INTEGER NOT NULL, is_deleted INTEGER NOT NULL '
          'DEFAULT 0 CHECK (is_deleted IN (0, 1)), PRIMARY KEY (id))',
        )
        ..execute(
          'CREATE TABLE messages (id TEXT NOT NULL, conversation_id TEXT NOT '
          'NULL REFERENCES conversations (id) ON DELETE CASCADE, role TEXT '
          'NOT NULL, content TEXT NOT NULL, status TEXT NOT NULL, '
          'failure_code TEXT NULL, created_at INTEGER NOT NULL, '
          'PRIMARY KEY (id))',
        )
        ..execute(
          'CREATE TABLE key_values (key TEXT NOT NULL, value TEXT NOT NULL, '
          'PRIMARY KEY (key))',
        )
        ..execute(
          "INSERT INTO conversations VALUES ('old', 'Old chat', NULL, 1, 1, 0)",
        )
        ..execute('PRAGMA user_version = 1');
    },
  ),
);

void main() {
  group('SetSystemPrompt', () {
    test('normalizes blank to null and trims', () {
      expect(SetSystemPrompt.normalize(null).valueOrNull, isNull);
      expect(SetSystemPrompt.normalize('   ').valueOrNull, isNull);
      expect(SetSystemPrompt.normalize('  Be brief ').valueOrNull, 'Be brief');
    });

    test('rejects instructions over the limit', () async {
      final repo = FakeConversationRepository();
      final result = await SetSystemPrompt(repo)(
        'c1',
        'x' * (SetSystemPrompt.maxLength + 1),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('stores the cleaned prompt', () async {
      final repo = FakeConversationRepository();
      await repo.createConversation(id: 'c1', title: 't', createdAt: testNow);
      await SetSystemPrompt(repo)('c1', ' Be brief ');
      expect(repo.live.single.systemPrompt, 'Be brief');
      await SetSystemPrompt(repo)('c1', '');
      expect(repo.live.single.systemPrompt, isNull);
    });
  });

  test('Persona.matching finds presets by exact prompt', () {
    final preset = Persona.presets.first;
    expect(Persona.matching(preset.prompt), preset);
    expect(Persona.matching('something else'), isNull);
    expect(Persona.matching(null), isNull);
  });

  group('send and reply', () {
    late FakeChatRepository chat;
    late FakeConversationRepository conversations;

    setUp(() {
      chat = FakeChatRepository();
      conversations = FakeConversationRepository();
    });

    test('the first message creates the conversation with the draft '
        'instructions, and replies send them', () async {
      await SendMessage(
        chat,
        conversations,
        clock: steppingClock(),
        idGenerator: sequentialIds(),
      )(conversationId: 'c1', text: 'hi', systemPrompt: 'Be brief');
      expect(conversations.live.single.systemPrompt, 'Be brief');

      final session = await StreamReply(
        chat,
        conversations,
        clock: () => testNow.add(const Duration(minutes: 1)),
        idGenerator: sequentialIds(),
      )('c1');
      await session.valueOrNull!.updates.drain<void>();
      expect(chat.requestedSystemPrompts, ['Be brief']);
    });

    test('a later message does not overwrite existing instructions', () async {
      await conversations.createConversation(
        id: 'c1',
        title: 't',
        createdAt: testNow,
        systemPrompt: 'Keep me',
      );
      await SendMessage(chat, conversations)(
        conversationId: 'c1',
        text: 'hi',
        systemPrompt: 'Ignored',
      );
      expect(conversations.live.single.systemPrompt, 'Keep me');
    });
  });

  group('ChatRepositoryImpl', () {
    late AiProviderMock provider;
    late ChatRepositoryImpl repo;
    final message = ChatMessage(
      id: 'm1',
      conversationId: 'c1',
      role: MessageRole.user,
      content: 'hello',
      createdAt: testNow,
    );

    setUpAll(() {
      registerFallbackValue(FakeChatRequest());
      registerFallbackValue(FakeCancelToken());
    });

    setUp(() {
      provider = AiProviderMock();
      final resolver = MockAiProviderResolver();
      when(() => resolver.resolve())
          .thenAnswer((_) async => (provider: provider, model: 'm'));
      when(() => provider.streamCompletion(any(), any())).thenAnswer(
        (_) => Stream.value(const ChatChunk(delta: 'ok', finishReason: 'stop')),
      );
      repo = ChatRepositoryImpl(
        local: MockChatLocalDataSource(),
        resolver: resolver,
      );
    });

    Future<List<ChatMessageDto>> sent({String? systemPrompt}) async {
      await repo
          .streamReply(
            requestId: 'r',
            history: [message],
            systemPrompt: systemPrompt,
          )
          .drain<void>();
      final request =
          verify(() => provider.streamCompletion(captureAny(), any()))
                  .captured
                  .single
              as ChatRequest;
      return request.messages;
    }

    test('sends instructions first as the system message', () async {
      final messages = await sent(systemPrompt: 'Be brief');
      expect(messages.map((m) => m.role), ['system', 'user']);
      expect(messages.first.content, 'Be brief');
    });

    test('sends no system message without instructions', () async {
      expect((await sent(systemPrompt: '  ')).map((m) => m.role), ['user']);
    });
  });

  group('MockAiProvider', () {
    test('notes the instructions it received', () async {
      final chunks = await MockAiProvider.instant()
          .streamCompletion(
            const ChatRequest(
              model: 'm',
              messages: [
                ChatMessageDto(role: 'system', content: 'Talk like a pirate'),
                ChatMessageDto(role: 'user', content: 'hello'),
              ],
            ),
            CancelToken(),
          )
          .toList();
      final text = chunks.map((c) => c.delta).join();
      expect(text, contains('Talk like a pirate'));
    });

    test('instructionsNote is empty without instructions', () {
      expect(MockAiProvider.instructionsNote(null), isEmpty);
      expect(MockAiProvider.instructionsNote('  '), isEmpty);
    });
  });

  group('database', () {
    test('stores and updates instructions', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = ConversationRepositoryImpl(ConversationLocalDataSource(db));
      await repo.createConversation(
        id: 'c1',
        title: 't',
        createdAt: testNow,
        systemPrompt: 'Be brief',
      );
      expect(
        (await repo.getConversation('c1')).valueOrNull!.systemPrompt,
        'Be brief',
      );
      await repo.setSystemPrompt('c1', null);
      expect(
        (await repo.getConversation('c1')).valueOrNull!.systemPrompt,
        isNull,
      );
    });

    test(
      'upgrades a version 1 database to the latest and keeps its chats',
      () async {
        final db = openV1Database();
        addTearDown(db.close);
        final repo = ConversationRepositoryImpl(
          ConversationLocalDataSource(db),
        );
        final old = (await repo.getConversation('old')).valueOrNull!;
        expect(old.title, 'Old chat');
        expect(old.systemPrompt, isNull);
        expect((await repo.setSystemPrompt('old', 'New')).isOk, isTrue);
        expect(
          (await repo.getConversation('old')).valueOrNull!.systemPrompt,
          'New',
        );
        expect((await repo.setModel('old', 'gpt-x')).isOk, isTrue);
        expect((await repo.getConversation('old')).valueOrNull!.model, 'gpt-x');
      },
    );
  });
}
