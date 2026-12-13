import '../repositories/chat_repository.dart';

/// Stops an in-flight reply. The partial message is kept and marked stopped
/// by [StreamReply].
final class CancelReply {
  const CancelReply(this._repository);

  final ChatRepository _repository;

  void call(String requestId) => _repository.cancelReply(requestId);
}
