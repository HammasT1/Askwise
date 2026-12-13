// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'openai_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatRequest {

 String get model; List<ChatMessageDto> get messages; bool get stream; double? get temperature;
/// Create a copy of ChatRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatRequestCopyWith<ChatRequest> get copyWith => _$ChatRequestCopyWithImpl<ChatRequest>(this as ChatRequest, _$identity);

  /// Serializes this ChatRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatRequest&&(identical(other.model, _this.model) || other.model == _this.model)&&const DeepCollectionEquality().equals(other.messages, _this.messages)&&(identical(other.stream, _this.stream) || other.stream == _this.stream)&&(identical(other.temperature, _this.temperature) || other.temperature == _this.temperature));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatRequest;
  return Object.hash(runtimeType,_this.model,const DeepCollectionEquality().hash(_this.messages),_this.stream,_this.temperature);
}

@override
String toString() {
  final _this = this as ChatRequest;
  return 'ChatRequest(model: ${_this.model}, messages: ${_this.messages}, stream: ${_this.stream}, temperature: ${_this.temperature})';
}


}

/// @nodoc
abstract mixin class $ChatRequestCopyWith<$Res>  {
  factory $ChatRequestCopyWith(ChatRequest value, $Res Function(ChatRequest) _then) = _$ChatRequestCopyWithImpl;
@useResult
$Res call({
 String model, List<ChatMessageDto> messages, bool stream, double? temperature
});




}
/// @nodoc
class _$ChatRequestCopyWithImpl<$Res>
    implements $ChatRequestCopyWith<$Res> {
  _$ChatRequestCopyWithImpl(this._self, this._then);

  final ChatRequest _self;
  final $Res Function(ChatRequest) _then;

/// Create a copy of ChatRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? model = null,Object? messages = null,Object? stream = null,Object? temperature = freezed,}) {
  return _then(ChatRequest(
model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessageDto>,stream: null == stream ? _self.stream : stream // ignore: cast_nullable_to_non_nullable
as bool,temperature: freezed == temperature ? _self.temperature : temperature // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatRequest].
extension ChatRequestPatterns on ChatRequest {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatRequest() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatRequest value)  $default,){
final _that = this;
switch (_that) {
case _ChatRequest():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ChatRequest() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String model,  List<ChatMessageDto> messages,  bool stream,  double? temperature)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatRequest() when $default != null:
return $default(_that.model,_that.messages,_that.stream,_that.temperature);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String model,  List<ChatMessageDto> messages,  bool stream,  double? temperature)  $default,) {final _that = this;
switch (_that) {
case _ChatRequest():
return $default(_that.model,_that.messages,_that.stream,_that.temperature);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String model,  List<ChatMessageDto> messages,  bool stream,  double? temperature)?  $default,) {final _that = this;
switch (_that) {
case _ChatRequest() when $default != null:
return $default(_that.model,_that.messages,_that.stream,_that.temperature);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatRequest implements ChatRequest {
  const _ChatRequest({required this.model, required  List<ChatMessageDto> messages, this.stream = true, this.temperature}): _messages = messages;
  factory _ChatRequest.fromJson(Map<String, dynamic> json) => _$ChatRequestFromJson(json);

@override final  String model;
 final  List<ChatMessageDto> _messages;
@override List<ChatMessageDto> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

@override@JsonKey() final  bool stream;
@override final  double? temperature;

/// Create a copy of ChatRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatRequestCopyWith<_ChatRequest> get copyWith => __$ChatRequestCopyWithImpl<_ChatRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatRequest&&(identical(other.model, model) || other.model == model)&&const DeepCollectionEquality().equals(other.messages, _messages)&&(identical(other.stream, stream) || other.stream == stream)&&(identical(other.temperature, temperature) || other.temperature == temperature));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,model,const DeepCollectionEquality().hash(_messages),stream,temperature);
}

@override
String toString() {
    return 'ChatRequest(model: $model, messages: $messages, stream: $stream, temperature: $temperature)';
}


}

/// @nodoc
abstract mixin class _$ChatRequestCopyWith<$Res> implements $ChatRequestCopyWith<$Res> {
  factory _$ChatRequestCopyWith(_ChatRequest value, $Res Function(_ChatRequest) _then) = __$ChatRequestCopyWithImpl;
@override @useResult
$Res call({
 String model, List<ChatMessageDto> messages, bool stream, double? temperature
});




}
/// @nodoc
class __$ChatRequestCopyWithImpl<$Res>
    implements _$ChatRequestCopyWith<$Res> {
  __$ChatRequestCopyWithImpl(this._self, this._then);

  final _ChatRequest _self;
  final $Res Function(_ChatRequest) _then;

/// Create a copy of ChatRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? model = null,Object? messages = null,Object? stream = null,Object? temperature = freezed,}) {
  return _then(_ChatRequest(
model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessageDto>,stream: null == stream ? _self.stream : stream // ignore: cast_nullable_to_non_nullable
as bool,temperature: freezed == temperature ? _self.temperature : temperature // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$ChatMessageDto {

 String get role; String get content;
/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageDtoCopyWith<ChatMessageDto> get copyWith => _$ChatMessageDtoCopyWithImpl<ChatMessageDto>(this as ChatMessageDto, _$identity);

  /// Serializes this ChatMessageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatMessageDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageDto&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.content, _this.content) || other.content == _this.content));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatMessageDto;
  return Object.hash(runtimeType,_this.role,_this.content);
}

@override
String toString() {
  final _this = this as ChatMessageDto;
  return 'ChatMessageDto(role: ${_this.role}, content: ${_this.content})';
}


}

/// @nodoc
abstract mixin class $ChatMessageDtoCopyWith<$Res>  {
  factory $ChatMessageDtoCopyWith(ChatMessageDto value, $Res Function(ChatMessageDto) _then) = _$ChatMessageDtoCopyWithImpl;
@useResult
$Res call({
 String role, String content
});




}
/// @nodoc
class _$ChatMessageDtoCopyWithImpl<$Res>
    implements $ChatMessageDtoCopyWith<$Res> {
  _$ChatMessageDtoCopyWithImpl(this._self, this._then);

  final ChatMessageDto _self;
  final $Res Function(ChatMessageDto) _then;

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? content = null,}) {
  return _then(ChatMessageDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMessageDto].
extension ChatMessageDtoPatterns on ChatMessageDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessageDto value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessageDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessageDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String role,  String content)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
return $default(_that.role,_that.content);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String role,  String content)  $default,) {final _that = this;
switch (_that) {
case _ChatMessageDto():
return $default(_that.role,_that.content);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String role,  String content)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
return $default(_that.role,_that.content);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessageDto implements ChatMessageDto {
  const _ChatMessageDto({required this.role, required this.content});
  factory _ChatMessageDto.fromJson(Map<String, dynamic> json) => _$ChatMessageDtoFromJson(json);

@override final  String role;
@override final  String content;

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageDtoCopyWith<_ChatMessageDto> get copyWith => __$ChatMessageDtoCopyWithImpl<_ChatMessageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMessageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessageDto&&(identical(other.role, role) || other.role == role)&&(identical(other.content, content) || other.content == content));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,content);
}

