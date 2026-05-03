import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_health_app/core/providers/llm_providers.dart';
import 'package:ai_health_app/data/models/llm_config.dart';

class OnboardingState {
  final bool isSaving;
  final bool isSaved;
  final String? error;

  const OnboardingState({
    this.isSaving = false,
    this.isSaved = false,
    this.error,
  });
}

class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  Future<void> saveConfig({
    required LlmProvider provider,
    required String apiKey,
    required String baseUrl,
    required String model,
  }) async {
    if (apiKey.trim().isEmpty) {
      state = const OnboardingState(error: 'API key tidak boleh kosong');
      return;
    }
    state = const OnboardingState(isSaving: true);
    try {
      final config = LlmConfig(
        provider: provider,
        apiKey: apiKey.trim(),
        baseUrl: baseUrl.trim().isEmpty
            ? (provider == LlmProvider.anthropic
                ? LlmConfig.defaultAnthropicUrl
                : LlmConfig.defaultOpenAiUrl)
            : baseUrl.trim(),
        model: model.trim().isEmpty
            ? (provider == LlmProvider.anthropic
                ? LlmConfig.defaultAnthropicModel
                : LlmConfig.defaultOpenAiModel)
            : model.trim(),
      );
      final save = ref.read(saveLlmConfigProvider);
      await save(config);
      state = const OnboardingState(isSaved: true);
    } catch (e) {
      state = OnboardingState(error: 'Gagal menyimpan: $e');
    }
  }
}

final onboardingProvider = NotifierProvider<OnboardingNotifier, OnboardingState>(
  OnboardingNotifier.new,
);
