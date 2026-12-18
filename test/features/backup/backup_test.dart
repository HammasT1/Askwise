import 'dart:convert';
import 'dart:typed_data';

import 'package:askwise_ai/core/database/app_database.dart';
import 'package:askwise_ai/core/di/core_providers.dart';
import 'package:askwise_ai/core/error/failure.dart';
import 'package:askwise_ai/core/files/file_service.dart';
import 'package:askwise_ai/features/backup/data/backup_local_data_source.dart';
import 'package:askwise_ai/features/backup/data/backup_repository_impl.dart';
import 'package:askwise_ai/features/backup/domain/backup_codec.dart';
import 'package:askwise_ai/features/backup/domain/backup_providers.dart';
import 'package:askwise_ai/features/backup/domain/conversation_archive.dart';
import 'package:askwise_ai/features/backup/domain/conversation_markdown.dart';
import 'package:askwise_ai/features/backup/domain/usecases/backup_usecases.dart';
import 'package:askwise_ai/features/chat/data/datasources/ai_provider_resolver.dart';
import 'package:askwise_ai/features/chat/data/datasources/chat_local_data_source.dart';
import 'package:askwise_ai/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_message.dart';
import 'package:askwise_ai/features/conversations/data/datasources/conversation_local_data_source.dart';
import 'package:askwise_ai/features/conversations/data/repositories/conversation_repository_impl.dart';
import 'package:askwise_ai/features/conversations/domain/entities/conversation.dart';
import 'package:askwise_ai/features/settings/presentation/screens/settings_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';
import '../../helpers/test_app.dart';

Conversation conversation(String id, {String title = 'Dart tips'}) =>
    Conversation(
      id: id,
      title: title,
      createdAt: testNow,
      updatedAt: testNow.add(const Duration(minutes: 1)),
      lastMessagePreview: 'Use mixins',
      systemPrompt: 'Be brief',
      model: 'gpt-x',
    );

ChatMessage message(
  String id,
  String conversationId,
  MessageRole role,
  String content, {
  int second = 0,
  MessageStatus status = MessageStatus.complete,
}) => ChatMessage(
  id: id,
  conversationId: conversationId,
  role: role,
  content: content,
  createdAt: testNow.add(Duration(seconds: second)),
  status: status,
);

ConversationArchive sampleArchive([String id = 'c1']) => ConversationArchive(
  conversation: conversation(id),
  messages: [
    message('$id-u', id, MessageRole.user, 'How do I share code?'),
    message(
      '$id-a',
      id,
      MessageRole.assistant,
      'Use **mixins**.',
      second: 1,
      status: MessageStatus.streaming,
    ),
  ],
);

/// Records saves and serves a scripted file on open.
class FakeFileService implements FileService {
  final List<({String fileName, String content, String mimeType})> saved = [];
  Uint8List? toOpen;

  @override
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    saved.add((
      fileName: fileName,
      content: utf8.decode(bytes),
      mimeType: mimeType,
    ));
    return true;
  }

  @override
  Future<Uint8List?> open({required List<String> extensions}) async => toOpen;
}

