/// One streamed piece of an assistant reply.
final class ChatChunk {
  const ChatChunk({this.delta = '', this.finishReason});

  final String delta;

  /// Set on the final chunk when the server reports why it stopped
  /// (`stop`, `length`, `content_filter`, ...).
  final String? finishReason;

  @override
  bool operator ==(Object other) =>
      other is ChatChunk &&
      other.delta == delta &&
      other.finishReason == finishReason;

  @override
  int get hashCode => Object.hash(delta, finishReason);

  @override
  String toString() => 'ChatChunk(${delta.length} chars, $finishReason)';
}
