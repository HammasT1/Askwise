import 'package:dio/dio.dart';

import '../../../../core/config/ai_config.dart';
import '../../domain/entities/chat_chunk.dart';
import '../models/openai_dtos.dart';

/// A backend that produces chat completions.
///
/// Implementations may throw (DioException, AiStreamException, ...); the
/// repository converts everything into `Failure` values.
abstract interface class AiProvider {
  /// Streams the reply. Cancelling [token] must end the stream promptly.
  Stream<ChatChunk> streamCompletion(ChatRequest request, CancelToken token);

  Future<List<ModelInfo>> listModels();
}
