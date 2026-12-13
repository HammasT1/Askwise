import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:askwise_ai/core/config/ai_config.dart';
import 'package:askwise_ai/core/error/exceptions.dart';
import 'package:askwise_ai/core/error/failure.dart';
import 'package:askwise_ai/core/error/result.dart';
import 'package:askwise_ai/core/network/dio_client.dart';
import 'package:askwise_ai/core/network/retry_policy.dart';
import 'package:askwise_ai/features/chat/data/datasources/ai_provider_resolver.dart';
import 'package:askwise_ai/features/chat/data/datasources/mock_ai_provider.dart';
import 'package:askwise_ai/features/chat/data/datasources/openai_compatible_provider.dart';
import 'package:askwise_ai/features/chat/data/models/openai_dtos.dart';
import 'package:askwise_ai/features/chat/domain/entities/chat_chunk.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

Stream<List<int>> bytes(List<String> chunks) =>
    Stream.fromIterable(chunks.map(utf8.encode));

String chunk(String content, {String? finish}) => jsonEncode({
  'choices': [
    {
      'index': 0,
      'delta': {'content': content},
      'finish_reason': finish,
    },
  ],
});

/// Replies with a canned body (SSE or JSON) and records the request.
class StubAdapter implements HttpClientAdapter {
  StubAdapter({this.status = 200, this.body = '', this.stream});

