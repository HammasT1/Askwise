import '../../../../core/config/ai_config.dart';
import '../../../../core/error/result.dart';
import '../entities/app_settings.dart';

abstract interface class SettingsRepository {
  Future<Result<AppSettings>> load();

  /// Persists every field except [AppSettings.hasApiKey], which reflects
  /// the secure store and is changed through [saveApiKey]/[deleteApiKey].
  Future<Result<Unit>> save(AppSettings settings);

  Future<Result<Unit>> saveApiKey(String apiKey);

  Future<Result<Unit>> deleteApiKey();

  /// Full provider configuration including the key. Data layer use only.
  Future<Result<AiConfig>> readAiConfig();

  Future<Result<List<ModelInfo>>> listModels();

  /// Deletes all conversations and messages.
  Future<Result<Unit>> clearConversations();
}
