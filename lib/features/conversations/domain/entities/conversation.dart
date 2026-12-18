import 'package:freezed_annotation/freezed_annotation.dart';

part 'conversation.freezed.dart';

@freezed
abstract class Conversation with _$Conversation {
  const factory Conversation({
    required String id,
    required String title,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? lastMessagePreview,

    /// Custom instructions for the model; `null` means none.
    String? systemPrompt,

    /// Model id for this conversation; `null` uses the default from settings.
    String? model,
  }) = _Conversation;
}