@override
String toString() {
    return 'ChatMessageDto(role: $role, content: $content)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageDtoCopyWith<$Res> implements $ChatMessageDtoCopyWith<$Res> {
  factory _$ChatMessageDtoCopyWith(_ChatMessageDto value, $Res Function(_ChatMessageDto) _then) = __$ChatMessageDtoCopyWithImpl;
@override @useResult
$Res call({
 String role, String content
});




}
/// @nodoc
class __$ChatMessageDtoCopyWithImpl<$Res>
    implements _$ChatMessageDtoCopyWith<$Res> {
  __$ChatMessageDtoCopyWithImpl(this._self, this._then);

  final _ChatMessageDto _self;
  final $Res Function(_ChatMessageDto) _then;

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? content = null,}) {
  return _then(_ChatMessageDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CompletionChunkDto {

 List<ChunkChoiceDto> get choices; ApiErrorDto? get error;
/// Create a copy of CompletionChunkDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompletionChunkDtoCopyWith<CompletionChunkDto> get copyWith => _$CompletionChunkDtoCopyWithImpl<CompletionChunkDto>(this as CompletionChunkDto, _$identity);

  /// Serializes this CompletionChunkDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CompletionChunkDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompletionChunkDto&&const DeepCollectionEquality().equals(other.choices, _this.choices)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CompletionChunkDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.choices),_this.error);
}

@override
String toString() {
  final _this = this as CompletionChunkDto;
  return 'CompletionChunkDto(choices: ${_this.choices}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $CompletionChunkDtoCopyWith<$Res>  {
  factory $CompletionChunkDtoCopyWith(CompletionChunkDto value, $Res Function(CompletionChunkDto) _then) = _$CompletionChunkDtoCopyWithImpl;
@useResult
$Res call({
 List<ChunkChoiceDto> choices, ApiErrorDto? error
});


$ApiErrorDtoCopyWith<$Res>? get error;

}
/// @nodoc
class _$CompletionChunkDtoCopyWithImpl<$Res>
    implements $CompletionChunkDtoCopyWith<$Res> {
  _$CompletionChunkDtoCopyWithImpl(this._self, this._then);

  final CompletionChunkDto _self;
  final $Res Function(CompletionChunkDto) _then;

/// Create a copy of CompletionChunkDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? choices = null,Object? error = freezed,}) {
  return _then(CompletionChunkDto(
choices: null == choices ? _self.choices : choices // ignore: cast_nullable_to_non_nullable
as List<ChunkChoiceDto>,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiErrorDto?,
  ));
}
/// Create a copy of CompletionChunkDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApiErrorDtoCopyWith<$Res>? get error {
    if (_self.error == null) {
    return null;
  }

  return $ApiErrorDtoCopyWith<$Res>(_self.error!, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}


/// Adds pattern-matching-related methods to [CompletionChunkDto].
extension CompletionChunkDtoPatterns on CompletionChunkDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompletionChunkDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompletionChunkDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompletionChunkDto value)  $default,){
final _that = this;
switch (_that) {
case _CompletionChunkDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompletionChunkDto value)?  $default,){
final _that = this;
switch (_that) {
case _CompletionChunkDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ChunkChoiceDto> choices,  ApiErrorDto? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompletionChunkDto() when $default != null:
return $default(_that.choices,_that.error);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ChunkChoiceDto> choices,  ApiErrorDto? error)  $default,) {final _that = this;
switch (_that) {
case _CompletionChunkDto():
return $default(_that.choices,_that.error);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ChunkChoiceDto> choices,  ApiErrorDto? error)?  $default,) {final _that = this;
switch (_that) {
case _CompletionChunkDto() when $default != null:
return $default(_that.choices,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CompletionChunkDto implements CompletionChunkDto {
  const _CompletionChunkDto({ List<ChunkChoiceDto> choices = const <ChunkChoiceDto>[], this.error}): _choices = choices;
  factory _CompletionChunkDto.fromJson(Map<String, dynamic> json) => _$CompletionChunkDtoFromJson(json);

 final  List<ChunkChoiceDto> _choices;
@override@JsonKey() List<ChunkChoiceDto> get choices {
  if (_choices is EqualUnmodifiableListView) return _choices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_choices);
}

@override final  ApiErrorDto? error;

/// Create a copy of CompletionChunkDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompletionChunkDtoCopyWith<_CompletionChunkDto> get copyWith => __$CompletionChunkDtoCopyWithImpl<_CompletionChunkDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompletionChunkDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompletionChunkDto&&const DeepCollectionEquality().equals(other.choices, _choices)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_choices),error);
}

@override
String toString() {
    return 'CompletionChunkDto(choices: $choices, error: $error)';
}


}

/// @nodoc
abstract mixin class _$CompletionChunkDtoCopyWith<$Res> implements $CompletionChunkDtoCopyWith<$Res> {
  factory _$CompletionChunkDtoCopyWith(_CompletionChunkDto value, $Res Function(_CompletionChunkDto) _then) = __$CompletionChunkDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ChunkChoiceDto> choices, ApiErrorDto? error
});


