import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_health_app/core/constants/app_constants.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';
import 'package:ai_health_app/data/models/llm_config.dart';
import 'package:ai_health_app/features/onboarding/logic/onboarding_notifier.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _apiKeyController = TextEditingController();
  final _baseUrlController = TextEditingController();
  final _modelController = TextEditingController();
  LlmProvider _selectedProvider = LlmProvider.anthropic;
  bool _obscureApiKey = true;
  bool _apiKeyFocused = false;

  @override
  void dispose() {
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  String get _defaultBaseUrl => _selectedProvider == LlmProvider.anthropic
      ? LlmConfig.defaultAnthropicUrl
      : LlmConfig.defaultOpenAiUrl;

  String get _defaultModel => _selectedProvider == LlmProvider.anthropic
      ? LlmConfig.defaultAnthropicModel
      : LlmConfig.defaultOpenAiModel;

  String get _apiKeyHint =>
      _selectedProvider == LlmProvider.anthropic ? 'sk-ant-...' : 'sk-...';

  void _save() {
    ref.read(onboardingProvider.notifier).saveConfig(
          provider: _selectedProvider,
          apiKey: _apiKeyController.text,
          baseUrl: _baseUrlController.text,
          model: _modelController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(onboardingProvider, (_, next) {
      if (next.isSaved) {
        context.go(AppConstants.routeDashboard);
      }
    });

    final state = ref.watch(onboardingProvider);

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.containerPadding,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.lg),
              // Logo circle
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'GS',
                    style: AppTextStyles.h1.copyWith(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'GulaSmart',
                style: AppTextStyles.display.copyWith(color: AppColors.primary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Pantau gula & kalori harianmu dengan AI',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              // Form card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: [AppColors.cardShadow],
                ),
                padding: const EdgeInsets.all(AppSpacing.containerPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Provider segmented control
                    Text(
                      'Provider',
                      style: AppTextStyles.labelMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(
                                () => _selectedProvider = LlmProvider.anthropic),
                            child: Container(
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _selectedProvider == LlmProvider.anthropic
                                    ? AppColors.primary
                                    : AppColors.surfaceContainerLow,
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(AppRadius.sm),
                                ),
                              ),
                              child: Text(
                                'Anthropic (Claude)',
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: _selectedProvider == LlmProvider.anthropic
                                      ? AppColors.onPrimary
                                      : AppColors.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() =>
                                _selectedProvider = LlmProvider.openAiCompatible),
                            child: Container(
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _selectedProvider ==
                                        LlmProvider.openAiCompatible
                                    ? AppColors.primary
                                    : AppColors.surfaceContainerLow,
                                borderRadius: const BorderRadius.horizontal(
                                  right: Radius.circular(AppRadius.sm),
                                ),
                              ),
                              child: Text(
                                'OpenAI Compatible',
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: _selectedProvider ==
                                          LlmProvider.openAiCompatible
                                      ? AppColors.onPrimary
                                      : AppColors.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // API Key field
                    Text('API Key', style: AppTextStyles.labelMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Focus(
                      onFocusChange: (f) =>
                          setState(() => _apiKeyFocused = f),
                      child: TextField(
                        controller: _apiKeyController,
                        obscureText: _obscureApiKey,
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.onSurface),
                        decoration: InputDecoration(
                          hintText: _apiKeyHint,
                          hintStyle: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.outline),
                          filled: true,
                          fillColor: AppColors.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm + AppSpacing.xs,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            borderSide: const BorderSide(
                                color: AppColors.outlineVariant, width: 1),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            borderSide: const BorderSide(
                                color: AppColors.outlineVariant, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            borderSide: const BorderSide(
                                color: AppColors.primary, width: 1.5),
                          ),
                          suffixIcon: GestureDetector(
                            onTap: () =>
                                setState(() => _obscureApiKey = !_obscureApiKey),
                            child: Icon(
                              _obscureApiKey
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: _apiKeyFocused
                                  ? AppColors.primary
                                  : AppColors.outline,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Base URL field
                    Text('Base URL (opsional)', style: AppTextStyles.labelMedium),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _baseUrlController,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.onSurface),
                      decoration: InputDecoration(
                        hintText: _defaultBaseUrl,
                        hintStyle: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.outline),
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm + AppSpacing.xs,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: const BorderSide(
                              color: AppColors.outlineVariant, width: 1),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: const BorderSide(
                              color: AppColors.outlineVariant, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Model field
                    Text('Model (opsional)', style: AppTextStyles.labelMedium),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _modelController,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.onSurface),
                      decoration: InputDecoration(
                        hintText: _defaultModel,
                        hintStyle: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.outline),
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm + AppSpacing.xs,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: const BorderSide(
                              color: AppColors.outlineVariant, width: 1),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: const BorderSide(
                              color: AppColors.outlineVariant, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                        ),
                      ),
                    ),
                    if (state.error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        state.error!,
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.error),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    // Save button
                    GestureDetector(
                      onTap: state.isSaving ? null : _save,
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: state.isSaving
                              ? AppColors.primary.withValues(alpha: 0.6)
                              : AppColors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        alignment: Alignment.center,
                        child: state.isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: AppColors.onPrimary,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Mulai Sekarang',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: AppColors.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
