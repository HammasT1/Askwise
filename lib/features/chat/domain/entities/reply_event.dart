import '../../../../core/error/failure.dart';

/// Low-level events produced by [ChatRepository.streamReply]. The stream
/// never errors: failures arrive as [ReplyFailed] and exactly one terminal
/// event ([ReplyDone], [ReplyCancelled] or [ReplyFailed]) ends it.
sealed class ReplyEvent {
  const ReplyEvent();
}

final class ReplyDelta extends ReplyEvent {
  const ReplyDelta(this.text);
  final String text;

  @override
  bool operator ==(Object other) => other is ReplyDelta && other.text == text;

  @override
  int get hashCode => text.hashCode;
}

final class ReplyDone extends ReplyEvent {
  const ReplyDone();
}

final class ReplyCancelled extends ReplyEvent {
  const ReplyCancelled();
}

final class ReplyFailed extends ReplyEvent {
  const ReplyFailed(this.failure);
  final Failure failure;
}
