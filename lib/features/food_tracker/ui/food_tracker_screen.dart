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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(foodTrackerProvider.notifier).reset();
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: source,
      imageQuality: source == ImageSource.camera ? 90 : null,
    );
    if (xFile != null) {
      final bytes = await xFile.readAsBytes();
      if (mounted) setState(() => _previewBytes = bytes);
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
    final errorState = state is FoodTrackerError ? state : null;

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.containerPadding,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            boxShadow: [AppColors.cardShadow],
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: AppColors.onSurface,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text('Catat Makanan', style: AppTextStyles.h1),
                    ],
                  ),
                ),

                // Hero + actions area
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.containerPadding,
                    ),
                    child: Column(
                      children: [
                        // Preview / placeholder card
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: _previewBytes != null
                                ? Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.memory(
                                        _previewBytes!,
                                        fit: BoxFit.cover,
                                      ),
                                      if (isLoading)
                                        ColoredBox(
                                          color: AppColors.onSurface
                                              .withValues(alpha: 0.4),
                                        ),
                                    ],
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 88,
                                        height: 88,
                                        decoration: BoxDecoration(
                                          color: AppColors.secondary
                                              .withAlpha(26),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.restaurant_rounded,
                                          color: AppColors.secondary,
                                          size: 44,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      Text(
                                        'Foto Makananmu',
                                        style: AppTextStyles.h2,
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.lg,
                                        ),
                                        child: Text(
                                          'AI akan menghitung kalori & kandungan gula secara otomatis',
                                          style:
                                              AppTextStyles.bodyMedium.copyWith(
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          _NutrientChip(
                                            icon: Icons
                                                .local_fire_department_outlined,
                                            label: 'Kalori',
                                            color: AppColors.secondary,
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          _NutrientChip(
                                            icon: Icons.water_drop_outlined,
                                            label: 'Gula',
                                            color: AppColors.statusCaution,
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          _NutrientChip(
                                            icon: Icons.set_meal_outlined,
                                            label: 'Porsi',
                                            color: AppColors.primary,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                          ),
                        ),

                        // Error banner
                        if (errorState != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.errorContainer,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  errorState.message,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.statusDanger,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                GestureDetector(
                                  onTap: () {
                                    setState(() => _previewBytes = null);
                                    ref
                                        .read(foodTrackerProvider.notifier)
                                        .reset();
                                  },
                                  child: Text(
                                    'Coba lagi',
                                    style: AppTextStyles.labelMedium.copyWith(
                                      color: AppColors.statusDanger,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        // Action buttons
                        const SizedBox(height: AppSpacing.md),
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
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.camera_alt_rounded,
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
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.photo_library_rounded,
                                  color: isLoading
                                      ? AppColors.secondary
                                          .withValues(alpha: 0.4)
                                      : AppColors.secondary,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'Pilih dari Galeri',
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
                ),
              ],
            ),

            // Loading overlay
            if (isLoading)
              Positioned.fill(
                child: ColoredBox(
                  color: AppColors.secondaryContainer.withAlpha(220),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          boxShadow: [AppColors.cardShadow],
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.secondary,
                            strokeWidth: 3,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Menganalisis makanan...',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Ini mungkin butuh beberapa detik',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.onSurfaceVariant,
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

class _NutrientChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _NutrientChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
