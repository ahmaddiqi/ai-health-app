import 'package:ai_health_app/core/services/anthropic_llm_service.dart';
import 'package:ai_health_app/core/services/llm_service.dart';
import 'package:ai_health_app/core/services/openai_llm_service.dart';
import 'package:ai_health_app/data/models/llm_config.dart';

class LlmServiceFactory {
  LlmServiceFactory._();

  static LlmService create(LlmConfig config) => switch (config.provider) {
        LlmProvider.anthropic => AnthropicLlmService(config),
        LlmProvider.openAiCompatible => OpenAiLlmService(config),
      };
}
