import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ai_health_app/core/constants/app_constants.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';
import 'package:ai_health_app/features/face_analysis/logic/face_analysis_notifier.dart';

class FaceAnalysisScreen extends ConsumerStatefulWidget {
  const FaceAnalysisScreen({super.key});

  @override
  ConsumerState<FaceAnalysisScreen> createState() => _FaceAnalysisScreenState();
}

class _FaceAnalysisScreenState extends ConsumerState<FaceAnalysisScreen> {
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(faceAnalysisProvider.notifier).reset();
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final xFile = await _picker.pickImage(
      source: source,
      imageQuality: 90,
    );
    if (xFile != null && mounted) {
      final bytes = await xFile.readAsBytes();
      ref.read(faceAnalysisProvider.notifier).analyze(bytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<FaceAnalysisState>(faceAnalysisProvider, (_, next) {
      if (next is FaceAnalysisSuccess) {
        context.go(AppConstants.routeFaceResult, extra: next.result.id);
      }
    });

    final state = ref.watch(faceAnalysisProvider);
    final isLoading = state is FaceAnalysisLoading;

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
                            borderRadius:
                                BorderRadius.circular(AppRadius.pill),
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
                      Text('Analisis Wajah', style: AppTextStyles.h1),
                    ],
                  ),
                ),

                // Illustration area
                Expanded(
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.containerPadding,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withAlpha(26),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: AppColors.secondary,
                            size: 48,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Text(
                            'Ambil foto selfie dengan cahaya yang cukup untuk hasil terbaik',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Error banner
                if (state is FaceAnalysisError) ...[
                  const SizedBox(height: AppSpacing.md),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.containerPadding,
                    ),
                    child: Container(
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
                            state.message,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.statusDanger,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          GestureDetector(
                            onTap: () => ref
                                .read(faceAnalysisProvider.notifier)
                                .reset(),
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
                  ),
                ],

                // Action buttons
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.containerPadding,
                    vertical: AppSpacing.lg,
                  ),
                  child: Column(
                    children: [
                      // Camera button
                      GestureDetector(
                        onTap:
                            isLoading ? null : () => _pickImage(ImageSource.camera),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: isLoading
                                ? AppColors.secondary.withAlpha(128)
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
                      const SizedBox(height: AppSpacing.md),
                      // Gallery button
                      GestureDetector(
                        onTap: isLoading
                            ? null
                            : () => _pickImage(ImageSource.gallery),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isLoading
                                  ? AppColors.secondary.withAlpha(128)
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
                                    ? AppColors.secondary.withAlpha(128)
                                    : AppColors.secondary,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                'Pilih dari Galeri',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: isLoading
                                      ? AppColors.secondary.withAlpha(128)
                                      : AppColors.secondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Loading overlay
            if (isLoading)
              Positioned.fill(
                child: ClipRRect(
                  child: ColoredBox(
                    color: AppColors.primaryContainer.withAlpha(230),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Menganalisis wajah...',
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
