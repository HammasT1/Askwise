// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'openai_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChatRequest _$ChatRequestFromJson(Map<String, dynamic> json) => _ChatRequest(
  model: json['model'] as String,
  messages: (json['messages'] as List<dynamic>)
      .map((e) => ChatMessageDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  stream: json['stream'] as bool? ?? true,
  temperature: (json['temperature'] as num?)?.toDouble(),
);

Map<String, dynamic> _$ChatRequestToJson(_ChatRequest instance) =>
    <String, dynamic>{
      'model': instance.model,
      'messages': instance.messages.map((e) => e.toJson()).toList(),
      'stream': instance.stream,
      'temperature': ?instance.temperature,
    };

_ChatMessageDto _$ChatMessageDtoFromJson(Map<String, dynamic> json) =>
    _ChatMessageDto(
      role: json['role'] as String,
      content: json['content'] as String,
    );

Map<String, dynamic> _$ChatMessageDtoToJson(_ChatMessageDto instance) =>
    <String, dynamic>{'role': instance.role, 'content': instance.content};

_CompletionChunkDto _$CompletionChunkDtoFromJson(Map<String, dynamic> json) =>
    _CompletionChunkDto(
      choices:
          (json['choices'] as List<dynamic>?)
              ?.map((e) => ChunkChoiceDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ChunkChoiceDto>[],
      error: json['error'] == null
          ? null
          : ApiErrorDto.fromJson(json['error'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CompletionChunkDtoToJson(_CompletionChunkDto instance) =>
    <String, dynamic>{
      'choices': instance.choices.map((e) => e.toJson()).toList(),
      'error': ?instance.error?.toJson(),
    };

_ChunkChoiceDto _$ChunkChoiceDtoFromJson(Map<String, dynamic> json) =>
    _ChunkChoiceDto(
      index: (json['index'] as num?)?.toInt() ?? 0,
      delta: json['delta'] == null
          ? null
          : DeltaDto.fromJson(json['delta'] as Map<String, dynamic>),
      finishReason: json['finish_reason'] as String?,
    );

Map<String, dynamic> _$ChunkChoiceDtoToJson(_ChunkChoiceDto instance) =>
    <String, dynamic>{
      'index': instance.index,
      'delta': ?instance.delta?.toJson(),
      'finish_reason': ?instance.finishReason,
    };

_DeltaDto _$DeltaDtoFromJson(Map<String, dynamic> json) => _DeltaDto(
  role: json['role'] as String?,
  content: json['content'] as String?,
);

Map<String, dynamic> _$DeltaDtoToJson(_DeltaDto instance) => <String, dynamic>{
  'role': ?instance.role,
  'content': ?instance.content,
};

_ApiErrorDto _$ApiErrorDtoFromJson(Map<String, dynamic> json) => _ApiErrorDto(
  message: json['message'] as String?,
  type: json['type'] as String?,
  code: json['code'],
);

Map<String, dynamic> _$ApiErrorDtoToJson(_ApiErrorDto instance) =>
    <String, dynamic>{
      'message': ?instance.message,
      'type': ?instance.type,
      'code': ?instance.code,
    };

_ModelListDto _$ModelListDtoFromJson(Map<String, dynamic> json) =>
    _ModelListDto(
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => ModelDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ModelDto>[],
    );

Map<String, dynamic> _$ModelListDtoToJson(_ModelListDto instance) =>
    <String, dynamic>{'data': instance.data.map((e) => e.toJson()).toList()};

_ModelDto _$ModelDtoFromJson(Map<String, dynamic> json) =>
    _ModelDto(id: json['id'] as String, ownedBy: json['owned_by'] as String?);

Map<String, dynamic> _$ModelDtoToJson(_ModelDto instance) => <String, dynamic>{
  'id': instance.id,
  'owned_by': ?instance.ownedBy,
};
