import 'package:hive_flutter/hive_flutter.dart';
part 'llm_config.g.dart';

enum LlmProvider { anthropic, openAiCompatible }

class LlmProviderAdapter extends TypeAdapter<LlmProvider> {
  @override
  final int typeId = 5;

  @override
  LlmProvider read(BinaryReader reader) {
    return LlmProvider.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, LlmProvider obj) {
    writer.writeByte(obj.index);
  }
}

@HiveType(typeId: 0)
class LlmConfig extends HiveObject {
  @HiveField(0)
  final String apiKey;
  @HiveField(1)
  final String baseUrl;
  @HiveField(2)
  final String model;
  @HiveField(3)
  final LlmProvider provider;

  LlmConfig({
    required this.apiKey,
    required this.baseUrl,
    required this.model,
    required this.provider,
  });

  static const defaultAnthropicUrl = 'https://api.anthropic.com';
  static const defaultAnthropicModel = 'claude-haiku-4-5-20251001';
  static const defaultOpenAiUrl = 'https://openrouter.ai/api/v1';
  static const defaultOpenAiModel = 'qwen/qwen2.5-vl-7b-instruct';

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
