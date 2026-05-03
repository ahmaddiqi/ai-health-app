enum LlmProvider { anthropic, openAiCompatible }

class LlmConfig {
  final String apiKey;
  final String baseUrl;
  final String model;
  final LlmProvider provider;

  const LlmConfig({
    required this.apiKey,
    required this.baseUrl,
    required this.model,
    required this.provider,
  });

  static const defaultAnthropicUrl = 'https://api.anthropic.com';
  static const defaultAnthropicModel = 'claude-haiku-4-5-20251001';
  static const defaultOpenAiUrl = 'https://api.openai.com';
  static const defaultOpenAiModel = 'gpt-4o-mini';

  factory LlmConfig.fromJson(Map<String, dynamic> json) => LlmConfig(
        apiKey: json['apiKey'] as String,
        baseUrl: json['baseUrl'] as String,
        model: json['model'] as String,
        provider: LlmProvider.values[json['providerIndex'] as int],
      );

  Map<String, dynamic> toJson() => {
        'apiKey': apiKey,
        'baseUrl': baseUrl,
        'model': model,
        'providerIndex': provider.index,
      };
}