@override $ApiErrorDtoCopyWith<$Res>? get error;

}
/// @nodoc
class __$CompletionChunkDtoCopyWithImpl<$Res>
    implements _$CompletionChunkDtoCopyWith<$Res> {
  __$CompletionChunkDtoCopyWithImpl(this._self, this._then);

  final _CompletionChunkDto _self;
  final $Res Function(_CompletionChunkDto) _then;

/// Create a copy of CompletionChunkDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? choices = null,Object? error = freezed,}) {
  return _then(_CompletionChunkDto(
choices: null == choices ? _self._choices : choices // ignore: cast_nullable_to_non_nullable
as List<ChunkChoiceDto>,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiErrorDto?,
  ));
}

/// Create a copy of CompletionChunkDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApiErrorDtoCopyWith<$Res>? get error {
    if (_self.error == null) {
    return null;
  }

  return $ApiErrorDtoCopyWith<$Res>(_self.error!, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}


/// @nodoc
mixin _$ChunkChoiceDto {

 int get index; DeltaDto? get delta; String? get finishReason;
/// Create a copy of ChunkChoiceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChunkChoiceDtoCopyWith<ChunkChoiceDto> get copyWith => _$ChunkChoiceDtoCopyWithImpl<ChunkChoiceDto>(this as ChunkChoiceDto, _$identity);

  /// Serializes this ChunkChoiceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChunkChoiceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChunkChoiceDto&&(identical(other.index, _this.index) || other.index == _this.index)&&(identical(other.delta, _this.delta) || other.delta == _this.delta)&&(identical(other.finishReason, _this.finishReason) || other.finishReason == _this.finishReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChunkChoiceDto;
  return Object.hash(runtimeType,_this.index,_this.delta,_this.finishReason);
}