void main() {
  group('BackupCodec', () {
    test('round-trips conversations and messages', () {
      final json = BackupCodec.encode([sampleArchive()], exportedAt: testNow);
      final decoded = BackupCodec.decode(json).single;
      expect(decoded.conversation, conversation('c1'));
      expect(decoded.messages.map((m) => m.content), [
        'How do I share code?',
        'Use **mixins**.',
      ]);
      // A reply that was mid-stream is stored as stopped.
      expect(decoded.messages.last.status, MessageStatus.stopped);
    });

    test('rejects files that are not backups', () {
      for (final bad in ['nope', '{}', '[1]', '{"format":"askwise-backup"}']) {
        expect(
          () => BackupCodec.decode(bad),
          throwsA(isA<ValidationFailure>()),
          reason: bad,
        );
      }
    });

    test('rejects backups from a newer version', () {
      expect(
        () => BackupCodec.decode(
          '{"format":"askwise-backup","version":99,"conversations":[]}',
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.message,
            'message',
            contains('newer'),
          ),
        ),
      );
    });
  });

  group('ConversationMarkdown', () {
    test('formats title, instructions and turns', () {
      final archive = sampleArchive();
      final md = ConversationMarkdown.format(archive.conversation, [
        ...archive.messages,
        message(
          'err',
          'c1',
          MessageRole.assistant,
          '',
          status: MessageStatus.error,
        ),
      ], exportedAt: testNow);
      expect(md, startsWith('# Dart tips\n'));
      expect(md, contains('model: gpt-x'));
      expect(md, contains('> **Instructions:** Be brief'));
      expect(md, contains('### You\n\nHow do I share code?'));
      expect(md, contains('### Assistant\n\nUse **mixins**.'));
      expect('### Assistant'.allMatches(md), hasLength(1));
    });

    test('builds safe file names', () {
      expect(ConversationMarkdown.fileName('a/b: c?'), 'ab c.md');
      expect(ConversationMarkdown.fileName('  '), 'Askwise chat.md');
      expect(ConversationMarkdown.fileName('x' * 100), '${'x' * 60}.md');
    });
  });

  group('with a database', () {
    late AppDatabase db;
    late BackupRepositoryImpl backup;
    late ConversationRepositoryImpl conversations;
    late ChatRepositoryImpl chat;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      backup = BackupRepositoryImpl(BackupLocalDataSource(db));
      conversations = ConversationRepositoryImpl(
        ConversationLocalDataSource(db),
      );
      chat = ChatRepositoryImpl(
        local: ChatLocalDataSource(db),
        resolver: AiProviderResolver(
          loadConfig: () async => throw UnimplementedError(),
        ),
      );
    });
    tearDown(() => db.close());

    test('export then restore into an empty database', () async {
      await ImportBackup(backup)(
        BackupCodec.encode([
          sampleArchive('c1'),
          sampleArchive('c2'),
        ], exportedAt: testNow),
      );
      final exported = await ExportBackup(backup, clock: () => testNow)();
      expect(exported.valueOrNull!.fileName, 'askwise-backup-2026-03-14.json');

      final other = AppDatabase(NativeDatabase.memory());
      addTearDown(other.close);
      final restored = await ImportBackup(
        BackupRepositoryImpl(BackupLocalDataSource(other)),
      )(exported.valueOrNull!.content);
      expect(restored.valueOrNull, (conversations: 2, messages: 4));

      final rows = await BackupLocalDataSource(other).readAll();
      expect(rows.map((r) => r.conversation.systemPrompt), [
        'Be brief',
        'Be brief',
      ]);
      expect(rows.first.messages, hasLength(2));
    });

    test('restoring twice does not duplicate or lose messages', () async {
      final json = BackupCodec.encode([sampleArchive()], exportedAt: testNow);
      await ImportBackup(backup)(json);
      // A message added after the backup must survive a second restore.
      await chat.saveMessage(
        message('later', 'c1', MessageRole.user, 'New', second: 5),
      );
      await ImportBackup(backup)(json);

      expect((await chat.getMessages('c1')).valueOrNull, hasLength(3));
      expect(await db.select(db.conversations).get(), hasLength(1));
    });

    test('restore brings back a soft-deleted conversation', () async {
      await ImportBackup(backup)(
        BackupCodec.encode([sampleArchive()], exportedAt: testNow),
      );
      await conversations.softDelete('c1');
      await ImportBackup(backup)(
        BackupCodec.encode([sampleArchive()], exportedAt: testNow),
      );
      expect(
        (await conversations.getConversation('c1')).valueOrNull,
        isNotNull,
      );
    });

    test('export skips deleted chats and fails when there are none', () async {
      await ImportBackup(backup)(
        BackupCodec.encode([sampleArchive()], exportedAt: testNow),
      );
      await conversations.softDelete('c1');
      expect(
        (await ExportBackup(backup)()).failureOrNull,
        isA<ValidationFailure>(),
      );
    });
  });

  test('ExportConversationMarkdown reads the conversation', () async {
    final chat = FakeChatRepository()..seed(sampleArchive().messages);
    final conversations = FakeConversationRepository([conversation('c1')]);
    final result = await ExportConversationMarkdown(
      conversations,
      chat,
      clock: () => testNow,
    )('c1');
    expect(result.valueOrNull!.fileName, 'Dart tips.md');
    expect(result.valueOrNull!.content, contains('How do I share code?'));
    expect(
      (await ExportConversationMarkdown(conversations, chat)('missing'))
          .failureOrNull,
      isA<ValidationFailure>(),
    );
  });

  group('settings screen', () {
    testWidgets('exports and restores a backup', (tester) async {
      tester.view.physicalSize = const Size(430, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final backup = BackupRepositoryImpl(BackupLocalDataSource(db));
      await ImportBackup(backup)(
        BackupCodec.encode([sampleArchive()], exportedAt: testNow),
      );
      final files = FakeFileService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...testOverrides(
              chat: FakeChatRepository(),
              conversations: FakeConversationRepository(),
            ),
            backupRepositoryProvider.overrideWithValue(backup),
            fileServiceProvider.overrideWithValue(files),
          ],
          retry: (_, _) => null,
          child: themed(const SettingsScreen()),
        ),
      );
      await tester.pump();

      await tester.runAsync(() async {
        await tester.tap(find.text('Export backup'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      expect(files.saved.single.mimeType, 'application/json');
      expect(find.text('Backup saved'), findsOneWidget);

      files.toOpen = utf8.encode(
        BackupCodec.encode([sampleArchive('c9')], exportedAt: testNow),
      );
      await tester.runAsync(() async {
        await tester.tap(find.text('Restore from backup'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      expect(find.text('Restored 1 chat (2 messages)'), findsOneWidget);
    });
  });
}
