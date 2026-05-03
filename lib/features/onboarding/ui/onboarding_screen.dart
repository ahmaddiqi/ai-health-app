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
              Text(
                'GulaSmart',
                style: AppTextStyles.display.copyWith(color: AppColors.primary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Pantau asupan gula & kalori harianmu dengan AI',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              // Provider selector
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        AppSpacing.xs,
                      ),
                      child: Text(
                        'Provider',
                        style: AppTextStyles.labelMedium,
                      ),
                    ),
                    DropdownButton<LlmProvider>(
                      value: _selectedProvider,
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedProvider = v);
                      },
                      items: const [
                        DropdownMenuItem(
                          value: LlmProvider.anthropic,
                          child: Text('Anthropic (Claude)'),
                        ),
                        DropdownMenuItem(
                          value: LlmProvider.openAiCompatible,
                          child: Text('OpenAI Compatible'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Base URL field
              TextField(
                controller: _baseUrlController,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  labelText: 'API Base URL',
                  hintText: _defaultBaseUrl,
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.outline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.outline),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // API Key field
              TextField(
                controller: _apiKeyController,
                obscureText: _obscureApiKey,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  labelText: 'API Key',
                  hintText: 'Masukkan API key kamu',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.outline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.outline),
                  ),
                  suffixIcon: GestureDetector(
                    onTap: () =>
                        setState(() => _obscureApiKey = !_obscureApiKey),
                    child: Icon(
                      _obscureApiKey
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.outline,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Model field
              TextField(
                controller: _modelController,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  labelText: 'Model',
                  hintText: _defaultModel,
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.outline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(color: AppColors.outline),
                  ),
                ),
              ),
              if (state.error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.errorContainer,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    state.error!,
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.error),
                  ),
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
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: AppColors.onPrimary,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Simpan & Mulai',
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
      ),
    );
  }
}
