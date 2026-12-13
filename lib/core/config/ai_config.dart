/// Which backend generates replies.
enum AiProviderKind {
  /// Local fake that streams canned answers. No network, no key.
  mock,

  /// OpenAI or any server exposing the OpenAI chat-completions API.
  openAiCompatible;

  static AiProviderKind fromName(String? name, AiProviderKind fallback) =>
      AiProviderKind.values.firstWhere(
        (k) => k.name == name,
        orElse: () => fallback,
      );
}

/// Everything needed to talk to an AI backend. Contains the API key, so it
/// must never be logged: [toString] redacts it.
final class AiConfig {
  const AiConfig({
    required this.kind,
    required this.baseUrl,
    required this.model,
    this.apiKey,
  });

  final AiProviderKind kind;
  final String baseUrl;
  final String model;
  final String? apiKey;

  bool get hasApiKey => apiKey != null && apiKey!.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is AiConfig &&
      other.kind == kind &&
      other.baseUrl == baseUrl &&
      other.model == model &&
      other.apiKey == apiKey;

  @override
  int get hashCode => Object.hash(kind, baseUrl, model, apiKey);

  @override
  String toString() =>
      'AiConfig(kind: $kind, model: $model, apiKey: ${hasApiKey ? '<redacted>' : 'none'})';
}

/// A model offered by the active provider.
final class ModelInfo {
  const ModelInfo({required this.id, this.ownedBy});

  final String id;
  final String? ownedBy;

  @override
  bool operator ==(Object other) =>
      other is ModelInfo && other.id == id && other.ownedBy == ownedBy;

  @override
  int get hashCode => Object.hash(id, ownedBy);

  @override
  String toString() => 'ModelInfo($id)';
}
