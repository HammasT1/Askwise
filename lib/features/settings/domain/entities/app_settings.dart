import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/config/ai_config.dart';
import '../../../../core/config/env.dart';

part 'app_settings.freezed.dart';

enum AppThemeMode {
  system,
  light,
  dark;

  static AppThemeMode fromName(String? name) => AppThemeMode.values.firstWhere(
    (m) => m.name == name,
    orElse: () => AppThemeMode.system,
  );
}

/// User preferences. Holds no secrets: [hasApiKey] only says whether one is
/// stored.
@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default(AppThemeMode.system) AppThemeMode themeMode,
    required AiProviderKind providerKind,
    required String baseUrl,
    required String model,
    @Default(false) bool hasApiKey,
    @Default(false) bool onboardingComplete,
  }) = _AppSettings;

  const AppSettings._();

  factory AppSettings.defaults() => AppSettings(
    providerKind: Env.defaultProviderKind,
    baseUrl: Env.defaultBaseUrl,
    model: Env.defaultModel,
  );

  /// The real provider can't be used without a key.
  bool get needsApiKey =>
      providerKind == AiProviderKind.openAiCompatible && !hasApiKey;
}
