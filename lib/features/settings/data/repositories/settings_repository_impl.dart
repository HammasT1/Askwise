import '../../../../core/config/ai_config.dart';
import '../../../../core/config/env.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';

typedef ModelLister = Future<List<ModelInfo>> Function();

final class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({
    required this._local,
    required this._listModels,
  });

  final SettingsLocalDataSource _local;
  final ModelLister _listModels;

  static const String _themeKey = 'theme_mode';
  static const String _providerKey = 'provider_kind';
  static const String _modelKey = 'model';
  static const String _onboardingKey = 'onboarding_complete';

  static Failure _storage(Object e, StackTrace _) =>
      StorageFailure('Could not access settings', e);

  @override
  Future<Result<AppSettings>> load() => Result.guard(() async {
    final values = await _local.readAll();
    final defaults = AppSettings.defaults();
    final baseUrl = await _local.readSecret(
      SettingsLocalDataSource.baseUrlKey,
    );
    final apiKey = await _local.readSecret(SettingsLocalDataSource.apiKeyKey);
    return AppSettings(
      themeMode: AppThemeMode.fromName(values[_themeKey]),
      providerKind: AiProviderKind.fromName(
        values[_providerKey],
        Env.defaultProviderKind,
      ),
      baseUrl: (baseUrl == null || baseUrl.isEmpty)
          ? defaults.baseUrl
          : baseUrl,
      model: values[_modelKey] ?? defaults.model,
      hasApiKey: apiKey != null && apiKey.isNotEmpty,
      onboardingComplete: values[_onboardingKey] == 'true',
    );
  }, onError: _storage);

  @override
  Future<Result<Unit>> save(AppSettings settings) => Result.guard(() async {
    await _local.writeAll({
      _themeKey: settings.themeMode.name,
      _providerKey: settings.providerKind.name,
      _modelKey: settings.model,
      _onboardingKey: '${settings.onboardingComplete}',
    });
    await _local.writeSecret(
      SettingsLocalDataSource.baseUrlKey,
      settings.baseUrl,
    );
    return unit;
  }, onError: _storage);

  @override
  Future<Result<Unit>> saveApiKey(String apiKey) => Result.guard(() async {
    await _local.writeSecret(SettingsLocalDataSource.apiKeyKey, apiKey);
    return unit;
  }, onError: _storage);

  @override
  Future<Result<Unit>> deleteApiKey() => Result.guard(() async {
    await _local.deleteSecret(SettingsLocalDataSource.apiKeyKey);
    return unit;
  }, onError: _storage);

  @override
  Future<Result<AiConfig>> readAiConfig() async {
    final loaded = await load();
    return loaded.flatMap(
      (s) => Result.guard(() async {
        final key = await _local.readSecret(SettingsLocalDataSource.apiKeyKey);
        return AiConfig(
          kind: s.providerKind,
          baseUrl: s.baseUrl,
          model: s.model,
          apiKey: key,
        );
      }, onError: _storage),
    );
  }

  @override
  Future<Result<List<ModelInfo>>> listModels() => Result.guard(_listModels);

  @override
  Future<Result<Unit>> clearConversations() => Result.guard(() async {
    await _local.clearConversations();
    return unit;
  }, onError: _storage);
}
