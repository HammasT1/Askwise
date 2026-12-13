// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Settings loaded before the first frame (overridden in `bootstrap()`), so
/// theme and onboarding state are known without a loading flash.

@ProviderFor(initialSettings)
final initialSettingsProvider = InitialSettingsProvider._();

/// Settings loaded before the first frame (overridden in `bootstrap()`), so
/// theme and onboarding state are known without a loading flash.

final class InitialSettingsProvider
    extends $FunctionalProvider<AppSettings, AppSettings, AppSettings>
    with $Provider<AppSettings> {
  /// Settings loaded before the first frame (overridden in `bootstrap()`), so
  /// theme and onboarding state are known without a loading flash.
  InitialSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'initialSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$initialSettingsHash();

  @$internal
  @override
  $ProviderElement<AppSettings> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppSettings create(Ref ref) {
    return initialSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppSettings>(value),
    );
  }
}

String _$initialSettingsHash() => r'350dee5ade290d6e0e4e82aede616e0e4596fff1';

@ProviderFor(SettingsController)
final settingsControllerProvider = SettingsControllerProvider._();

final class SettingsControllerProvider
    extends $NotifierProvider<SettingsController, AppSettings> {
  SettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsControllerHash();

  @$internal
  @override
  SettingsController create() => SettingsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppSettings>(value),
    );
  }
}

String _$settingsControllerHash() =>
    r'adbc9f40806a67081c1c9b2f6259c168c2bbfa89';

abstract class _$SettingsController extends $Notifier<AppSettings> {
  AppSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppSettings, AppSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppSettings, AppSettings>,
              AppSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Models offered by the active provider; refetched when the provider
/// configuration changes.

@ProviderFor(availableModels)
final availableModelsProvider = AvailableModelsProvider._();

/// Models offered by the active provider; refetched when the provider
/// configuration changes.

final class AvailableModelsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ModelInfo>>,
          List<ModelInfo>,
          FutureOr<List<ModelInfo>>
        >
    with $FutureModifier<List<ModelInfo>>, $FutureProvider<List<ModelInfo>> {
  /// Models offered by the active provider; refetched when the provider
  /// configuration changes.
  AvailableModelsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'availableModelsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$availableModelsHash();

  @$internal
  @override
  $FutureProviderElement<List<ModelInfo>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ModelInfo>> create(Ref ref) {
    return availableModels(ref);
  }
}

String _$availableModelsHash() => r'10fdc5ef138a55dc87bc1997704e7b872e5155ce';