  final int status;
  final String body;
  final Stream<Uint8List>? stream;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    if (stream != null) {
      return ResponseBody(
        stream!,
        status,
        headers: {
          Headers.contentTypeHeader: ['text/event-stream'],
        },
      );
    }
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const request = ChatRequest(
  model: 'gpt-test',
  messages: [ChatMessageDto(role: 'user', content: 'hi')],
);

void main() {
  group('OpenAiCompatibleProvider.parseCompletionStream', () {
    Future<List<ChatChunk>> parse(List<String> raw) =>
        OpenAiCompatibleProvider.parseCompletionStream(
          bytes(raw),
          CancelToken(),
        ).toList();

    test('emits deltas, stops at [DONE]', () async {
      final chunks = await parse([
        'data: ${chunk('Hel')}\n\n',
        'data: ${chunk('lo')}\n\ndata: ${chunk('', finish: 'stop')}\n\n',
        'data: [DONE]\n\n',
        'data: ${chunk('ignored')}\n\n',
      ]);
      expect(chunks.map((c) => c.delta), ['Hel', 'lo', '']);
      expect(chunks.last.finishReason, 'stop');
    });

    test('handles payloads split across network chunks', () async {
      final payload = 'data: ${chunk('split')}\n\n';
      final chunks = await parse([
        payload.substring(0, 17),
        payload.substring(17),
      ]);
      expect(chunks.single.delta, 'split');
    });

    test('decodes multi-byte UTF-8 split across chunks', () async {
      final encoded = utf8.encode('data: ${chunk('héllo 👋')}\n\n');
      final stream = Stream.fromIterable([
        encoded.sublist(0, 45),
        encoded.sublist(45),
      ]);
      final chunks = await OpenAiCompatibleProvider.parseCompletionStream(
        stream,
        CancelToken(),
      ).toList();
      expect(chunks.single.delta, 'héllo 👋');
    });

    test('skips keep-alives, non-JSON and empty choices', () async {
      final chunks = await parse([
        ': ping\n\n',
        'data: not json\n\n',
        'data: [1,2]\n\n',
        'data: {"choices":[]}\n\n',
        'data: ${chunk('ok')}\n\n',
      ]);
      expect(chunks.single.delta, 'ok');
    });

    test('throws on error events with status inferred from the type', () async {
      await expectLater(
        parse([
          'event: error\ndata: {"error":{"message":"bad key","type":"invalid_api_key"}}\n\n',
        ]),
        throwsA(
          isA<AiStreamException>().having((e) => e.statusCode, 'status', 401),
        ),
      );
      await expectLater(
        parse([
          'event: error\ndata: {"message":"slow","code":"rate_limit_exceeded"}\n\n',
        ]),
        throwsA(
          isA<AiStreamException>().having((e) => e.statusCode, 'status', 429),
        ),
      );
      await expectLater(
        parse(['event: error\ndata: plain text\n\n']),
        throwsA(
          isA<AiStreamException>().having(
            (e) => e.message,
            'message',
            'plain text',
          ),
        ),
      );
    });

    test('throws on error objects inside data payloads', () async {
      await expectLater(
        parse([
          'data: {"error":{"message":"boom","type":"server_error","code":503}}\n\n',
        ]),
        throwsA(
          isA<AiStreamException>().having((e) => e.statusCode, 'status', 503),
        ),
      );
      await expectLater(
        parse([
          'data: {"error":{"message":"bad","type":"invalid_request_error"}}\n\n',
        ]),
        throwsA(
          isA<AiStreamException>().having((e) => e.statusCode, 'status', 400),
        ),
      );
    });

    test(
      'cancelling closes the stream even if the server goes quiet',
      () async {
        final token = CancelToken();
        final source = StreamController<List<int>>();
        final out = <ChatChunk>[];
        final done = OpenAiCompatibleProvider.parseCompletionStream(
          source.stream,
          token,
        ).forEach(out.add);
        source.add(utf8.encode('data: ${chunk('a')}\n\n'));
        await Future<void>.delayed(Duration.zero);
        token.cancel();
        await done.timeout(const Duration(seconds: 1));
        expect(out.single.delta, 'a');
        await source.close();
      },
    );
  });

  group('OpenAiCompatibleProvider over HTTP', () {
    test('posts a streaming request and parses the SSE body', () async {
      final adapter = StubAdapter(
        stream: Stream.value(
          Uint8List.fromList(
            utf8.encode('data: ${chunk('Hi!')}\n\ndata: [DONE]\n\n'),
          ),
        ),
      );
      final dio = createDioClient(
        baseUrl: 'https://api.test/v1',
        apiKey: () => 'sk-test',
        retryPolicy: RetryPolicy.none(),
        enableLogging: false,
        adapter: adapter,
      );
      final chunks = await OpenAiCompatibleProvider(dio)
          .streamCompletion(request, CancelToken())
          .toList();
      expect(chunks.single.delta, 'Hi!');
      expect(adapter.last!.path, '/chat/completions');
      expect(adapter.last!.headers['Authorization'], 'Bearer sk-test');
      expect((adapter.last!.data as Map)['stream'], isTrue);
      expect((adapter.last!.data as Map)['model'], 'gpt-test');
    });

    test('surfaces HTTP errors as DioException', () async {
      final dio = createDioClient(
        baseUrl: 'https://api.test/v1',
        retryPolicy: RetryPolicy.none(),
        enableLogging: false,
        adapter: StubAdapter(status: 401, body: '{}'),
      );
      await expectLater(
        OpenAiCompatibleProvider(dio)
            .streamCompletion(request, CancelToken())
            .toList(),
        throwsA(isA<DioException>()),
      );
    });

    test('lists models sorted by id', () async {
      final dio = createDioClient(
        baseUrl: 'https://api.test/v1',
        enableLogging: false,
        adapter: StubAdapter(
          body: jsonEncode({
            'data': [
              {'id': 'b-model', 'owned_by': 'x'},
              {'id': 'a-model'},
            ],
          }),
        ),
      );
      final models = await OpenAiCompatibleProvider(dio).listModels();
      expect(models.map((m) => m.id), ['a-model', 'b-model']);
      expect(models.last.ownedBy, 'x');
    });
  });

  group('MockAiProvider', () {
    test('streams a realistic reply word by word and finishes', () async {
      final chunks = await MockAiProvider.instant()
          .streamCompletion(request, CancelToken())
          .toList();
      expect(chunks.length, greaterThan(10));
      expect(chunks.last.finishReason, 'stop');
      expect(chunks.map((c) => c.delta).join(), contains('Askwise'));
    });

    test('stops promptly when cancelled', () async {
      final token = CancelToken();
      final provider = MockAiProvider(
        firstTokenDelay: Duration.zero,
        tokenDelay: const Duration(milliseconds: 5),
      );
      final received = <ChatChunk>[];
      await for (final c in provider.streamCompletion(request, token)) {
        received.add(c);
        if (received.length == 3) token.cancel();
      }
      expect(received.length, 3);
    });

    test('cancel before the first token yields nothing', () async {
      final token = CancelToken()..cancel();
      final provider = MockAiProvider(
        firstTokenDelay: const Duration(milliseconds: 5),
      );
      expect(await provider.streamCompletion(request, token).toList(), isEmpty);
    });

    test('simulates failures for /error prompts', () async {
      Future<Object?> errorFor(String prompt) async {
        try {
          await MockAiProvider.instant()
              .streamCompletion(
                ChatRequest(
                  model: 'm',
                  messages: [ChatMessageDto(role: 'user', content: prompt)],
                ),
                CancelToken(),
              )
              .drain<void>();
        } catch (e) {
          return e;
        }
        return null;
      }

      expect(
        await errorFor('/error key'),
        isA<AiStreamException>().having((e) => e.statusCode, 's', 401),
      );
      expect(
        await errorFor('/error rate'),
        isA<AiStreamException>().having((e) => e.statusCode, 's', 429),
      );
      expect(await errorFor('/error network'), isA<DioException>());
      expect(
        await errorFor('/error'),
        isA<AiStreamException>().having((e) => e.statusCode, 's', 500),
      );
    });

    test('shapes answers by prompt', () {
      expect(MockAiProvider.compose('write dart code'), contains('```dart'));
      expect(MockAiProvider.compose('compare A vs B'), contains('| Aspect'));
      expect(MockAiProvider.compose('tips for sleep'), contains('1. **'));
      expect(
        MockAiProvider.compose('why is the sky blue', turn: 3),
        contains('Building on'),
      );
      expect(MockAiProvider.compose(''), contains('your question'));
      expect(MockAiProvider.compose('x' * 100), contains('…'));
    });

    test('lists mock models', () async {
      expect(await MockAiProvider().listModels(), MockAiProvider.models);
    });
  });

  group('AiProviderResolver', () {
    const mockConfig = AiConfig(
      kind: AiProviderKind.mock,
      baseUrl: 'u',
      model: 'm1',
    );

    test(
      'builds a provider and reuses it while the config is unchanged',
      () async {
        var config = mockConfig;
        var built = 0;
        final resolver = AiProviderResolver(
          loadConfig: () async => Ok(config),
          factory: (c) {
            built++;
            return MockAiProvider.instant();
          },
        );
        final a = await resolver.resolve();
        final b = await resolver.resolve();
        expect(identical(a.provider, b.provider), isTrue);
        expect(a.model, 'm1');
        config = const AiConfig(
          kind: AiProviderKind.mock,
          baseUrl: 'u',
          model: 'm2',
        );
        expect((await resolver.resolve()).model, 'm2');
        expect(built, 2);
      },
    );

    test('requires a key for the real provider', () async {
      final resolver = AiProviderResolver(
        loadConfig: () async => const Ok(
          AiConfig(
            kind: AiProviderKind.openAiCompatible,
            baseUrl: 'https://x',
            model: 'm',
          ),
        ),
      );
      await expectLater(
        resolver.resolve(),
        throwsA(isA<UnauthorizedFailure>()),
      );
    });

    test('rethrows config load failures', () async {
      final resolver = AiProviderResolver(
        loadConfig: () async => const Err(StorageFailure()),
      );
      await expectLater(resolver.resolve(), throwsA(isA<StorageFailure>()));
    });

    test('default factory picks the implementation by kind', () {
      expect(
        AiProviderResolver.defaultFactory(mockConfig),
        isA<MockAiProvider>(),
      );
      expect(
        AiProviderResolver.defaultFactory(
          const AiConfig(
            kind: AiProviderKind.openAiCompatible,
            baseUrl: 'https://x',
            model: 'm',
            apiKey: 'k',
          ),
        ),
        isA<OpenAiCompatibleProvider>(),
      );
    });
  });

  test('DTO json round trip uses snake_case and omits nulls', () {
    final json = request.toJson();
    expect(json.containsKey('temperature'), isFalse);
    expect(ChatRequest.fromJson(json), request);
    final dto = CompletionChunkDto.fromJson(
      jsonDecode(chunk('x', finish: 'stop')) as Map<String, dynamic>,
    );
    expect(dto.choices.single.finishReason, 'stop');
    expect(
      ModelListDto.fromJson({
        'data': [
          {'id': 'a', 'owned_by': 'o'},
        ],
      }).data.single.ownedBy,
      'o',
    );
    expect(const ChatChunk(delta: 'a'), const ChatChunk(delta: 'a'));
    expect(
      const ChatChunk(delta: 'a').hashCode,
      const ChatChunk(delta: 'a').hashCode,
    );
    expect(const ChatChunk(delta: 'abc').toString(), contains('3 chars'));
  });
}
