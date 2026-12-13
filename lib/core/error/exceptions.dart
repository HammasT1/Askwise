/// Thrown inside the data layer when a streamed AI response reports an error
/// (an SSE `error` event or an `error` object in a data payload).
///
/// It never leaves the data layer: repositories map it to a `Failure`.
class AiStreamException implements Exception {
  const AiStreamException(this.message, {this.statusCode, this.type});

  final String message;
  final int? statusCode;
  final String? type;

  @override
  String toString() => 'AiStreamException($statusCode, $type): $message';
}

/// Thrown by local data sources when persistence fails.
class StorageException implements Exception {
  const StorageException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'StorageException: $message';
}
