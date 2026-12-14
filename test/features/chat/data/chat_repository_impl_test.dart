import 'dart:async';

import 'package:askwise_ai/core/database/app_database.dart';
import 'package:askwise_ai/core/error/failure.dart';
import 'package:askwise_ai/core/error/result.dart';
import 'package:askwise_ai/features/chat/data/datasources/mock_ai_provider.dart';
import 'package:askwise_ai/features/chat/data/models/message_mapper.dart';
import 'package:askwise_ai/features/chat/data/models/openai_dtos.dart';
import 'package:askwise_ai/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_chunk.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_message.dart';
import 'package:askwise_ai/features/chat/domain/entities/reply_event.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/test_app.dart';

final message = ChatMessage(
  id: 'm1',
  conversationId: 'c1',
  role: MessageRole.user,
  content: 'hello',
  createdAt: testNow,
);

MessageRow row({String status = 'complete', String? failure}) => MessageRow(
  id: 'm1',
  conversationId: 'c1',
  role: 'user',
  content: 'hello',
  status: status,
  failureCode: failure,
  createdAt: testNow.toUtc().millisecondsSinceEpoch,
);

void main() {
  late MockChatLocalDataSource local;
  late MockAiProviderResolver resolver;
  late AiProviderMock provider;
  late ChatRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(FakeChatRequest());
    registerFallbackValue(FakeCancelToken());
    registerFallbackValue(message.toCompanion());
  });

  setUp(() {
    local = MockChatLocalDataSource();
    resolver = MockAiProviderResolver();
    provider = AiProviderMock();
    repo = ChatRepositoryImpl(local: local, resolver: resolver);
    when(() => resolver.resolve())
        .thenAnswer((_) async => (provider: provider, model: 'm'));
  });

  group('local operations', () {
    test('maps rows to entities', () async {
      when(() => local.getMessages('c1')).thenAnswer((_) async => [row()]);
      final r = await repo.getMessages('c1');
      expect(r.valueOrNull, [message]);
    });

    test('a streaming row reads back as streaming (live reply)', () async {
      when(() => local.getMessages('c1'))
          .thenAnswer((_) async => [row(status: 'streaming')]);
      expect(
        (await repo.getMessages('c1')).valueOrNull!.single.status,
        MessageStatus.streaming,
      );
    });

    test('recoverInterruptedReplies reports rows changed', () async {
      when(() => local.stopInterruptedReplies()).thenAnswer((_) async => 2);
      expect((await repo.recoverInterruptedReplies()).valueOrNull, 2);
    });

    test('recoverInterruptedReplies maps storage errors', () async {
      when(() => local.stopInterruptedReplies())
          .thenThrow(Exception('disk full'));
      expect(
        (await repo.recoverInterruptedReplies()).failureOrNull,
        isA<StorageFailure>(),
      );
    });

    test('keeps the failure code', () async {
      when(
        () => local.getMessages('c1'),
      ).thenAnswer((_) async => [row(status: 'error', failure: 'rateLimited')]);
      expect(
        (await repo.getMessages('c1')).valueOrNull!.single.failureCode,
        FailureCode.rateLimited,
      );
    });

    test('watch maps rows and converts errors to StorageFailure', () async {
      when(() => local.watchMessages('c1')).thenAnswer(
        (_) => Stream.multi((c) {
          c
            ..add([row()])
            ..addError(StateError('db closed'))
            ..close();
        }),
      );
      final events = await repo.watchMessages('c1').toList();
      expect(events.first.valueOrNull, [message]);
      expect(events.last.failureOrNull, isA<StorageFailure>());
    });

    test('save and delete delegate and map errors', () async {
      when(() => local.upsert(any())).thenAnswer((_) async {});
      expect(await repo.saveMessage(message), const Ok(unit));
      verify(() => local.upsert(any())).called(1);

      when(() => local.deleteMessages(any())).thenThrow(StateError('x'));
      expect(
        (await repo.deleteMessages(['m1'])).failureOrNull,
        isA<StorageFailure>(),
      );
      expect(await repo.deleteMessages([]), const Ok(unit));

      when(() => local.getMessages('c1')).thenThrow(StateError('x'));
      expect(
        (await repo.getMessages('c1')).failureOrNull,
        isA<StorageFailure>(),
      );
    });
  });

  group('streamReply', () {
    test('emits deltas then done, sending history as DTOs', () async {
      when(() => provider.streamCompletion(any(), any())).thenAnswer(
        (_) => Stream.fromIterable(const [
          ChatChunk(delta: 'Hi'),
          ChatChunk(),
          ChatChunk(delta: '!', finishReason: 'stop'),
        ]),
      );
      final events = await repo
          .streamReply(requestId: 'r', history: [message])
          .toList();
      expect(events, [
        const ReplyDelta('Hi'),
        const ReplyDelta('!'),
        isA<ReplyDone>(),
      ]);
      final sent = verify(() => provider.streamCompletion(captureAny(), any()))
          .captured
          .single;
      expect((sent as ChatRequest).messages.single.content, 'hello');
    });

    test('maps provider errors to ReplyFailed', () async {
      when(() => provider.streamCompletion(any(), any())).thenAnswer(
        (_) => Stream.error(
          DioException(
            requestOptions: RequestOptions(path: '/'),
            type: DioExceptionType.badResponse,
            response: Response<void>(
              requestOptions: RequestOptions(path: '/'),
              statusCode: 401,
            ),
          ),
        ),
      );
      final events = await repo
          .streamReply(requestId: 'r', history: [message])
          .toList();
      expect(
        events.single,
        isA<ReplyFailed>().having(
          (e) => e.failure,
          'f',
          isA<UnauthorizedFailure>(),
        ),
      );
    });

    test('maps resolver failures (missing key) to ReplyFailed', () async {
      when(() => resolver.resolve()).thenThrow(const UnauthorizedFailure());
      final events = await repo
          .streamReply(requestId: 'r', history: [message])
          .toList();
      expect(
        (events.single as ReplyFailed).failure,
        isA<UnauthorizedFailure>(),
      );
    });

    test(
      'cancelReply cancels the in-flight token and ends with ReplyCancelled',
      () async {
        when(() => provider.streamCompletion(any(), any())).thenAnswer(
          (inv) =>
              MockAiProvider(
                firstTokenDelay: Duration.zero,
                tokenDelay: const Duration(milliseconds: 2),
              ).streamCompletion(
                inv.positionalArguments[0] as ChatRequest,
                inv.positionalArguments[1] as CancelToken,
              ),
        );
        final events = <ReplyEvent>[];
        final done = Completer<void>();
        repo.streamReply(requestId: 'r', history: [message]).listen((e) {
          events.add(e);
          if (events.length == 2) repo.cancelReply('r');
        }, onDone: done.complete);
        await done.future;
        expect(events.last, isA<ReplyCancelled>());
        expect(events.whereType<ReplyDelta>().length, lessThan(6));
        repo.cancelReply('unknown'); // no-op
      },
    );

    test(
      'a cancel error from the transport is reported as cancelled',
      () async {
        when(() => provider.streamCompletion(any(), any())).thenAnswer(
          (_) => Stream.error(
            DioException(
              requestOptions: RequestOptions(path: '/'),
              type: DioExceptionType.cancel,
            ),
          ),
        );
        final events = await repo
            .streamReply(requestId: 'r', history: [message])
            .toList();
        expect(events.single, isA<ReplyCancelled>());
      },
    );
  });
}
