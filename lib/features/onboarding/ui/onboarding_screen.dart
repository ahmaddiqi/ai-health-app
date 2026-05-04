import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_health_app/core/constants/app_constants.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';
import 'package:ai_health_app/data/models/llm_config.dart';
import 'package:ai_health_app/features/onboarding/logic/onboarding_notifier.dart';

enum ProviderPreset {
  anthropic,
  openAi,
  deepSeek,
  gemini,
  openRouter,
  custom,
}

class _PresetData {
  final String displayName;
  final String defaultBaseUrl;
  final String defaultModel;
  final LlmProvider providerType;

  const _PresetData({
    required this.displayName,
    required this.defaultBaseUrl,
    required this.defaultModel,
    required this.providerType,
  });
}

const _presets = {
  ProviderPreset.anthropic: _PresetData(
    displayName: 'Anthropic (Claude)',
    defaultBaseUrl: 'https://api.anthropic.com',
    defaultModel: 'claude-haiku-4-5-20251001',
    providerType: LlmProvider.anthropic,
  ),
  ProviderPreset.openAi: _PresetData(
    displayName: 'OpenAI',
    defaultBaseUrl: 'https://api.openai.com/v1',
    defaultModel: 'gpt-4o-mini',
    providerType: LlmProvider.openAiCompatible,
  ),
  ProviderPreset.deepSeek: _PresetData(
    displayName: 'DeepSeek',
    defaultBaseUrl: 'https://api.deepseek.com/v1',
    defaultModel: 'deepseek-chat',
    providerType: LlmProvider.openAiCompatible,
  ),
  ProviderPreset.gemini: _PresetData(
    displayName: 'Google Gemini',
    defaultBaseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
    defaultModel: 'gemini-2.0-flash',
    providerType: LlmProvider.openAiCompatible,
  ),
  ProviderPreset.openRouter: _PresetData(
    displayName: 'OpenRouter',
    defaultBaseUrl: 'https://openrouter.ai/api/v1',
    defaultModel: 'qwen/qwen3.6-flash',
    providerType: LlmProvider.openAiCompatible,
  ),
  ProviderPreset.custom: _PresetData(
    displayName: 'Custom',
    defaultBaseUrl: '',
    defaultModel: '',
    providerType: LlmProvider.openAiCompatible,
  ),
};

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _apiKeyController = TextEditingController();
  final _baseUrlController = TextEditingController();
  final _modelController = TextEditingController();
  ProviderPreset _selectedPreset = ProviderPreset.anthropic;
  bool _obscureApiKey = true;
  bool _isDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    final preset = _presets[ProviderPreset.anthropic]!;
    _baseUrlController.text = preset.defaultBaseUrl;
    _modelController.text = preset.defaultModel;
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  void _selectPreset(ProviderPreset preset) {
    final data = _presets[preset]!;
    setState(() {
      _selectedPreset = preset;
      _isDropdownOpen = false;
      _baseUrlController.text = data.defaultBaseUrl;
      _modelController.text = data.defaultModel;
    });
  }

  String get _apiKeyHint {
    final preset = _presets[_selectedPreset]!;
    return preset.providerType == LlmProvider.anthropic ? 'sk-ant-...' : 'sk-...';
  }

  void _save() {
    final preset = _presets[_selectedPreset]!;
    ref.read(onboardingProvider.notifier).saveConfig(
          provider: preset.providerType,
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
    final selectedPresetData = _presets[_selectedPreset]!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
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
                    // Provider dropdown
                    Text(
                      'Provider',
                      style: AppTextStyles.labelMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    GestureDetector(
                      onTap: () =>
                          setState(() => _isDropdownOpen = !_isDropdownOpen),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _isDropdownOpen
                                ? AppColors.primary
                                : AppColors.outlineVariant,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm + 4,
                        ),
                        child: Row(
                          children: [
                            Text(
                              selectedPresetData.displayName,
                              style: AppTextStyles.bodyMedium,
                            ),
                            const Spacer(),
                            Icon(
                              _isDropdownOpen
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_isDropdownOpen) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.outlineVariant),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          boxShadow: [AppColors.cardShadow],
                        ),
                        child: Column(
                          children: _presets.entries.map((entry) {
                            final isSelected = entry.key == _selectedPreset;
                            final isLast =
                                entry.key == _presets.keys.last;
                            return GestureDetector(
                              onTap: () => _selectPreset(entry.key),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.vertical(
                                    top: entry.key == _presets.keys.first
                                        ? const Radius.circular(AppRadius.sm)
                                        : Radius.zero,
                                    bottom: isLast
                                        ? const Radius.circular(AppRadius.sm)
                                        : Radius.zero,
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.sm + 2,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.value.displayName,
                                            style:
                                                AppTextStyles.bodyLarge.copyWith(
                                              color: isSelected
                                                  ? AppColors.onPrimary
                                                  : AppColors.onSurface,
                                            ),
                                          ),
                                          if (entry.value.defaultBaseUrl
                                              .isNotEmpty)
                                            Text(
                                              entry.value.defaultBaseUrl,
                                              style: AppTextStyles.labelMedium
                                                  .copyWith(
                                                color: isSelected
                                                    ? AppColors.onPrimary
                                                        .withValues(alpha: 0.8)
                                                    : AppColors.onSurfaceVariant,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (isSelected)
                                      Icon(
                                        Icons.check,
                                        size: 16,
                                        color: AppColors.onPrimary,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    // API Key field
                    Text('API Key', style: AppTextStyles.labelMedium),
                    const SizedBox(height: AppSpacing.xs),
                    _CustomInput(
                      controller: _apiKeyController,
                      hintText: _apiKeyHint,
                      obscureText: _obscureApiKey,
                      trailing: GestureDetector(
                        onTap: () =>
                            setState(() => _obscureApiKey = !_obscureApiKey),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm),
                          child: Icon(
                            _obscureApiKey
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.outline,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Base URL field
                    Text('Base URL (opsional)', style: AppTextStyles.labelMedium),
                    const SizedBox(height: AppSpacing.xs),
                    _CustomInput(
                      controller: _baseUrlController,
                      hintText: _selectedPreset == ProviderPreset.custom
                          ? 'https://your-api.com/v1'
                          : selectedPresetData.defaultBaseUrl,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Model field
                    Text('Model (opsional)', style: AppTextStyles.labelMedium),
                    const SizedBox(height: AppSpacing.xs),
                    _CustomInput(
                      controller: _modelController,
                      hintText: _selectedPreset == ProviderPreset.custom
                          ? 'model-name'
                          : selectedPresetData.defaultModel,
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

class _CustomInput extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final bool obscureText;
  final Widget? trailing;

  const _CustomInput({
    required this.controller,
    required this.hintText,
    this.obscureText = false,
    this.trailing,
  });

  @override
  State<_CustomInput> createState() => _CustomInputState();
}

class _CustomInputState extends State<_CustomInput> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: _focused ? AppColors.primary : AppColors.outlineVariant,
          width: _focused ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Focus(
              onFocusChange: (f) => setState(() => _focused = f),
              child: TextField(
                controller: widget.controller,
                obscureText: widget.obscureText,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.onSurface),
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.outline),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm + AppSpacing.xs,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ),
          if (widget.trailing != null) widget.trailing!,
        ],
      ),
    );
  }
}