@override
String toString() {
  final _this = this as ChunkChoiceDto;
  return 'ChunkChoiceDto(index: ${_this.index}, delta: ${_this.delta}, finishReason: ${_this.finishReason})';
}


}

/// @nodoc
abstract mixin class $ChunkChoiceDtoCopyWith<$Res>  {
  factory $ChunkChoiceDtoCopyWith(ChunkChoiceDto value, $Res Function(ChunkChoiceDto) _then) = _$ChunkChoiceDtoCopyWithImpl;
@useResult
$Res call({
 int index, DeltaDto? delta, String? finishReason
});


$DeltaDtoCopyWith<$Res>? get delta;

}
/// @nodoc
class _$ChunkChoiceDtoCopyWithImpl<$Res>
    implements $ChunkChoiceDtoCopyWith<$Res> {
  _$ChunkChoiceDtoCopyWithImpl(this._self, this._then);

  final ChunkChoiceDto _self;
  final $Res Function(ChunkChoiceDto) _then;

/// Create a copy of ChunkChoiceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? index = null,Object? delta = freezed,Object? finishReason = freezed,}) {
  return _then(ChunkChoiceDto(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,delta: freezed == delta ? _self.delta : delta // ignore: cast_nullable_to_non_nullable
as DeltaDto?,finishReason: freezed == finishReason ? _self.finishReason : finishReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ChunkChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeltaDtoCopyWith<$Res>? get delta {
    if (_self.delta == null) {
    return null;
  }

  return $DeltaDtoCopyWith<$Res>(_self.delta!, (value) {
    return _then(_self.copyWith(delta: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChunkChoiceDto].
extension ChunkChoiceDtoPatterns on ChunkChoiceDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChunkChoiceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChunkChoiceDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChunkChoiceDto value)  $default,){
final _that = this;
switch (_that) {
case _ChunkChoiceDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChunkChoiceDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChunkChoiceDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int index,  DeltaDto? delta,  String? finishReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChunkChoiceDto() when $default != null:
return $default(_that.index,_that.delta,_that.finishReason);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int index,  DeltaDto? delta,  String? finishReason)  $default,) {final _that = this;
switch (_that) {
case _ChunkChoiceDto():
return $default(_that.index,_that.delta,_that.finishReason);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int index,  DeltaDto? delta,  String? finishReason)?  $default,) {final _that = this;
switch (_that) {
case _ChunkChoiceDto() when $default != null:
return $default(_that.index,_that.delta,_that.finishReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChunkChoiceDto implements ChunkChoiceDto {
  const _ChunkChoiceDto({this.index = 0, this.delta, this.finishReason});
  factory _ChunkChoiceDto.fromJson(Map<String, dynamic> json) => _$ChunkChoiceDtoFromJson(json);

@override@JsonKey() final  int index;
@override final  DeltaDto? delta;
@override final  String? finishReason;

/// Create a copy of ChunkChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChunkChoiceDtoCopyWith<_ChunkChoiceDto> get copyWith => __$ChunkChoiceDtoCopyWithImpl<_ChunkChoiceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChunkChoiceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChunkChoiceDto&&(identical(other.index, index) || other.index == index)&&(identical(other.delta, delta) || other.delta == delta)&&(identical(other.finishReason, finishReason) || other.finishReason == finishReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,index,delta,finishReason);
}

@override
String toString() {
    return 'ChunkChoiceDto(index: $index, delta: $delta, finishReason: $finishReason)';
}


}

/// @nodoc
abstract mixin class _$ChunkChoiceDtoCopyWith<$Res> implements $ChunkChoiceDtoCopyWith<$Res> {
  factory _$ChunkChoiceDtoCopyWith(_ChunkChoiceDto value, $Res Function(_ChunkChoiceDto) _then) = __$ChunkChoiceDtoCopyWithImpl;
@override @useResult
$Res call({
 int index, DeltaDto? delta, String? finishReason
});


@override $DeltaDtoCopyWith<$Res>? get delta;

}
/// @nodoc
class __$ChunkChoiceDtoCopyWithImpl<$Res>
    implements _$ChunkChoiceDtoCopyWith<$Res> {
  __$ChunkChoiceDtoCopyWithImpl(this._self, this._then);

  final _ChunkChoiceDto _self;
  final $Res Function(_ChunkChoiceDto) _then;

/// Create a copy of ChunkChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? index = null,Object? delta = freezed,Object? finishReason = freezed,}) {
  return _then(_ChunkChoiceDto(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,delta: freezed == delta ? _self.delta : delta // ignore: cast_nullable_to_non_nullable
as DeltaDto?,finishReason: freezed == finishReason ? _self.finishReason : finishReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ChunkChoiceDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeltaDtoCopyWith<$Res>? get delta {
    if (_self.delta == null) {
    return null;
  }

  return $DeltaDtoCopyWith<$Res>(_self.delta!, (value) {
    return _then(_self.copyWith(delta: value));
  });
}
}


/// @nodoc
mixin _$DeltaDto {

 String? get role; String? get content;
/// Create a copy of DeltaDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeltaDtoCopyWith<DeltaDto> get copyWith => _$DeltaDtoCopyWithImpl<DeltaDto>(this as DeltaDto, _$identity);

  /// Serializes this DeltaDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeltaDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeltaDto&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.content, _this.content) || other.content == _this.content));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeltaDto;
  return Object.hash(runtimeType,_this.role,_this.content);
}

@override
String toString() {
  final _this = this as DeltaDto;
  return 'DeltaDto(role: ${_this.role}, content: ${_this.content})';
}


}

/// @nodoc
abstract mixin class $DeltaDtoCopyWith<$Res>  {
  factory $DeltaDtoCopyWith(DeltaDto value, $Res Function(DeltaDto) _then) = _$DeltaDtoCopyWithImpl;
@useResult
$Res call({
 String? role, String? content
});




}
/// @nodoc
class _$DeltaDtoCopyWithImpl<$Res>
    implements $DeltaDtoCopyWith<$Res> {
  _$DeltaDtoCopyWithImpl(this._self, this._then);

  final DeltaDto _self;
  final $Res Function(DeltaDto) _then;

/// Create a copy of DeltaDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = freezed,Object? content = freezed,}) {
  return _then(DeltaDto(
role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeltaDto].
extension DeltaDtoPatterns on DeltaDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeltaDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeltaDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeltaDto value)  $default,){
final _that = this;
switch (_that) {
case _DeltaDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeltaDto value)?  $default,){
final _that = this;
switch (_that) {
case _DeltaDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? role,  String? content)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeltaDto() when $default != null:
return $default(_that.role,_that.content);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? role,  String? content)  $default,) {final _that = this;
switch (_that) {
case _DeltaDto():
return $default(_that.role,_that.content);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? role,  String? content)?  $default,) {final _that = this;
switch (_that) {
case _DeltaDto() when $default != null:
return $default(_that.role,_that.content);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeltaDto implements DeltaDto {
  const _DeltaDto({this.role, this.content});
  factory _DeltaDto.fromJson(Map<String, dynamic> json) => _$DeltaDtoFromJson(json);

@override final  String? role;
@override final  String? content;

/// Create a copy of DeltaDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeltaDtoCopyWith<_DeltaDto> get copyWith => __$DeltaDtoCopyWithImpl<_DeltaDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeltaDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeltaDto&&(identical(other.role, role) || other.role == role)&&(identical(other.content, content) || other.content == content));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,content);
}

@override
String toString() {
    return 'DeltaDto(role: $role, content: $content)';
}


}

/// @nodoc
abstract mixin class _$DeltaDtoCopyWith<$Res> implements $DeltaDtoCopyWith<$Res> {
  factory _$DeltaDtoCopyWith(_DeltaDto value, $Res Function(_DeltaDto) _then) = __$DeltaDtoCopyWithImpl;
@override @useResult
$Res call({
 String? role, String? content
});




}
/// @nodoc
class __$DeltaDtoCopyWithImpl<$Res>
    implements _$DeltaDtoCopyWith<$Res> {
  __$DeltaDtoCopyWithImpl(this._self, this._then);

  final _DeltaDto _self;
  final $Res Function(_DeltaDto) _then;

/// Create a copy of DeltaDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = freezed,Object? content = freezed,}) {
  return _then(_DeltaDto(
role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ApiErrorDto {

 String? get message; String? get type; Object? get code;
/// Create a copy of ApiErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApiErrorDtoCopyWith<ApiErrorDto> get copyWith => _$ApiErrorDtoCopyWithImpl<ApiErrorDto>(this as ApiErrorDto, _$identity);

  /// Serializes this ApiErrorDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ApiErrorDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiErrorDto&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.type, _this.type) || other.type == _this.type)&&const DeepCollectionEquality().equals(other.code, _this.code));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ApiErrorDto;
  return Object.hash(runtimeType,_this.message,_this.type,const DeepCollectionEquality().hash(_this.code));
}

@override
String toString() {
  final _this = this as ApiErrorDto;
  return 'ApiErrorDto(message: ${_this.message}, type: ${_this.type}, code: ${_this.code})';
}


}

/// @nodoc
abstract mixin class $ApiErrorDtoCopyWith<$Res>  {
  factory $ApiErrorDtoCopyWith(ApiErrorDto value, $Res Function(ApiErrorDto) _then) = _$ApiErrorDtoCopyWithImpl;
@useResult
$Res call({
 String? message, String? type, Object? code
});




}
/// @nodoc
class _$ApiErrorDtoCopyWithImpl<$Res>
    implements $ApiErrorDtoCopyWith<$Res> {
  _$ApiErrorDtoCopyWithImpl(this._self, this._then);

  final ApiErrorDto _self;
  final $Res Function(ApiErrorDto) _then;

/// Create a copy of ApiErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,Object? type = freezed,Object? code = freezed,}) {
  return _then(ApiErrorDto(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code ,
  ));
}

}


/// Adds pattern-matching-related methods to [ApiErrorDto].
extension ApiErrorDtoPatterns on ApiErrorDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApiErrorDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApiErrorDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApiErrorDto value)  $default,){
final _that = this;
switch (_that) {
case _ApiErrorDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApiErrorDto value)?  $default,){
final _that = this;
switch (_that) {
case _ApiErrorDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message,  String? type,  Object? code)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApiErrorDto() when $default != null:
return $default(_that.message,_that.type,_that.code);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message,  String? type,  Object? code)  $default,) {final _that = this;
switch (_that) {
case _ApiErrorDto():
return $default(_that.message,_that.type,_that.code);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message,  String? type,  Object? code)?  $default,) {final _that = this;
switch (_that) {
case _ApiErrorDto() when $default != null:
return $default(_that.message,_that.type,_that.code);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ApiErrorDto implements ApiErrorDto {
  const _ApiErrorDto({this.message, this.type, this.code});
  factory _ApiErrorDto.fromJson(Map<String, dynamic> json) => _$ApiErrorDtoFromJson(json);

@override final  String? message;
@override final  String? type;
@override final  Object? code;

/// Create a copy of ApiErrorDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApiErrorDtoCopyWith<_ApiErrorDto> get copyWith => __$ApiErrorDtoCopyWithImpl<_ApiErrorDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApiErrorDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApiErrorDto&&(identical(other.message, message) || other.message == message)&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.code, code));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message,type,const DeepCollectionEquality().hash(code));
}

@override
String toString() {
    return 'ApiErrorDto(message: $message, type: $type, code: $code)';
}


}

/// @nodoc
abstract mixin class _$ApiErrorDtoCopyWith<$Res> implements $ApiErrorDtoCopyWith<$Res> {
  factory _$ApiErrorDtoCopyWith(_ApiErrorDto value, $Res Function(_ApiErrorDto) _then) = __$ApiErrorDtoCopyWithImpl;
@override @useResult
$Res call({
 String? message, String? type, Object? code
});




}
/// @nodoc
class __$ApiErrorDtoCopyWithImpl<$Res>
    implements _$ApiErrorDtoCopyWith<$Res> {
  __$ApiErrorDtoCopyWithImpl(this._self, this._then);

  final _ApiErrorDto _self;
  final $Res Function(_ApiErrorDto) _then;

/// Create a copy of ApiErrorDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? type = freezed,Object? code = freezed,}) {
  return _then(_ApiErrorDto(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code ,
  ));
}


}


/// @nodoc
mixin _$ModelListDto {

 List<ModelDto> get data;
/// Create a copy of ModelListDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModelListDtoCopyWith<ModelListDto> get copyWith => _$ModelListDtoCopyWithImpl<ModelListDto>(this as ModelListDto, _$identity);

  /// Serializes this ModelListDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ModelListDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModelListDto&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ModelListDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as ModelListDto;
  return 'ModelListDto(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $ModelListDtoCopyWith<$Res>  {
  factory $ModelListDtoCopyWith(ModelListDto value, $Res Function(ModelListDto) _then) = _$ModelListDtoCopyWithImpl;
@useResult
$Res call({
 List<ModelDto> data
});




}
/// @nodoc
class _$ModelListDtoCopyWithImpl<$Res>
    implements $ModelListDtoCopyWith<$Res> {
  _$ModelListDtoCopyWithImpl(this._self, this._then);

  final ModelListDto _self;
  final $Res Function(ModelListDto) _then;

/// Create a copy of ModelListDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(ModelListDto(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<ModelDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [ModelListDto].
extension ModelListDtoPatterns on ModelListDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModelListDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModelListDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModelListDto value)  $default,){
final _that = this;
switch (_that) {
case _ModelListDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModelListDto value)?  $default,){
final _that = this;
switch (_that) {
case _ModelListDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ModelDto> data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModelListDto() when $default != null:
return $default(_that.data);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ModelDto> data)  $default,) {final _that = this;
switch (_that) {
case _ModelListDto():
return $default(_that.data);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ModelDto> data)?  $default,) {final _that = this;
switch (_that) {
case _ModelListDto() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModelListDto implements ModelListDto {
  const _ModelListDto({ List<ModelDto> data = const <ModelDto>[]}): _data = data;
  factory _ModelListDto.fromJson(Map<String, dynamic> json) => _$ModelListDtoFromJson(json);

 final  List<ModelDto> _data;
@override@JsonKey() List<ModelDto> get data {
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_data);
}


/// Create a copy of ModelListDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModelListDtoCopyWith<_ModelListDto> get copyWith => __$ModelListDtoCopyWithImpl<_ModelListDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModelListDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModelListDto&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'ModelListDto(data: $data)';
}


}

/// @nodoc
abstract mixin class _$ModelListDtoCopyWith<$Res> implements $ModelListDtoCopyWith<$Res> {
  factory _$ModelListDtoCopyWith(_ModelListDto value, $Res Function(_ModelListDto) _then) = __$ModelListDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ModelDto> data
});




}
/// @nodoc
class __$ModelListDtoCopyWithImpl<$Res>
    implements _$ModelListDtoCopyWith<$Res> {
  __$ModelListDtoCopyWithImpl(this._self, this._then);

  final _ModelListDto _self;
  final $Res Function(_ModelListDto) _then;

/// Create a copy of ModelListDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(_ModelListDto(
data: null == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<ModelDto>,
  ));
}


}


