import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_health_app/core/providers/llm_providers.dart';
import 'package:ai_health_app/data/models/llm_config.dart';
import 'package:ai_health_app/features/onboarding/logic/onboarding_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ProviderContainer buildContainer({
    Future<void> Function(LlmConfig)? saveFn,
  }) {
    Future<Null> wrappedSave(LlmConfig c) async {
      await (saveFn ?? (_) async {})(c);
      return null;
    }

    return ProviderContainer(
      overrides: [
        saveLlmConfigProvider.overrideWithValue(wrappedSave),
      ],
    );
  }

  group('OnboardingNotifier', () {
    test('1. initial state: isSaving=false, isSaved=false, error=null', () {
      final container = buildContainer();
      addTearDown(container.dispose);

      final state = container.read(onboardingProvider);
      expect(state.isSaving, isFalse);
      expect(state.isSaved, isFalse);
      expect(state.error, isNull);
    });

    test('2. saveConfig() — empty apiKey → state.error set', () async {
      final container = buildContainer();
      addTearDown(container.dispose);

      await container.read(onboardingProvider.notifier).saveConfig(
            provider: LlmProvider.anthropic,
            apiKey: '',
            baseUrl: '',
            model: '',
          );

      final state = container.read(onboardingProvider);
      expect(state.error, equals('API key tidak boleh kosong'));
      expect(state.isSaved, isFalse);
    });

    test('2b. saveConfig() — whitespace-only apiKey → state.error set',
        () async {
      final container = buildContainer();
      addTearDown(container.dispose);

      await container.read(onboardingProvider.notifier).saveConfig(
            provider: LlmProvider.anthropic,
            apiKey: '   ',
            baseUrl: '',
            model: '',
          );

      final state = container.read(onboardingProvider);
      expect(state.error, equals('API key tidak boleh kosong'));
    });

    test('3. saveConfig() — valid Anthropic → isSaved=true, save called with correct config',
        () async {
      LlmConfig? captured;
      final container = buildContainer(saveFn: (c) async { captured = c; });
      addTearDown(container.dispose);

      await container.read(onboardingProvider.notifier).saveConfig(
            provider: LlmProvider.anthropic,
            apiKey: 'sk-test-key',
            baseUrl: '',
            model: '',
          );

      final state = container.read(onboardingProvider);
      expect(state.isSaved, isTrue);
      expect(state.error, isNull);
      expect(captured, isNotNull);
      expect(captured!.provider, equals(LlmProvider.anthropic));
      expect(captured!.apiKey, equals('sk-test-key'));
      expect(captured!.baseUrl, equals(LlmConfig.defaultAnthropicUrl));
      expect(captured!.model, equals(LlmConfig.defaultAnthropicModel));
    });

    test(
        '4. saveConfig() — valid OpenAI-compatible with custom URL → correct baseUrl used',
        () async {
      LlmConfig? captured;
      final container = buildContainer(saveFn: (c) async { captured = c; });
      addTearDown(container.dispose);

      await container.read(onboardingProvider.notifier).saveConfig(
            provider: LlmProvider.openAiCompatible,
            apiKey: 'custom-key',
            baseUrl: 'https://my-custom-llm.example.com',
            model: 'custom-model',
          );

      final state = container.read(onboardingProvider);
      expect(state.isSaved, isTrue);
      expect(captured!.baseUrl, equals('https://my-custom-llm.example.com'));
      expect(captured!.model, equals('custom-model'));
      expect(captured!.provider, equals(LlmProvider.openAiCompatible));
    });

    test('5. saveConfig() — empty baseUrl → uses provider default URL',
        () async {
      LlmConfig? captured;
      final container = buildContainer(saveFn: (c) async { captured = c; });
      addTearDown(container.dispose);

      await container.read(onboardingProvider.notifier).saveConfig(
            provider: LlmProvider.openAiCompatible,
            apiKey: 'custom-key',
            baseUrl: '',
            model: '',
          );

      final state = container.read(onboardingProvider);
      expect(state.isSaved, isTrue);
      expect(captured!.baseUrl, equals(LlmConfig.defaultOpenAiUrl));
      expect(captured!.model, equals(LlmConfig.defaultOpenAiModel));
    });

    test('6. saveConfig() — save throws → state.error set', () async {
      final container = buildContainer(
        saveFn: (_) async => throw Exception('Network failure'),
      );
      addTearDown(container.dispose);

      await container.read(onboardingProvider.notifier).saveConfig(
            provider: LlmProvider.anthropic,
            apiKey: 'sk-test-key',
            baseUrl: '',
            model: '',
          );

      final state = container.read(onboardingProvider);
      expect(state.isSaved, isFalse);
      expect(state.error, isNotNull);
      expect(state.error, contains('Gagal menyimpan'));
    });
  });
}
