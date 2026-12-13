import 'dart:async';

/// One dispatched Server-Sent Event.
final class SseEvent {
  const SseEvent({required this.data, this.event, this.id, this.retry});

  /// Event type. `null` means the default `message` type.
  final String? event;
  final String data;
  final String? id;
  final Duration? retry;

  bool get isDone => data.trim() == '[DONE]';

  @override
  bool operator ==(Object other) =>
      other is SseEvent &&
      other.event == event &&
      other.data == data &&
      other.id == id &&
      other.retry == retry;

  @override
  int get hashCode => Object.hash(event, data, id, retry);

  @override
  String toString() => 'SseEvent(event: $event, data: $data)';
}

/// Parses decoded text chunks into [SseEvent]s following the WHATWG
/// event-stream format.
///
/// Chunks may split anywhere: in the middle of a line, between `\r` and `\n`,
/// or in the middle of a field name. Lines end with `\n`, `\r\n` or `\r`.
/// Comment lines (starting with `:`) are ignored. A pending event without a
/// trailing blank line is flushed when the input closes, because several
/// OpenAI-compatible servers omit the final blank line.
final class SseParser extends StreamTransformerBase<String, SseEvent> {
  const SseParser();

  @override
  Stream<SseEvent> bind(Stream<String> stream) =>
      Stream<SseEvent>.eventTransformed(stream, _SseSink.new);
}

final class _SseSink implements EventSink<String> {
  _SseSink(this._out);

  final EventSink<SseEvent> _out;
  final StringBuffer _line = StringBuffer();
  final List<String> _data = [];
  String? _event;
  String? _id;
  Duration? _retry;
  bool _skipNextLf = false;

  @override
  void add(String chunk) {
    for (var i = 0; i < chunk.length; i++) {
      final ch = chunk.codeUnitAt(i);
      if (_skipNextLf) {
        _skipNextLf = false;
        if (ch == _lf) continue;
      }
      if (ch == _cr) {
        _skipNextLf = true;
        _endLine();
      } else if (ch == _lf) {
        _endLine();
      } else {
        _line.writeCharCode(ch);
      }
    }
  }

  void _endLine() {
    final line = _line.toString();
    _line.clear();

    if (line.isEmpty) {
      _dispatch();
      return;
    }
    if (line.startsWith(':')) return; // comment / keep-alive

    final colon = line.indexOf(':');
    final field = colon == -1 ? line : line.substring(0, colon);
    var value = colon == -1 ? '' : line.substring(colon + 1);
    if (value.startsWith(' ')) value = value.substring(1);

    switch (field) {
      case 'data':
        _data.add(value);
      case 'event':
        _event = value;
      case 'id':
        if (!value.contains('\u0000')) _id = value;
      case 'retry':
        final ms = int.tryParse(value);
        if (ms != null) _retry = Duration(milliseconds: ms);
      default:
        break; // unknown fields are ignored per spec
    }
  }

  void _dispatch() {
    if (_data.isNotEmpty) {
      _out.add(
        SseEvent(data: _data.join('\n'), event: _event, id: _id, retry: _retry),
      );
    }
    _data.clear();
    _event = null;
    _retry = null;
    // `id` persists across events per spec.
  }

  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      _out.addError(error, stackTrace);

  @override
  void close() {
    if (_line.isNotEmpty) _endLine();
    _dispatch();
    _out.close();
  }

  static const int _lf = 0x0A;
  static const int _cr = 0x0D;
}
