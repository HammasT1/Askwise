import '../../../../core/config/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

final class LoadSettings {
  const LoadSettings(this._repository);
  final SettingsRepository _repository;

  Future<Result<AppSettings>> call() => _repository.load();
}

/// Validates and persists non-secret settings.
final class UpdateSettings {
  const UpdateSettings(this._repository);
  final SettingsRepository _repository;

  Future<Result<AppSettings>> call(AppSettings settings) async {
    final url = normalizeBaseUrl(settings.baseUrl);
    if (url == null) {
      return const Err(ValidationFailure('Enter a valid http(s) base URL'));
    }
    final model = settings.model.trim();
    if (model.isEmpty) {
      return const Err(ValidationFailure('Model cannot be empty'));
    }
    final clean = settings.copyWith(baseUrl: url, model: model);
    return (await _repository.save(clean)).map((_) => clean);
  }

  /// Trims, strips trailing slashes and requires an http(s) URL with a host.
  static String? normalizeBaseUrl(String input) {
    final trimmed = input.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !(uri.isScheme('https') || uri.isScheme('http')) ||
        uri.host.isEmpty) {
      return null;
    }
    return trimmed;
  }
}

final class SaveApiKey {
  const SaveApiKey(this._repository);
  final SettingsRepository _repository;

  Future<Result<Unit>> call(String apiKey) {
    final key = apiKey.trim();
    if (key.length < 8 || key.contains(RegExp(r'\s'))) {
      return Future.value(
        const Err(ValidationFailure('That does not look like an API key')),
      );
    }
    return _repository.saveApiKey(key);
  }
}

final class DeleteApiKey {
  const DeleteApiKey(this._repository);
  final SettingsRepository _repository;

  Future<Result<Unit>> call() => _repository.deleteApiKey();
}

final class ListModels {
  const ListModels(this._repository);
  final SettingsRepository _repository;

  Future<Result<List<ModelInfo>>> call() => _repository.listModels();
}

final class ClearAllData {
  const ClearAllData(this._repository);
  final SettingsRepository _repository;

  Future<Result<Unit>> call() => _repository.clearConversations();
}
