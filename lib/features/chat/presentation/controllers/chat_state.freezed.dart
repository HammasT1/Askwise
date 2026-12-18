// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChatState {

 String get conversationId;/// Messages as persisted.
 List<ChatMessage> get persisted;/// Live copy of the reply being streamed. Shown in place of its
/// persisted row until the database catches up.
 ChatMessage? get overlay; bool get isLoading; bool get isGenerating;/// User message currently being edited, if any.
 String? get editingMessageId;/// Failure not attached to a message (load/send errors).
 Failure? get failure;/// Instructions picked before the conversation exists. Applied when the
/// first message creates it.
 String? get draftSystemPrompt;/// Model picked before the conversation exists.
 String? get draftModel;
/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatStateCopyWith<ChatState> get copyWith => _$ChatStateCopyWithImpl<ChatState>(this as ChatState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChatState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatState&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&const DeepCollectionEquality().equals(other.persisted, _this.persisted)&&(identical(other.overlay, _this.overlay) || other.overlay == _this.overlay)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.isGenerating, _this.isGenerating) || other.isGenerating == _this.isGenerating)&&(identical(other.editingMessageId, _this.editingMessageId) || other.editingMessageId == _this.editingMessageId)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.draftSystemPrompt, _this.draftSystemPrompt) || other.draftSystemPrompt == _this.draftSystemPrompt)&&(identical(other.draftModel, _this.draftModel) || other.draftModel == _this.draftModel));
}


@override
int get hashCode {
  final _this = this as ChatState;
  return Object.hash(runtimeType,_this.conversationId,const DeepCollectionEquality().hash(_this.persisted),_this.overlay,_this.isLoading,_this.isGenerating,_this.editingMessageId,_this.failure,_this.draftSystemPrompt,_this.draftModel);
}

@override
String toString() {
  final _this = this as ChatState;
  return 'ChatState(conversationId: ${_this.conversationId}, persisted: ${_this.persisted}, overlay: ${_this.overlay}, isLoading: ${_this.isLoading}, isGenerating: ${_this.isGenerating}, editingMessageId: ${_this.editingMessageId}, failure: ${_this.failure}, draftSystemPrompt: ${_this.draftSystemPrompt}, draftModel: ${_this.draftModel})';
}


}

/// @nodoc
abstract mixin class $ChatStateCopyWith<$Res>  {
  factory $ChatStateCopyWith(ChatState value, $Res Function(ChatState) _then) = _$ChatStateCopyWithImpl;
@useResult
$Res call({
 String conversationId, List<ChatMessage> persisted, ChatMessage? overlay, bool isLoading, bool isGenerating, String? editingMessageId, Failure? failure, String? draftSystemPrompt, String? draftModel
});


$ChatMessageCopyWith<$Res>? get overlay;

}
/// @nodoc
class _$ChatStateCopyWithImpl<$Res>
    implements $ChatStateCopyWith<$Res> {
  _$ChatStateCopyWithImpl(this._self, this._then);

  final ChatState _self;
  final $Res Function(ChatState) _then;

/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversationId = null,Object? persisted = null,Object? overlay = freezed,Object? isLoading = null,Object? isGenerating = null,Object? editingMessageId = freezed,Object? failure = freezed,Object? draftSystemPrompt = freezed,Object? draftModel = freezed,}) {
  return _then(ChatState(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,persisted: null == persisted ? _self.persisted : persisted // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,overlay: freezed == overlay ? _self.overlay : overlay // ignore: cast_nullable_to_non_nullable
as ChatMessage?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isGenerating: null == isGenerating ? _self.isGenerating : isGenerating // ignore: cast_nullable_to_non_nullable
as bool,editingMessageId: freezed == editingMessageId ? _self.editingMessageId : editingMessageId // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,draftSystemPrompt: freezed == draftSystemPrompt ? _self.draftSystemPrompt : draftSystemPrompt // ignore: cast_nullable_to_non_nullable
as String?,draftModel: freezed == draftModel ? _self.draftModel : draftModel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<$Res>? get overlay {
    if (_self.overlay == null) {
    return null;
  }

  return $ChatMessageCopyWith<$Res>(_self.overlay!, (value) {
    return _then(_self.copyWith(overlay: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatState].
extension ChatStatePatterns on ChatState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatState value)  $default,){
final _that = this;
switch (_that) {
case _ChatState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatState value)?  $default,){
final _that = this;
switch (_that) {
case _ChatState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String conversationId,  List<ChatMessage> persisted,  ChatMessage? overlay,  bool isLoading,  bool isGenerating,  String? editingMessageId,  Failure? failure,  String? draftSystemPrompt,  String? draftModel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatState() when $default != null:
return $default(_that.conversationId,_that.persisted,_that.overlay,_that.isLoading,_that.isGenerating,_that.editingMessageId,_that.failure,_that.draftSystemPrompt,_that.draftModel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String conversationId,  List<ChatMessage> persisted,  ChatMessage? overlay,  bool isLoading,  bool isGenerating,  String? editingMessageId,  Failure? failure,  String? draftSystemPrompt,  String? draftModel)  $default,) {final _that = this;
switch (_that) {
case _ChatState():
return $default(_that.conversationId,_that.persisted,_that.overlay,_that.isLoading,_that.isGenerating,_that.editingMessageId,_that.failure,_that.draftSystemPrompt,_that.draftModel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String conversationId,  List<ChatMessage> persisted,  ChatMessage? overlay,  bool isLoading,  bool isGenerating,  String? editingMessageId,  Failure? failure,  String? draftSystemPrompt,  String? draftModel)?  $default,) {final _that = this;
switch (_that) {
case _ChatState() when $default != null:
return $default(_that.conversationId,_that.persisted,_that.overlay,_that.isLoading,_that.isGenerating,_that.editingMessageId,_that.failure,_that.draftSystemPrompt,_that.draftModel);case _:
  return null;

}
}

}

/// @nodoc


class _ChatState extends ChatState {
  const _ChatState({required this.conversationId,  List<ChatMessage> persisted = const <ChatMessage>[], this.overlay, this.isLoading = true, this.isGenerating = false, this.editingMessageId, this.failure, this.draftSystemPrompt, this.draftModel}): _persisted = persisted,super._();
  

@override final  String conversationId;
/// Messages as persisted.
 final  List<ChatMessage> _persisted;
/// Messages as persisted.
@override@JsonKey() List<ChatMessage> get persisted {
  if (_persisted is EqualUnmodifiableListView) return _persisted;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_persisted);
}

/// Live copy of the reply being streamed. Shown in place of its
/// persisted row until the database catches up.
@override final  ChatMessage? overlay;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isGenerating;
/// User message currently being edited, if any.
@override final  String? editingMessageId;
/// Failure not attached to a message (load/send errors).
@override final  Failure? failure;
/// Instructions picked before the conversation exists. Applied when the
/// first message creates it.
@override final  String? draftSystemPrompt;
/// Model picked before the conversation exists.
@override final  String? draftModel;

/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatStateCopyWith<_ChatState> get copyWith => __$ChatStateCopyWithImpl<_ChatState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatState&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&const DeepCollectionEquality().equals(other.persisted, _persisted)&&(identical(other.overlay, overlay) || other.overlay == overlay)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isGenerating, isGenerating) || other.isGenerating == isGenerating)&&(identical(other.editingMessageId, editingMessageId) || other.editingMessageId == editingMessageId)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.draftSystemPrompt, draftSystemPrompt) || other.draftSystemPrompt == draftSystemPrompt)&&(identical(other.draftModel, draftModel) || other.draftModel == draftModel));
}


