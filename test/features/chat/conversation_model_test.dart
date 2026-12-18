import 'package:askwise_ai/core/config/ai_config.dart';
import 'package:askwise_ai/core/database/app_database.dart';
import 'package:askwise_ai/features/chat/data/models/openai_dtos.dart';
import 'package:askwise_ai/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_chunk.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_message.dart';
import 'package:askwise_ai/features/chat/domain/usecases/send_message.dart';
import 'package:askwise_ai/features/chat/domain/usecases/stream_reply.dart';
import 'package:askwise_ai/features/chat/presentation/screens/chat_screen.dart';
import 'package:askwise_ai/features/conversations/data/datasources/conversation_local_data_source.dart';
import 'package:askwise_ai/features/conversations/data/repositories/conversation_repository_impl.dart';
import 'package:askwise_ai/features/conversations/domain/entities/conversation.dart';
import 'package:askwise_ai/features/conversations/domain/usecases/conversation_usecases.dart';
import 'package:askwise_ai/features/settings/domain/entities/app_settings.dart';
import 'package:askwise_ai/features/settings/presentation/controllers/settings_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fakes.dart';
import '../../helpers/mocks.dart';
import '../../helpers/test_app.dart';

void main() {
  test('SetConversationModel.normalize turns blank into the default', () {
    expect(SetConversationModel.normalize(null), isNull);
    expect(SetConversationModel.normalize('  '), isNull);
    expect(SetConversationModel.normalize(' gpt-x '), 'gpt-x');
  });

  group('send and reply', () {
    late FakeChatRepository chat;
    late FakeConversationRepository conversations;

    setUp(() {
      chat = FakeChatRepository();
      conversations = FakeConversationRepository();
    });

    test(
      'the draft model is stored on creation and used for replies',
      () async {
        await SendMessage(
          chat,
          conversations,
          clock: steppingClock(),
          idGenerator: sequentialIds(),
        )(conversationId: 'c1', text: 'hi', model: 'gpt-x');
        expect(conversations.live.single.model, 'gpt-x');

        final session = await StreamReply(
          chat,
          conversations,
          clock: () => testNow.add(const Duration(minutes: 1)),
          idGenerator: sequentialIds(),
        )('c1');
        await session.valueOrNull!.updates.drain<void>();
        expect(chat.requestedModels, ['gpt-x']);
      },
    );

    test('a conversation without a model asks for the default', () async {
      await SendMessage(chat, conversations)(conversationId: 'c1', text: 'hi');
      final session = await StreamReply(
        chat,
        conversations,
        clock: () => testNow.add(const Duration(minutes: 1)),
      )('c1');
      await session.valueOrNull!.updates.drain<void>();
      expect(chat.requestedModels, [null]);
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
      when(
        () => resolver.resolve(),
      ).thenAnswer((_) async => (provider: provider, model: 'from-settings'));
      when(() => provider.streamCompletion(any(), any())).thenAnswer(
        (_) => Stream.value(const ChatChunk(delta: 'ok', finishReason: 'stop')),
      );
      repo = ChatRepositoryImpl(
        local: MockChatLocalDataSource(),
        resolver: resolver,
      );
    });

    Future<String> sentModel(String? model) async {
      await repo
          .streamReply(requestId: 'r', history: [message], model: model)
          .drain<void>();
      final request =
          verify(() => provider.streamCompletion(captureAny(), any()))
                  .captured
                  .single
              as ChatRequest;
      return request.model;
    }

    test('uses the conversation model when set', () async {
      expect(await sentModel('gpt-x'), 'gpt-x');
    });

    test('falls back to the settings model', () async {
      expect(await sentModel(null), 'from-settings');
    });
  });

  test('the database stores and clears a conversation model', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = ConversationRepositoryImpl(ConversationLocalDataSource(db));
    await repo.createConversation(
      id: 'c1',
      title: 't',
      createdAt: testNow,
      model: 'gpt-x',
    );
    expect((await repo.getConversation('c1')).valueOrNull!.model, 'gpt-x');
    await repo.setModel('c1', null);
    expect((await repo.getConversation('c1')).valueOrNull!.model, isNull);
  });

  group('chat settings sheet', () {
    Future<FakeConversationRepository> pump(
      WidgetTester tester, {
      required AiProviderKind kind,
    }) async {
      tester.view.physicalSize = const Size(430, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final conversations = FakeConversationRepository([
        Conversation(
          id: 'c1',
          title: 'Chat',
          createdAt: testNow,
          updatedAt: testNow,
        ),
      ]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...testOverrides(
              chat: FakeChatRepository(manualReplies: true),
              conversations: conversations,
              connectivity: FakeConnectivity(),
            ),
            initialSettingsProvider.overrideWithValue(
              AppSettings.defaults().copyWith(
                providerKind: kind,
                model: 'gpt-default',
                hasApiKey: true,
              ),
            ),
            availableModelsProvider.overrideWith(
              (ref) async => const [
                ModelInfo(id: 'gpt-default'),
                ModelInfo(id: 'gpt-big'),
              ],
            ),
          ],
          retry: (_, _) => null,
          child: themed(const ChatScreen(conversationId: 'c1')),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      return conversations;
    }

    testWidgets('picks a model for the conversation', (tester) async {
      final conversations = await pump(
        tester,
        kind: AiProviderKind.openAiCompatible,
      );
      expect(find.text('gpt-default'), findsOneWidget);

      await tester.tap(find.byTooltip('Chat settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('chat-model-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('gpt-big').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(conversations.live.single.model, 'gpt-big');
      expect(find.text('gpt-big'), findsOneWidget);
    });

    testWidgets('hides the model picker in demo mode', (tester) async {
      await pump(tester, kind: AiProviderKind.mock);
      await tester.tap(find.byTooltip('Chat settings'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('chat-model-menu')), findsNothing);
      expect(find.text('Model'), findsNothing);
    });
  });
}
