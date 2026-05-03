import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:ai_health_app/core/constants/app_constants.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';
import 'package:ai_health_app/features/food_tracker/logic/food_tracker_notifier.dart';

class FoodTrackerScreen extends ConsumerStatefulWidget {
  const FoodTrackerScreen({super.key});

  @override
  ConsumerState<FoodTrackerScreen> createState() => _FoodTrackerScreenState();
}

class _FoodTrackerScreenState extends ConsumerState<FoodTrackerScreen> {
  Uint8List? _previewBytes;

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: source,
      imageQuality: source == ImageSource.camera ? 90 : null,
    );
    if (xFile != null && mounted) {
      final bytes = await xFile.readAsBytes();
      setState(() => _previewBytes = bytes);
      if (mounted) {
        ref.read(foodTrackerProvider.notifier).analyzeFood(bytes);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(foodTrackerProvider);

    ref.listen<FoodTrackerState>(foodTrackerProvider, (_, next) {
      if (next is FoodTrackerSuccess) {
        context.go(AppConstants.routeFoodResult, extra: next.entry.id);
      }
    });

    final isLoading = state is FoodTrackerLoading;
    final isError = state is FoodTrackerError;
    final String? errorMessage =
        state is FoodTrackerError ? state.message : null;

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.containerPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.md),
                  // Top bar
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: AppColors.onSurface,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text('Food Tracker', style: AppTextStyles.h1),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Hero area
                  Expanded(
                    child: Column(
                      children: [
                        // Hero card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xl,
                            horizontal: AppSpacing.lg,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          child: _previewBytes != null
                              ? ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.lg),
                                  child: Image.memory(
                                    _previewBytes!,
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.restaurant,
                                      size: 64,
                                      color: AppColors.secondary,
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      'Foto makananmu',
                                      style: AppTextStyles.h2,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(
                                      'AI akan menganalisis kandungan kalori dan gula',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                        ),
                        // Error state
                        if (isError) ...[
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.statusDanger),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              color: AppColors.errorContainer,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  errorMessage ?? '',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.statusDanger,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                GestureDetector(
                                  onTap: () {
                                    setState(() => _previewBytes = null);
                                    ref
                                        .read(foodTrackerProvider.notifier)
                                        .reset();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.lg,
                                      vertical: AppSpacing.sm,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.pill),
                                    ),
                                    child: Text(
                                      'Coba lagi',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.onPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const Spacer(),
                        // Action buttons
                        GestureDetector(
                          onTap: isLoading
                              ? null
                              : () => _pickImage(ImageSource.camera),
                          child: Container(
                            width: double.infinity,
                            height: 52,
                            decoration: BoxDecoration(
                              color: isLoading
                                  ? AppColors.secondary.withValues(alpha: 0.6)
                                  : AppColors.secondary,
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.camera_alt_outlined,
                                  color: AppColors.onSecondary,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'Kamera',
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    color: AppColors.onSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        GestureDetector(
                          onTap: isLoading
                              ? null
                              : () => _pickImage(ImageSource.gallery),
                          child: Container(
                            width: double.infinity,
                            height: 52,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isLoading
                                    ? AppColors.secondary.withValues(alpha: 0.4)
                                    : AppColors.secondary,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.photo_library_outlined,
                                  color: isLoading
                                      ? AppColors.secondary.withValues(alpha: 0.4)
                                      : AppColors.secondary,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'Galeri',
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    color: isLoading
                                        ? AppColors.secondary
                                            .withValues(alpha: 0.4)
                                        : AppColors.secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Loading overlay
            if (isLoading)
              Positioned.fill(
                child: ColoredBox(
                  color: AppColors.background.withValues(alpha: 0.85),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Menganalisis makanan...',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
