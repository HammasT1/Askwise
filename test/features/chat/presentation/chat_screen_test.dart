import 'package:askwise_ai/core/error/failure.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_message.dart';
import 'package:askwise_ai/features/chat/domain/entities/reply_event.dart';
import 'package:askwise_ai/features/chat/presentation/screens/chat_screen.dart';
import 'package:askwise_ai/features/conversations/domain/entities/conversation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_app.dart';

const conv = 'c1';

void main() {
  late FakeChatRepository chat;
  late FakeConversationRepository conversations;

  setUp(() {
    chat = FakeChatRepository(manualReplies: true);
    conversations = FakeConversationRepository([
      Conversation(
        id: conv,
        title: 'Dart questions',
        createdAt: testNow,
        updatedAt: testNow,
      ),
    ]);
  });

  Future<void> pumpChat(
    WidgetTester tester, {
    FakeConnectivity? connectivity,
  }) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(
          chat: chat,
          conversations: conversations,
          connectivity: connectivity ?? FakeConnectivity(),
        ),
        retry: (_, _) => null,
        child: themed(const ChatScreen(conversationId: conv)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> send(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const ValueKey('composer-input')), text);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('send-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('renders history with markdown and code blocks', (tester) async {
    chat.seed([
      ChatMessage(
        id: 'u1',
        conversationId: conv,
        role: MessageRole.user,
        content: 'What is a mixin?',
        createdAt: testNow,
      ),
      ChatMessage(
        id: 'a1',
        conversationId: conv,
        role: MessageRole.assistant,
        content: 'A **mixin** adds behaviour.\n\n```dart\nmixin Fly {}\n```',
        createdAt: testNow.add(const Duration(seconds: 1)),
      ),
    ]);
    await pumpChat(tester);

    expect(find.text('Dart questions'), findsOneWidget);
    expect(find.text('What is a mixin?'), findsOneWidget);
    expect(
      find.textContaining('adds behaviour', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.text('dart'),
      findsOneWidget,
      reason: 'code block language label',
    );
    expect(find.bySemanticsLabel('Copy dart code'), findsOneWidget);
    expect(find.byTooltip('Copy reply'), findsOneWidget);
    expect(find.byTooltip('Regenerate reply'), findsOneWidget);
    expect(find.byTooltip('Edit message'), findsOneWidget);
  });

  testWidgets('empty conversation shows the greeting and suggestions', (
    tester,
  ) async {
    await pumpChat(tester);
    expect(find.text('How can I help today?'), findsOneWidget);
    await tester.tap(find.text('Code'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.text('Write a Dart function that debounces calls'),
      findsWidgets,
    );
    expect(
      chat.messagesOf(conv).first.content,
      'Write a Dart function that debounces calls',
    );
    chat.emit(const ReplyDone());
    await tester.pump(const Duration(milliseconds: 50));
  });

  testWidgets('streams a reply with indicators; stop keeps the partial text', (
    tester,
  ) async {
    await pumpChat(tester);
    await send(tester, 'Tell me a story');

    expect(find.text('Tell me a story'), findsOneWidget);
    expect(find.byKey(const ValueKey('typing-indicator')), findsOneWidget);
    expect(find.byKey(const ValueKey('stop-button')), findsOneWidget);
    expect(find.text('Typing…'), findsOneWidget);

    chat.emit(const ReplyDelta('Once upon a time'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.textContaining('Once upon a time', findRichText: true),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('streaming-cursor')), findsOneWidget);
    expect(find.byKey(const ValueKey('typing-indicator')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('stop-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(chat.cancelled, hasLength(1));
    expect(find.text('Stopped'), findsOneWidget);
    expect(find.byKey(const ValueKey('streaming-cursor')), findsNothing);
    expect(find.byKey(const ValueKey('stop-button')), findsNothing);
    expect(
      find.textContaining('Once upon a time', findRichText: true),
      findsOneWidget,
    );
    expect(chat.messagesOf(conv).last.status, MessageStatus.stopped);
  });

  testWidgets('send button is disabled for blank input', (tester) async {
    await pumpChat(tester);
    await tester.enterText(find.byKey(const ValueKey('composer-input')), '   ');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('send-button')));
    await tester.pump();
    expect(chat.messagesOf(conv), isEmpty);
  });

  testWidgets('a failed reply shows an error card with retry and settings', (
    tester,
  ) async {
    await pumpChat(tester);
    await send(tester, 'hello');
    chat.emit(const ReplyFailed(UnauthorizedFailure()));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('API key problem'), findsOneWidget);
    expect(find.text('Open settings'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const ValueKey('stop-button')), findsOneWidget);
    chat
      ..emit(const ReplyDelta('Recovered'))
      ..emit(const ReplyDone());
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('API key problem'), findsNothing);
    expect(
      find.textContaining('Recovered', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('offline: banner shown and input disabled', (tester) async {
    await pumpChat(tester, connectivity: FakeConnectivity(online: false));
    expect(find.byKey(const ValueKey('offline-banner')), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('composer-input')),
    );
    expect(field.enabled, isFalse);
  });

  testWidgets('editing the last message fills the composer and resends', (
    tester,
  ) async {
    chat.manualReplies = false;
    await pumpChat(tester);
    await send(tester, 'teh question');
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.byTooltip('Edit message'));
    await tester.pump();
    expect(find.text('Editing your last message'), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('composer-input')),
    );
    expect(field.controller!.text, 'teh question');

    await tester.enterText(
      find.byKey(const ValueKey('composer-input')),
      'the question',
    );
    await tester.tap(find.byKey(const ValueKey('send-button')));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('the question'), findsOneWidget);
    expect(find.text('teh question'), findsNothing);
    expect(
      chat.messagesOf(conv).where((m) => m.isUser).single.content,
      'the question',
    );
  });

  testWidgets('long-press opens the message action sheet', (tester) async {
    chat.seed([
      ChatMessage(
        id: 'u1',
        conversationId: conv,
        role: MessageRole.user,
        content: 'Hold me',
        createdAt: testNow,
      ),
    ]);
    await pumpChat(tester);
    await tester.longPress(find.text('Hold me'));
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Edit and resend'), findsOneWidget);
  });

  testWidgets('chat settings apply a persona to the conversation', (
    tester,
  ) async {
    await pumpChat(tester);
    await tester.tap(find.byTooltip('Chat settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Patient tutor'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(conversations.live.single.systemPrompt, contains('patient tutor'));
    expect(find.textContaining('Patient tutor'), findsOneWidget);
  });
}
