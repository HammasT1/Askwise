// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Override point, see `conversationRepositoryProvider`.

@ProviderFor(chatRepository)
final chatRepositoryProvider = ChatRepositoryProvider._();

/// Override point, see `conversationRepositoryProvider`.

final class ChatRepositoryProvider
    extends $FunctionalProvider<ChatRepository, ChatRepository, ChatRepository>
    with $Provider<ChatRepository> {
  /// Override point, see `conversationRepositoryProvider`.
  ChatRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChatRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChatRepository create(Ref ref) {
    return chatRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChatRepository>(value),
    );
  }
}

String _$chatRepositoryHash() => r'aba49ab1d408a7fc3f303a5e3d6754217c87cc1e';

@ProviderFor(clock)
final clockProvider = ClockProvider._();

final class ClockProvider extends $FunctionalProvider<Clock, Clock, Clock>
    with $Provider<Clock> {
  ClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clockHash();

  @$internal
  @override
  $ProviderElement<Clock> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Clock create(Ref ref) {
    return clock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Clock value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Clock>(value),
    );
  }
}

String _$clockHash() => r'b2969fc7f5261f62137e0cfbaf5eccd68cd4516e';

@ProviderFor(idGenerator)
final idGeneratorProvider = IdGeneratorProvider._();

final class IdGeneratorProvider
    extends $FunctionalProvider<IdGenerator, IdGenerator, IdGenerator>
    with $Provider<IdGenerator> {
  IdGeneratorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'idGeneratorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$idGeneratorHash();

  @$internal
  @override
  $ProviderElement<IdGenerator> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IdGenerator create(Ref ref) {
    return idGenerator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IdGenerator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IdGenerator>(value),
    );
  }
}

String _$idGeneratorHash() => r'67b24bcaa479b579b49ac786b564bb075fb4df27';

@ProviderFor(getMessagesUseCase)
final getMessagesUseCaseProvider = GetMessagesUseCaseProvider._();

final class GetMessagesUseCaseProvider
    extends $FunctionalProvider<GetMessages, GetMessages, GetMessages>
    with $Provider<GetMessages> {
  GetMessagesUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getMessagesUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getMessagesUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetMessages> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetMessages create(Ref ref) {
    return getMessagesUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetMessages value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetMessages>(value),
    );
  }
}

String _$getMessagesUseCaseHash() =>
    r'b2800ac5cd00971476ed4d90a49baa64aaddc904';

@ProviderFor(sendMessageUseCase)
final sendMessageUseCaseProvider = SendMessageUseCaseProvider._();

final class SendMessageUseCaseProvider
    extends $FunctionalProvider<SendMessage, SendMessage, SendMessage>
    with $Provider<SendMessage> {
  SendMessageUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sendMessageUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sendMessageUseCaseHash();

  @$internal
  @override
  $ProviderElement<SendMessage> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SendMessage create(Ref ref) {
    return sendMessageUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SendMessage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SendMessage>(value),
    );
  }
}

String _$sendMessageUseCaseHash() =>
    r'60c4ef70c6098252da173899efa52dba53adb263';

@ProviderFor(streamReplyUseCase)
final streamReplyUseCaseProvider = StreamReplyUseCaseProvider._();

final class StreamReplyUseCaseProvider
    extends $FunctionalProvider<StreamReply, StreamReply, StreamReply>
    with $Provider<StreamReply> {
  StreamReplyUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'streamReplyUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$streamReplyUseCaseHash();

  @$internal
  @override
  $ProviderElement<StreamReply> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StreamReply create(Ref ref) {
    return streamReplyUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StreamReply value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StreamReply>(value),
    );
  }
}

String _$streamReplyUseCaseHash() =>
    r'd4777ad77d18e370789837fb17a9371b24c68bba';

@ProviderFor(cancelReplyUseCase)
final cancelReplyUseCaseProvider = CancelReplyUseCaseProvider._();

final class CancelReplyUseCaseProvider
    extends $FunctionalProvider<CancelReply, CancelReply, CancelReply>
    with $Provider<CancelReply> {
  CancelReplyUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cancelReplyUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cancelReplyUseCaseHash();

  @$internal
  @override
  $ProviderElement<CancelReply> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CancelReply create(Ref ref) {
    return cancelReplyUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CancelReply value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CancelReply>(value),
    );
  }
}

String _$cancelReplyUseCaseHash() =>
    r'7b7e07389daadfe192cc44a11209134875944f45';

@ProviderFor(regenerateReplyUseCase)
final regenerateReplyUseCaseProvider = RegenerateReplyUseCaseProvider._();

final class RegenerateReplyUseCaseProvider
    extends
        $FunctionalProvider<RegenerateReply, RegenerateReply, RegenerateReply>
    with $Provider<RegenerateReply> {
  RegenerateReplyUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'regenerateReplyUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$regenerateReplyUseCaseHash();

  @$internal
  @override
  $ProviderElement<RegenerateReply> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RegenerateReply create(Ref ref) {
    return regenerateReplyUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RegenerateReply value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RegenerateReply>(value),
    );
  }
}

String _$regenerateReplyUseCaseHash() =>
    r'eb505200cb3a7d136505eecbf742388d8f0ad9b0';

@ProviderFor(editMessageUseCase)
final editMessageUseCaseProvider = EditMessageUseCaseProvider._();

final class EditMessageUseCaseProvider
    extends $FunctionalProvider<EditMessage, EditMessage, EditMessage>
    with $Provider<EditMessage> {
  EditMessageUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'editMessageUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$editMessageUseCaseHash();

  @$internal
  @override
  $ProviderElement<EditMessage> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  EditMessage create(Ref ref) {
    return editMessageUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EditMessage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EditMessage>(value),
    );
  }
}

String _$editMessageUseCaseHash() =>
    r'079ade6325a389b2029d5941deb29543ee51e140';
