import 'package:flutter/foundation.dart';

import 'ai_config.dart';

/// Build-time environment. Values can be overridden with `--dart-define`.
///
/// ```sh
/// flutter run --dart-define=ASKWISE_PROVIDER=openai \
///   --dart-define=ASKWISE_BASE_URL=https://api.openai.com/v1
/// ```
///
/// API keys are deliberately NOT read from dart-defines: they would be baked
/// into the binary. Keys are entered at runtime and kept in secure storage.
abstract final class Env {
  static const String _providerDefine = String.fromEnvironment(
    'ASKWISE_PROVIDER',
  );

  static const String defaultBaseUrl = String.fromEnvironment(
    'ASKWISE_BASE_URL',
    defaultValue: 'https://api.openai.com/v1',
  );

  static const String defaultModel = String.fromEnvironment(
    'ASKWISE_MODEL',
    defaultValue: 'gpt-4o-mini',
  );

  /// The mock provider is the default in debug builds so the app runs
  /// without an API key; release builds default to the real provider.
  static AiProviderKind get defaultProviderKind => switch (_providerDefine) {
    'mock' => AiProviderKind.mock,
    'openai' => AiProviderKind.openAiCompatible,
    _ => kDebugMode ? AiProviderKind.mock : AiProviderKind.openAiCompatible,
  };

  static bool get enableHttpLogging => kDebugMode;
}

/// Compile-time feature flags for UI that is present but not yet functional.
abstract final class FeatureFlags {
  static const bool attachments = bool.fromEnvironment(
    'ASKWISE_FF_ATTACHMENTS',
    defaultValue: true,
  );

  static const bool voiceInput = bool.fromEnvironment(
    'ASKWISE_FF_VOICE',
    defaultValue: true,
  );
}