@override
int get hashCode {
    return Object.hash(runtimeType,conversationId,const DeepCollectionEquality().hash(_persisted),overlay,isLoading,isGenerating,editingMessageId,failure,draftSystemPrompt,draftModel);
}

@override
String toString() {
    return 'ChatState(conversationId: $conversationId, persisted: $persisted, overlay: $overlay, isLoading: $isLoading, isGenerating: $isGenerating, editingMessageId: $editingMessageId, failure: $failure, draftSystemPrompt: $draftSystemPrompt, draftModel: $draftModel)';
}


}

/// @nodoc
abstract mixin class _$ChatStateCopyWith<$Res> implements $ChatStateCopyWith<$Res> {
  factory _$ChatStateCopyWith(_ChatState value, $Res Function(_ChatState) _then) = __$ChatStateCopyWithImpl;
@override @useResult
$Res call({
 String conversationId, List<ChatMessage> persisted, ChatMessage? overlay, bool isLoading, bool isGenerating, String? editingMessageId, Failure? failure, String? draftSystemPrompt, String? draftModel
});


@override $ChatMessageCopyWith<$Res>? get overlay;

}
/// @nodoc
class __$ChatStateCopyWithImpl<$Res>
    implements _$ChatStateCopyWith<$Res> {
  __$ChatStateCopyWithImpl(this._self, this._then);

  final _ChatState _self;
  final $Res Function(_ChatState) _then;

/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversationId = null,Object? persisted = null,Object? overlay = freezed,Object? isLoading = null,Object? isGenerating = null,Object? editingMessageId = freezed,Object? failure = freezed,Object? draftSystemPrompt = freezed,Object? draftModel = freezed,}) {
  return _then(_ChatState(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,persisted: null == persisted ? _self._persisted : persisted // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,overlay: freezed == overlay ? _self.overlay : overlay // ignore: cast_nullable_to_non_nullable
as ChatMessage?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isGenerating: null == isGenerating ? _self.isGenerating : isGenerating // ignore: cast_nullable_to_non_nullable
as bool,editingMessageId: freezed == editingMessageId ? _self.editingMessageId : editingMessageId // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,draftSystemPrompt: freezed == draftSystemPrompt ? _self.draftSystemPrompt : draftSystemPrompt // ignore: cast_nullable_to_non_nullable
as String?,draftModel: freezed == draftModel ? _self.draftModel : draftModel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ChatState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<$Res>? get overlay {
    if (_self.overlay == null) {
    return null;
  }

  return $ChatMessageCopyWith<$Res>(_self.overlay!, (value) {
    return _then(_self.copyWith(overlay: value));
  });
}
}

// dart format on
