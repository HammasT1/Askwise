import 'package:askwise_ai/core/network/sse_parser.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<SseEvent>> parse(List<String> chunks) =>
    Stream.fromIterable(chunks).transform(const SseParser()).toList();

void main() {
  group('SseParser', () {
    test('parses simple data events', () async {
      final events = await parse(['data: a\n\ndata: b\n\n']);
      expect(events.map((e) => e.data), ['a', 'b']);
    });

    test('reassembles lines split across chunks', () async {
      final events = await parse([
        'da',
        'ta: hel',
        'lo\n',
        '\n',
        'data:',
        ' world\n\n',
      ]);
      expect(events.map((e) => e.data), ['hello', 'world']);
    });

    test('handles CRLF, including CR and LF in different chunks', () async {
      final events = await parse(['data: one\r', '\n\r\n', 'data: two\r\r']);
      expect(events.map((e) => e.data), ['one', 'two']);
    });

    test('joins multi-line data with newlines', () async {
      final events = await parse(['data: line1\ndata: line2\n\n']);
      expect(events.single.data, 'line1\nline2');
    });

    test('ignores comments and unknown fields', () async {
      final events = await parse([': keep-alive\nfoo: bar\ndata: x\n\n']);
      expect(events.single.data, 'x');
    });

    test('reads event type, id and retry', () async {
      final events = await parse([
        'event: error\nid: 7\nretry: 1500\ndata: {}\n\n',
      ]);
      final e = events.single;
      expect(e.event, 'error');
      expect(e.id, '7');
      expect(e.retry, const Duration(milliseconds: 1500));
    });

    test('keeps the last id across events and resets event type', () async {
      final events = await parse(['event: a\nid: 1\ndata: x\n\ndata: y\n\n']);
      expect(events[1].event, isNull);
      expect(events[1].id, '1');
    });

    test('does not strip more than one leading space', () async {
      final events = await parse(['data:  padded\n\n']);
      expect(events.single.data, ' padded');
    });

    test('field without colon has an empty value', () async {
      final events = await parse(['data\n\n']);
      expect(events.single.data, '');
    });

    test('blank lines without data dispatch nothing', () async {
      expect(await parse(['\n\n\n']), isEmpty);
    });

    test('flushes a trailing event when the stream ends', () async {
      final events = await parse(['data: [DONE]']);
      expect(events.single.isDone, isTrue);
    });

    test('recognises the [DONE] sentinel', () async {
      final events = await parse(['data: {"x":1}\n\ndata: [DONE]\n\n']);
      expect(events.first.isDone, isFalse);
      expect(events.last.isDone, isTrue);
    });

    test('forwards upstream errors', () async {
      final stream = Stream<String>.error(StateError('x'))
          .transform(const SseParser());
      await expectLater(stream, emitsError(isA<StateError>()));
    });

    test('value equality', () {
      expect(const SseEvent(data: 'a'), const SseEvent(data: 'a'));
      expect(
        const SseEvent(data: 'a').hashCode,
        const SseEvent(data: 'a').hashCode,
      );
      expect(const SseEvent(data: 'a').toString(), contains('a'));
    });
  });
}
