import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/config/ai_config.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/settings_providers.dart';

part 'settings_controller.g.dart';

/// Settings loaded before the first frame (overridden in `bootstrap()`), so
/// theme and onboarding state are known without a loading flash.
@Riverpod(keepAlive: true)
AppSettings initialSettings(Ref ref) => AppSettings.defaults();

@Riverpod(keepAlive: true)
class SettingsController extends _$SettingsController {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  Future<Result<Unit>> _update(AppSettings next) async {
    final result = await ref.read(updateSettingsUseCaseProvider)(next);
    if (result case Ok(:final value) when ref.mounted) state = value;
    return result.map((_) => unit);
  }

  Future<Result<Unit>> setThemeMode(AppThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));

  Future<Result<Unit>> setProviderKind(AiProviderKind kind) =>
      _update(state.copyWith(providerKind: kind));

  Future<Result<Unit>> setBaseUrl(String url) =>
      _update(state.copyWith(baseUrl: url));

  Future<Result<Unit>> setModel(String model) =>
      _update(state.copyWith(model: model));

  Future<Result<Unit>> completeOnboarding({AiProviderKind? providerKind}) =>
      _update(
        state.copyWith(
          onboardingComplete: true,
          providerKind: providerKind ?? state.providerKind,
        ),
      );

  Future<Result<Unit>> saveApiKey(String key) async {
    final result = await ref.read(saveApiKeyUseCaseProvider)(key);
    if (result.isOk && ref.mounted) state = state.copyWith(hasApiKey: true);
    return result;
  }

  Future<Result<Unit>> deleteApiKey() async {
    final result = await ref.read(deleteApiKeyUseCaseProvider)();
    if (result.isOk && ref.mounted) state = state.copyWith(hasApiKey: false);
    return result;
  }

  Future<Result<Unit>> clearAllData() =>
      ref.read(clearAllDataUseCaseProvider)();
}

/// Models offered by the active provider; refetched when the provider
/// configuration changes.
@riverpod
Future<List<ModelInfo>> availableModels(Ref ref) async {
  ref.watch(
    settingsControllerProvider.select(
      (s) => (s.providerKind, s.baseUrl, s.hasApiKey),
    ),
  );
  final result = await ref.watch(listModelsUseCaseProvider)();
  return switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
}
