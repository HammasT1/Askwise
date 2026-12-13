// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Override point, see `conversationRepositoryProvider`.

@ProviderFor(settingsRepository)
final settingsRepositoryProvider = SettingsRepositoryProvider._();

/// Override point, see `conversationRepositoryProvider`.

final class SettingsRepositoryProvider
    extends
        $FunctionalProvider<
          SettingsRepository,
          SettingsRepository,
          SettingsRepository
        >
    with $Provider<SettingsRepository> {
  /// Override point, see `conversationRepositoryProvider`.
  SettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SettingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SettingsRepository create(Ref ref) {
    return settingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsRepository>(value),
    );
  }
}

String _$settingsRepositoryHash() =>
    r'254fc45005f63db9260f0e2b9c8cfd4d38e06afd';

@ProviderFor(updateSettingsUseCase)
final updateSettingsUseCaseProvider = UpdateSettingsUseCaseProvider._();

final class UpdateSettingsUseCaseProvider
    extends $FunctionalProvider<UpdateSettings, UpdateSettings, UpdateSettings>
    with $Provider<UpdateSettings> {
  UpdateSettingsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateSettingsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateSettingsUseCaseHash();

  @$internal
  @override
  $ProviderElement<UpdateSettings> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UpdateSettings create(Ref ref) {
    return updateSettingsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateSettings>(value),
    );
  }
}

String _$updateSettingsUseCaseHash() =>
    r'001b34e3f1ec2a8efe2ee34ac30758f8dea60fc7';

@ProviderFor(saveApiKeyUseCase)
final saveApiKeyUseCaseProvider = SaveApiKeyUseCaseProvider._();

final class SaveApiKeyUseCaseProvider
    extends $FunctionalProvider<SaveApiKey, SaveApiKey, SaveApiKey>
    with $Provider<SaveApiKey> {
  SaveApiKeyUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveApiKeyUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveApiKeyUseCaseHash();

  @$internal
  @override
  $ProviderElement<SaveApiKey> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SaveApiKey create(Ref ref) {
    return saveApiKeyUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveApiKey value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveApiKey>(value),
    );
  }
}

String _$saveApiKeyUseCaseHash() => r'6fef76ace29b8b7aa915398e432c218d846afec6';

@ProviderFor(deleteApiKeyUseCase)
final deleteApiKeyUseCaseProvider = DeleteApiKeyUseCaseProvider._();

final class DeleteApiKeyUseCaseProvider
    extends $FunctionalProvider<DeleteApiKey, DeleteApiKey, DeleteApiKey>
    with $Provider<DeleteApiKey> {
  DeleteApiKeyUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteApiKeyUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteApiKeyUseCaseHash();

  @$internal
  @override
  $ProviderElement<DeleteApiKey> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeleteApiKey create(Ref ref) {
    return deleteApiKeyUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeleteApiKey value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeleteApiKey>(value),
    );
  }
}

String _$deleteApiKeyUseCaseHash() =>
    r'1f981aa14bf19487c7b524dac0f0338a3331abf5';

@ProviderFor(listModelsUseCase)
final listModelsUseCaseProvider = ListModelsUseCaseProvider._();

final class ListModelsUseCaseProvider
    extends $FunctionalProvider<ListModels, ListModels, ListModels>
    with $Provider<ListModels> {
  ListModelsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'listModelsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$listModelsUseCaseHash();

  @$internal
  @override
  $ProviderElement<ListModels> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ListModels create(Ref ref) {
    return listModelsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ListModels value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ListModels>(value),
    );
  }
}

String _$listModelsUseCaseHash() => r'4469cd177cb3a4ede335db05e5e71ccbafa58ccf';

@ProviderFor(clearAllDataUseCase)
final clearAllDataUseCaseProvider = ClearAllDataUseCaseProvider._();

final class ClearAllDataUseCaseProvider
    extends $FunctionalProvider<ClearAllData, ClearAllData, ClearAllData>
    with $Provider<ClearAllData> {
  ClearAllDataUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clearAllDataUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clearAllDataUseCaseHash();

  @$internal
  @override
  $ProviderElement<ClearAllData> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ClearAllData create(Ref ref) {
    return clearAllDataUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClearAllData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClearAllData>(value),
    );
  }
}

String _$clearAllDataUseCaseHash() =>
    r'db43c2b3bd5af5587b983d785b44b3663e02a5c3';
