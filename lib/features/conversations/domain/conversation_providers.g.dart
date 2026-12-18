// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Override point: the composition root (`lib/bootstrap.dart`) supplies the
/// data-layer implementation; tests supply fakes.

@ProviderFor(conversationRepository)
final conversationRepositoryProvider = ConversationRepositoryProvider._();

/// Override point: the composition root (`lib/bootstrap.dart`) supplies the
/// data-layer implementation; tests supply fakes.

final class ConversationRepositoryProvider
    extends
        $FunctionalProvider<
          ConversationRepository,
          ConversationRepository,
          ConversationRepository
        >
    with $Provider<ConversationRepository> {
  /// Override point: the composition root (`lib/bootstrap.dart`) supplies the
  /// data-layer implementation; tests supply fakes.
  ConversationRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'conversationRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$conversationRepositoryHash();

  @$internal
  @override
  $ProviderElement<ConversationRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ConversationRepository create(Ref ref) {
    return conversationRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConversationRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConversationRepository>(value),
    );
  }
}

String _$conversationRepositoryHash() =>
    r'6fdec7c70d9088d7f0762faaee7f1b5eb679df30';

@ProviderFor(watchConversationsUseCase)
final watchConversationsUseCaseProvider = WatchConversationsUseCaseProvider._();

final class WatchConversationsUseCaseProvider
    extends
        $FunctionalProvider<
          WatchConversations,
          WatchConversations,
          WatchConversations
        >
    with $Provider<WatchConversations> {
  WatchConversationsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchConversationsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchConversationsUseCaseHash();

  @$internal
  @override
  $ProviderElement<WatchConversations> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WatchConversations create(Ref ref) {
    return watchConversationsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchConversations value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchConversations>(value),
    );
  }
}

String _$watchConversationsUseCaseHash() =>
    r'08ca32dd807ecf413e4c65a86def58979009ca71';

@ProviderFor(watchConversationUseCase)
final watchConversationUseCaseProvider = WatchConversationUseCaseProvider._();

final class WatchConversationUseCaseProvider
    extends
        $FunctionalProvider<
          WatchConversation,
          WatchConversation,
          WatchConversation
        >
    with $Provider<WatchConversation> {
  WatchConversationUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchConversationUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchConversationUseCaseHash();

  @$internal
  @override
  $ProviderElement<WatchConversation> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WatchConversation create(Ref ref) {
    return watchConversationUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchConversation value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchConversation>(value),
    );
  }
}

String _$watchConversationUseCaseHash() =>
    r'7d3d9508da9bdcb8836a57b430a039d85206d439';

@ProviderFor(renameConversationUseCase)
final renameConversationUseCaseProvider = RenameConversationUseCaseProvider._();

final class RenameConversationUseCaseProvider
    extends
        $FunctionalProvider<
          RenameConversation,
          RenameConversation,
          RenameConversation
        >
    with $Provider<RenameConversation> {
  RenameConversationUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'renameConversationUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$renameConversationUseCaseHash();

  @$internal
  @override
  $ProviderElement<RenameConversation> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RenameConversation create(Ref ref) {
    return renameConversationUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RenameConversation value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RenameConversation>(value),
    );
  }
}

String _$renameConversationUseCaseHash() =>
    r'b017075e46d0c731cefce9f5ad5886fe36f36f48';

@ProviderFor(setSystemPromptUseCase)
final setSystemPromptUseCaseProvider = SetSystemPromptUseCaseProvider._();

final class SetSystemPromptUseCaseProvider
    extends
        $FunctionalProvider<SetSystemPrompt, SetSystemPrompt, SetSystemPrompt>
    with $Provider<SetSystemPrompt> {
  SetSystemPromptUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setSystemPromptUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setSystemPromptUseCaseHash();

  @$internal
  @override
  $ProviderElement<SetSystemPrompt> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SetSystemPrompt create(Ref ref) {
    return setSystemPromptUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetSystemPrompt value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetSystemPrompt>(value),
    );
  }
}

String _$setSystemPromptUseCaseHash() =>
    r'49d585a3e3b532a0ad4e38c96f7f57f7443d0628';

@ProviderFor(setConversationModelUseCase)
final setConversationModelUseCaseProvider =
    SetConversationModelUseCaseProvider._();

final class SetConversationModelUseCaseProvider
    extends
        $FunctionalProvider<
          SetConversationModel,
          SetConversationModel,
          SetConversationModel
        >
    with $Provider<SetConversationModel> {
  SetConversationModelUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setConversationModelUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setConversationModelUseCaseHash();

  @$internal
  @override
  $ProviderElement<SetConversationModel> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SetConversationModel create(Ref ref) {
    return setConversationModelUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetConversationModel value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetConversationModel>(value),
    );
  }
}

String _$setConversationModelUseCaseHash() =>
    r'ef9afdce5e90f962125b538c204cfe0b5f0121b0';

@ProviderFor(deleteConversationUseCase)
final deleteConversationUseCaseProvider = DeleteConversationUseCaseProvider._();

final class DeleteConversationUseCaseProvider
    extends
        $FunctionalProvider<
          DeleteConversation,
          DeleteConversation,
          DeleteConversation
        >
    with $Provider<DeleteConversation> {
  DeleteConversationUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteConversationUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteConversationUseCaseHash();

  @$internal
  @override
  $ProviderElement<DeleteConversation> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeleteConversation create(Ref ref) {
    return deleteConversationUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeleteConversation value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeleteConversation>(value),
    );
  }
}

String _$deleteConversationUseCaseHash() =>
    r'a0d726f1999bf63576aebb6dc685e4e4d165275a';

@ProviderFor(restoreConversationUseCase)
final restoreConversationUseCaseProvider =
    RestoreConversationUseCaseProvider._();

final class RestoreConversationUseCaseProvider
    extends
        $FunctionalProvider<
          RestoreConversation,
          RestoreConversation,
          RestoreConversation
        >
    with $Provider<RestoreConversation> {
  RestoreConversationUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'restoreConversationUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$restoreConversationUseCaseHash();

  @$internal
  @override
  $ProviderElement<RestoreConversation> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RestoreConversation create(Ref ref) {
    return restoreConversationUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RestoreConversation value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RestoreConversation>(value),
    );
  }
}

String _$restoreConversationUseCaseHash() =>
    r'8572bb0fb034b81c142725718a0ee32f598bab73';

@ProviderFor(purgeDeletedConversationsUseCase)
final purgeDeletedConversationsUseCaseProvider =
    PurgeDeletedConversationsUseCaseProvider._();

final class PurgeDeletedConversationsUseCaseProvider
    extends
        $FunctionalProvider<
          PurgeDeletedConversations,
          PurgeDeletedConversations,
          PurgeDeletedConversations
        >
    with $Provider<PurgeDeletedConversations> {
  PurgeDeletedConversationsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'purgeDeletedConversationsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$purgeDeletedConversationsUseCaseHash();

  @$internal
  @override
  $ProviderElement<PurgeDeletedConversations> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PurgeDeletedConversations create(Ref ref) {
    return purgeDeletedConversationsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PurgeDeletedConversations value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PurgeDeletedConversations>(value),
    );
  }
}

String _$purgeDeletedConversationsUseCaseHash() =>
    r'2e1490af2083330dcd83774ccef76fe8a6ce91a9';
