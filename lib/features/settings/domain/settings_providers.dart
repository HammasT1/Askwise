import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'repositories/settings_repository.dart';
import 'usecases/settings_usecases.dart';

part 'settings_providers.g.dart';

/// Override point, see `conversationRepositoryProvider`.
@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    throw UnimplementedError('settingsRepositoryProvider not overridden');

@riverpod
UpdateSettings updateSettingsUseCase(Ref ref) =>
    UpdateSettings(ref.watch(settingsRepositoryProvider));

@riverpod
SaveApiKey saveApiKeyUseCase(Ref ref) =>
    SaveApiKey(ref.watch(settingsRepositoryProvider));

@riverpod
DeleteApiKey deleteApiKeyUseCase(Ref ref) =>
    DeleteApiKey(ref.watch(settingsRepositoryProvider));

@riverpod
ListModels listModelsUseCase(Ref ref) =>
    ListModels(ref.watch(settingsRepositoryProvider));

@riverpod
ClearAllData clearAllDataUseCase(Ref ref) =>
    ClearAllData(ref.watch(settingsRepositoryProvider));
