import 'package:askwise_ai/core/database/app_database.dart';
import 'package:askwise_ai/core/error/failure.dart';
import 'package:askwise_ai/core/error/result.dart';
import 'package:askwise_ai/features/chat/data/datasources/ai_provider_resolver.dart';
import 'package:askwise_ai/features/chat/data/datasources/chat_local_data_source.dart';
import 'package:askwise_ai/features/chat/data/models/message_mapper.dart';
import 'package:askwise_ai/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_message.dart';
import 'package:askwise_ai/features/conversations/data/datasources/conversation_local_data_source.dart';
import 'package:askwise_ai/features/conversations/data/repositories/conversation_repository_impl.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/test_app.dart';

void main() {
  group('ConversationRepositoryImpl (in-memory SQLite)', () {
    late AppDatabase db;
    late ConversationRepositoryImpl repo;
    late ChatRepositoryImpl chat;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = ConversationRepositoryImpl(ConversationLocalDataSource(db));
      chat = ChatRepositoryImpl(
        local: ChatLocalDataSource(db),
        resolver: AiProviderResolver(
          loadConfig: () async => throw UnimplementedError(),
        ),
      );
    });
    tearDown(() => db.close());

    Future<void> seed(
      String id,
      String title,
      int minute, {
      String? body,
    }) async {
      await repo.createConversation(
        id: id,
        title: title,
        createdAt: testNow.add(Duration(minutes: minute)),
      );
      if (body != null) {
        await chat.saveMessage(
          ChatMessage(
            id: 'm-$id',
            conversationId: id,
            role: MessageRole.user,
            content: body,
            createdAt: testNow.add(Duration(minutes: minute)),
          ),
        );
      }
    }

    test('startup recovery stops only interrupted replies', () async {
      await seed('a', 'Alpha', 1);
      ChatMessage reply(String id, MessageStatus status) => ChatMessage(
        id: id,
        conversationId: 'a',
        role: MessageRole.assistant,
        content: 'partial',
        createdAt: testNow,
        status: status,
      );
      await chat.saveMessage(reply('r1', MessageStatus.streaming));
      await chat.saveMessage(reply('r2', MessageStatus.complete));

      expect((await chat.recoverInterruptedReplies()).valueOrNull, 1);
      final statuses = {
        for (final m in (await chat.getMessages('a')).valueOrNull!)
          m.id: m.status,
      };
      expect(statuses, {
        'r1': MessageStatus.stopped,
        'r2': MessageStatus.complete,
      });
    });

    test('lists newest first and round-trips fields', () async {
      await seed('a', 'Alpha', 1);
      await seed('b', 'Beta', 2);
      await repo.touch(
        'a',
        preview: 'latest',
        at: testNow.add(const Duration(minutes: 5)),
      );
      final list = (await repo.watchConversations().first).valueOrNull!;
      expect(list.map((c) => c.id), ['a', 'b']);
      expect(list.first.lastMessagePreview, 'latest');
      expect(list.first.createdAt, testNow.add(const Duration(minutes: 1)));
    });

    test(
      'search matches titles and message contents, case-insensitively',
      () async {
        await seed('a', 'Flutter tips', 1);
        await seed('b', 'Cooking', 2, body: 'How long to boil FLUTTER eggs?');
        await seed('c', 'Travel', 3, body: 'Lisbon in spring');
        final hits = (await repo.watchConversations(query: 'flutter').first)
            .valueOrNull!;
        expect(hits.map((c) => c.id).toSet(), {'a', 'b'});
      },
    );

    test('search treats LIKE wildcards literally', () async {
      await seed('a', '100% done', 1);
      await seed('b', '1000 things', 2);
      await seed('c', 'snake_case', 3);
      await seed('d', 'snakeXcase', 4);
      expect(
        (await repo.watchConversations(query: '0%').first)
            .valueOrNull!
            .single
            .id,
        'a',
      );
      expect(
        (await repo.watchConversations(query: 'e_c').first)
            .valueOrNull!
            .single
            .id,
        'c',
      );
      expect(ConversationLocalDataSource.likePattern(r'a\b'), r'%a\\b%');
    });

    test(
      'soft delete hides, restore brings back, purge removes with messages',
      () async {
        await seed('a', 'Alpha', 1, body: 'hello');
        await repo.softDelete('a');
        expect((await repo.watchConversations().first).valueOrNull, isEmpty);
        expect((await repo.getConversation('a')).valueOrNull, isNull);

        await repo.restore('a');
        expect((await repo.getConversation('a')).valueOrNull!.title, 'Alpha');

        await repo.softDelete('a');
        await repo.purgeDeleted(id: 'a');
        expect(await db.select(db.conversations).get(), isEmpty);
        expect(await db.select(db.messages).get(), isEmpty);
      },
    );

    test(
      'purge without id removes every soft-deleted conversation only',
      () async {
        await seed('a', 'A', 1);
        await seed('b', 'B', 2);
        await seed('c', 'C', 3);
        await repo.softDelete('a');
        await repo.softDelete('b');
        await repo.purgeDeleted();
        expect((await db.select(db.conversations).get()).map((r) => r.id), [
          'c',
        ]);
        expect(await repo.purgeDeleted(), const Ok(unit)); // nothing to do
      },
    );

    test('rename and watchConversation emit updates', () async {
      await seed('a', 'Old', 1);
      final stream = repo
          .watchConversation('a')
          .map((r) => r.valueOrNull?.title);
      final titles = <String?>[];
      final sub = stream.listen(titles.add);
      await pumpEventQueue();
      await repo.rename('a', 'New');
      await pumpEventQueue();
      await sub.cancel();
      expect(titles, ['Old', 'New']);
    });

    test('duplicate ids surface a StorageFailure', () async {
      await seed('a', 'A', 1);
      final r = await repo.createConversation(
        id: 'a',
        title: 'again',
        createdAt: testNow,
      );
      expect(r.failureOrNull, isA<StorageFailure>());
    });

    test('messages are ordered by time with millisecond precision', () async {
      await seed('a', 'A', 0);
      for (final (id, ms) in [('x', 900), ('y', 100), ('z', 500)]) {
        await chat.saveMessage(
          ChatMessage(
            id: id,
            conversationId: 'a',
            role: MessageRole.user,
            content: id,
            createdAt: testNow.add(Duration(milliseconds: ms)),
          ),
        );
      }
      final ids = (await chat.getMessages('a')).valueOrNull!.map((m) => m.id);
      expect(ids, ['y', 'z', 'x']);
      await chat.deleteMessages(['y']);
      expect((await chat.getMessages('a')).valueOrNull, hasLength(2));
    });

    test('clearConversations wipes chats', () async {
      await seed('a', 'A', 1, body: 'x');
      await db.clearConversations();
      expect(await db.select(db.conversations).get(), isEmpty);
      expect(db.schemaVersion, 1);
    });
  });

  group('ConversationRepositoryImpl (mocked data source)', () {
    late MockConversationLocalDataSource local;
    late ConversationRepositoryImpl repo;

    setUpAll(() => registerFallbackValue(const ConversationsCompanion()));

    setUp(() {
      local = MockConversationLocalDataSource();
      repo = ConversationRepositoryImpl(local);
    });

    test('maps data source errors to StorageFailure', () async {
      when(() => local.getOne(any())).thenThrow(StateError('closed'));
      when(() => local.update(any(), any())).thenThrow(StateError('closed'));
      when(() => local.purgeDeleted(id: any(named: 'id')))
          .thenThrow(StateError('closed'));
      when(() => local.watchAll(query: any(named: 'query')))
          .thenAnswer((_) => Stream.error(StateError('x')));

      expect(
        (await repo.getConversation('a')).failureOrNull,
        isA<StorageFailure>(),
      );
      expect(
        (await repo.rename('a', 't')).failureOrNull,
        isA<StorageFailure>(),
      );
      expect((await repo.softDelete('a')).failureOrNull, isA<StorageFailure>());
      expect((await repo.restore('a')).failureOrNull, isA<StorageFailure>());
      expect(
        (await repo.touch('a', preview: 'p', at: testNow)).failureOrNull,
        isA<StorageFailure>(),
      );
      expect((await repo.purgeDeleted()).failureOrNull, isA<StorageFailure>());
      expect(
        (await repo.watchConversations().first).failureOrNull,
        isA<StorageFailure>(),
      );
    });

    test('rename writes only the title column', () async {
      when(() => local.update(any(), any())).thenAnswer((_) async => 1);
      await repo.rename('a', 'Title');
      final changes =
          verify(() => local.update('a', captureAny())).captured.single
              as ConversationsCompanion;
      expect(changes.title, const Value('Title'));
      expect(changes.updatedAt, const Value<int>.absent());
    });
  });

  test('message companion stores UTC epoch millis', () {
    final m = ChatMessage(
      id: 'm',
      conversationId: 'c',
      role: MessageRole.assistant,
      content: 'x',
      createdAt: DateTime.utc(2026, 1, 1),
    );
    expect(
      m.toCompanion().createdAt.value,
      DateTime.utc(2026, 1, 1).millisecondsSinceEpoch,
    );
    expect(m.toDto().role, 'assistant');
  });
}
