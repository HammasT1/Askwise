import 'package:freezed_annotation/freezed_annotation.dart';

part 'openai_dtos.freezed.dart';
part 'openai_dtos.g.dart';

/// Body of `POST /chat/completions`.
@freezed
abstract class ChatRequest with _$ChatRequest {
  const factory ChatRequest({
    required String model,
    required List<ChatMessageDto> messages,
    @Default(true) bool stream,
    double? temperature,
  }) = _ChatRequest;

  factory ChatRequest.fromJson(Map<String, dynamic> json) =>
      _$ChatRequestFromJson(json);
}

@freezed
abstract class ChatMessageDto with _$ChatMessageDto {
  const factory ChatMessageDto({
    required String role,
    required String content,
  }) = _ChatMessageDto;

  factory ChatMessageDto.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageDtoFromJson(json);
}

/// One `data:` payload of a streamed completion.
@freezed
abstract class CompletionChunkDto with _$CompletionChunkDto {
  const factory CompletionChunkDto({
    @Default(<ChunkChoiceDto>[]) List<ChunkChoiceDto> choices,
    ApiErrorDto? error,
  }) = _CompletionChunkDto;

  factory CompletionChunkDto.fromJson(Map<String, dynamic> json) =>
      _$CompletionChunkDtoFromJson(json);
}

@freezed
abstract class ChunkChoiceDto with _$ChunkChoiceDto {
  const factory ChunkChoiceDto({
    @Default(0) int index,
    DeltaDto? delta,
    String? finishReason,
  }) = _ChunkChoiceDto;

  factory ChunkChoiceDto.fromJson(Map<String, dynamic> json) =>
      _$ChunkChoiceDtoFromJson(json);
}

@freezed
abstract class DeltaDto with _$DeltaDto {
  const factory DeltaDto({String? role, String? content}) = _DeltaDto;

  factory DeltaDto.fromJson(Map<String, dynamic> json) =>
      _$DeltaDtoFromJson(json);
}

@freezed
abstract class ApiErrorDto with _$ApiErrorDto {
  const factory ApiErrorDto({String? message, String? type, Object? code}) =
      _ApiErrorDto;

  factory ApiErrorDto.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorDtoFromJson(json);
}

/// Response of `GET /models`.
@freezed
abstract class ModelListDto with _$ModelListDto {
  const factory ModelListDto({@Default(<ModelDto>[]) List<ModelDto> data}) =
      _ModelListDto;

  factory ModelListDto.fromJson(Map<String, dynamic> json) =>
      _$ModelListDtoFromJson(json);
}

@freezed
abstract class ModelDto with _$ModelDto {
  const factory ModelDto({required String id, String? ownedBy}) = _ModelDto;

  factory ModelDto.fromJson(Map<String, dynamic> json) =>
      _$ModelDtoFromJson(json);
}
