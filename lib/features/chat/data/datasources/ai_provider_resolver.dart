import '../../../../core/config/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/dio_client.dart';
import 'ai_provider.dart';
import 'mock_ai_provider.dart';
import 'openai_compatible_provider.dart';

typedef ResolvedAi = ({AiProvider provider, String model});
typedef AiConfigLoader = Future<Result<AiConfig>> Function();
typedef AiProviderFactory = AiProvider Function(AiConfig config);

/// Picks the [AiProvider] for the current settings, reusing the instance
/// (and its HTTP connection pool) until the configuration changes.
final class AiProviderResolver {
  AiProviderResolver({
    required this._loadConfig,
    this._factory = defaultFactory,
  });

  final AiConfigLoader _loadConfig;
  final AiProviderFactory _factory;
  AiConfig? _cachedConfig;
  AiProvider? _cachedProvider;

  /// Throws a [Failure] when no usable configuration exists; callers in the
  /// data layer map it like any other error.
  Future<ResolvedAi> resolve() async {
    final config = switch (await _loadConfig()) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
    if (config.kind == AiProviderKind.openAiCompatible && !config.hasApiKey) {
      throw const UnauthorizedFailure('Add your API key in Settings');
    }
    if (config != _cachedConfig || _cachedProvider == null) {
      _cachedConfig = config;
      _cachedProvider = _factory(config);
    }
    return (provider: _cachedProvider!, model: config.model);
  }

  static AiProvider defaultFactory(AiConfig config) => switch (config.kind) {
    AiProviderKind.mock => MockAiProvider(),
    AiProviderKind.openAiCompatible => OpenAiCompatibleProvider(
      createDioClient(baseUrl: config.baseUrl, apiKey: () => config.apiKey),
    ),
  };
}