/// @nodoc
mixin _$ModelDto {

 String get id; String? get ownedBy;
/// Create a copy of ModelDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModelDtoCopyWith<ModelDto> get copyWith => _$ModelDtoCopyWithImpl<ModelDto>(this as ModelDto, _$identity);

  /// Serializes this ModelDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ModelDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModelDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.ownedBy, _this.ownedBy) || other.ownedBy == _this.ownedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ModelDto;
  return Object.hash(runtimeType,_this.id,_this.ownedBy);
}

@override
String toString() {
  final _this = this as ModelDto;
  return 'ModelDto(id: ${_this.id}, ownedBy: ${_this.ownedBy})';
}


}

/// @nodoc
abstract mixin class $ModelDtoCopyWith<$Res>  {
  factory $ModelDtoCopyWith(ModelDto value, $Res Function(ModelDto) _then) = _$ModelDtoCopyWithImpl;
@useResult
$Res call({
 String id, String? ownedBy
});




}
/// @nodoc
class _$ModelDtoCopyWithImpl<$Res>
    implements $ModelDtoCopyWith<$Res> {
  _$ModelDtoCopyWithImpl(this._self, this._then);

  final ModelDto _self;
  final $Res Function(ModelDto) _then;

/// Create a copy of ModelDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ownedBy = freezed,}) {
  return _then(ModelDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownedBy: freezed == ownedBy ? _self.ownedBy : ownedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ModelDto].
extension ModelDtoPatterns on ModelDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModelDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModelDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModelDto value)  $default,){
final _that = this;
switch (_that) {
case _ModelDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModelDto value)?  $default,){
final _that = this;
switch (_that) {
case _ModelDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? ownedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModelDto() when $default != null:
return $default(_that.id,_that.ownedBy);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? ownedBy)  $default,) {final _that = this;
switch (_that) {
case _ModelDto():
return $default(_that.id,_that.ownedBy);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? ownedBy)?  $default,) {final _that = this;
switch (_that) {
case _ModelDto() when $default != null:
return $default(_that.id,_that.ownedBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModelDto implements ModelDto {
  const _ModelDto({required this.id, this.ownedBy});
  factory _ModelDto.fromJson(Map<String, dynamic> json) => _$ModelDtoFromJson(json);

@override final  String id;
@override final  String? ownedBy;

/// Create a copy of ModelDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModelDtoCopyWith<_ModelDto> get copyWith => __$ModelDtoCopyWithImpl<_ModelDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModelDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModelDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ownedBy, ownedBy) || other.ownedBy == ownedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,ownedBy);
}

@override
String toString() {
    return 'ModelDto(id: $id, ownedBy: $ownedBy)';
}


}

/// @nodoc
abstract mixin class _$ModelDtoCopyWith<$Res> implements $ModelDtoCopyWith<$Res> {
  factory _$ModelDtoCopyWith(_ModelDto value, $Res Function(_ModelDto) _then) = __$ModelDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String? ownedBy
});




}
/// @nodoc
class __$ModelDtoCopyWithImpl<$Res>
    implements _$ModelDtoCopyWith<$Res> {
  __$ModelDtoCopyWithImpl(this._self, this._then);

  final _ModelDto _self;
  final $Res Function(_ModelDto) _then;

/// Create a copy of ModelDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ownedBy = freezed,}) {
  return _then(_ModelDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownedBy: freezed == ownedBy ? _self.ownedBy : ownedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
