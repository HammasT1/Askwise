import 'package:askwise_ai/core/theme/app_theme.dart';
import 'package:askwise_ai/core/widgets/glass_container.dart';
import 'package:askwise_ai/features/conversations/domain/entities/conversation.dart';
import 'package:askwise_ai/features/conversations/presentation/screens/conversations_pane.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_app.dart';

void main() {
  late FakeConversationRepository repo;

  Conversation c(String id, String title, int minutesAgo) => Conversation(
    id: id,
    title: title,
    createdAt: testNow,
    updatedAt: DateTime.now().subtract(Duration(minutes: minutesAgo)),
    lastMessagePreview: 'preview of $title',
  );

  setUp(() {
    repo = FakeConversationRepository([
      c('c1', 'Flutter animations', 1),
      c('c2', 'Trip to Lisbon', 2),
      c('c3', 'Dart isolates', 3),
    ])..messageText['c3'] = ['how do flutter isolates communicate'];
  });

  Future<void> pumpPane(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/chats',
      routes: [
        GoRoute(
          path: '/chats',
          builder: (_, _) => const Scaffold(body: ConversationsPane()),
          routes: [
            GoRoute(
              path: ':id',
              builder: (_, s) =>
                  Scaffold(body: Text('chat ${s.pathParameters['id']}')),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(
          chat: FakeChatRepository(),
          conversations: repo,
        ),
        retry: (_, _) => null,
        child: MaterialApp.router(
          theme: AppTheme.dark(),
          routerConfig: router,
          builder: (_, child) => GlassSettings(enabled: false, child: child!),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1)); // entrance animation
  }

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.pump(const Duration(milliseconds: 300)); // debounce
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('lists conversations newest first', (tester) async {
    await pumpPane(tester);
    expect(find.text('Flutter animations'), findsOneWidget);
    expect(find.text('preview of Trip to Lisbon'), findsOneWidget);
    final y1 = tester.getTopLeft(find.text('Flutter animations')).dy;
    final y3 = tester.getTopLeft(find.text('Dart isolates')).dy;
    expect(y1, lessThan(y3));
  });

  testWidgets('search filters by title and message content', (tester) async {
    await pumpPane(tester);
    await search(tester, 'lisbon');
    expect(find.text('Trip to Lisbon'), findsOneWidget);
    expect(find.text('Flutter animations'), findsNothing);

    await search(tester, 'flutter');
    expect(find.text('Flutter animations'), findsOneWidget);
    expect(
      find.text('Dart isolates'),
      findsOneWidget,
      reason: 'matched message text',
    );
    expect(find.text('Trip to Lisbon'), findsNothing);

    await search(tester, 'zzz');
    expect(find.text('No matches'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Trip to Lisbon'), findsOneWidget);
  });

  testWidgets('delete shows an undo snackbar that restores the chat', (
    tester,
  ) async {
    await pumpPane(tester);
    await tester.tap(find.byTooltip('More options for Trip to Lisbon'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Trip to Lisbon'), findsNothing);
    expect(find.text('Deleted “Trip to Lisbon”'), findsOneWidget);
    expect(repo.isSoftDeleted('c2'), isTrue);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Trip to Lisbon'), findsOneWidget);
    expect(repo.isSoftDeleted('c2'), isFalse);
    expect(repo.exists('c2'), isTrue);
  });

  testWidgets('without undo the delete is purged when the snackbar closes', (
    tester,
  ) async {
    await pumpPane(tester);
    await tester.tap(find.byTooltip('More options for Dart isolates'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pump();
    // The 5 s timeout starts once the snackbar has animated in.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(repo.exists('c3'), isFalse);
  });

  testWidgets('swipe to delete', (tester) async {
    await pumpPane(tester);
    await tester.drag(find.text('Flutter animations'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(repo.isSoftDeleted('c1'), isTrue);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('rename through the dialog', (tester) async {
    await pumpPane(tester);
    await tester.tap(find.byTooltip('More options for Dart isolates'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Isolates deep dive');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Isolates deep dive'), findsOneWidget);
  });

  testWidgets('tapping a conversation opens it', (tester) async {
    await pumpPane(tester);
    await tester.tap(find.text('Trip to Lisbon'));
    await tester.pumpAndSettle();
    expect(find.text('chat c2'), findsOneWidget);
  });

  testWidgets('empty state offers a start button on phones', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeConversationRepository();
    await pumpPane(tester);
    expect(find.text('No conversations yet'), findsOneWidget);
    expect(find.text('Start a chat'), findsOneWidget);
  });

  testWidgets('empty state has no start button in two-pane mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = FakeConversationRepository();
    await pumpPane(tester);
    expect(find.text('No conversations yet'), findsOneWidget);
    expect(find.text('Start a chat'), findsNothing);
  });
}
