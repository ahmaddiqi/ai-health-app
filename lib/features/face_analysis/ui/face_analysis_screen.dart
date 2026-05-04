import 'dart:typed_data';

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

  /// When non-null, we are in the "confirm photo" step.
  Uint8List? _pendingImage;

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
    if (xFile != null) {
      final bytes = await xFile.readAsBytes();
      if (mounted) setState(() => _pendingImage = bytes);
    }
  }

  void _confirmAndAnalyze() {
    if (_pendingImage == null) return;
    ref.read(faceAnalysisProvider.notifier).analyze(_pendingImage!);
    setState(() => _pendingImage = null);
  }

  void _retakePhoto() {
    setState(() => _pendingImage = null);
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
                _TopBar(
                  onBack: () => context.pop(),
                  title: _pendingImage != null ? 'Konfirmasi Foto' : 'Analisis Wajah',
                ),
                Expanded(
                  child: _pendingImage != null
                      ? _PreviewPane(
                          imageBytes: _pendingImage!,
                          onConfirm: _confirmAndAnalyze,
                          onRetake: _retakePhoto,
                        )
                      : _PickPane(
                          state: state,
                          onCamera: () => _pickImage(ImageSource.camera),
                          onGallery: () => _pickImage(ImageSource.gallery),
                          onReset: () =>
                              ref.read(faceAnalysisProvider.notifier).reset(),
                          isLoading: isLoading,
                        ),
                ),
              ],
            ),

            // Loading overlay — shown while LLM is running
            if (isLoading)
              Positioned.fill(
                child: ColoredBox(
                  color: AppColors.primaryContainer.withAlpha(230),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          boxShadow: [AppColors.cardShadow],
                        ),
                        child: const _PulsingCameraIcon(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Menganalisis wajah…',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Mohon tunggu sebentar',
                        style: AppTextStyles.labelMedium,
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

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final VoidCallback onBack;
  final String title;
  const _TopBar({required this.onBack, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.containerPadding,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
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
          Text(title, style: AppTextStyles.h1),
        ],
      ),
    );
  }
}

// ── Pick pane (initial state — choose source) ─────────────────────────────────

class _PickPane extends StatelessWidget {
  final FaceAnalysisState state;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onReset;
  final bool isLoading;

  const _PickPane({
    required this.state,
    required this.onCamera,
    required this.onGallery,
    required this.onReset,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Illustration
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
                    Icons.face_outlined,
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
                    'Ambil foto selfie dengan cahaya yang cukup\nuntuk hasil terbaik',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Tips row
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _TipChip(icon: Icons.wb_sunny_outlined, label: 'Cahaya baik'),
                      const SizedBox(width: AppSpacing.sm),
                      _TipChip(icon: Icons.face_retouching_natural, label: 'Wajah jelas'),
                    ],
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
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.statusDanger,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (state as FaceAnalysisError).message,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.statusDanger,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        GestureDetector(
                          onTap: onReset,
                          child: Text(
                            'Tutup',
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
              // Camera — primary pill
              _PillButton(
                label: 'Buka Kamera',
                icon: Icons.camera_alt_rounded,
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.onSecondary,
                onTap: isLoading ? null : onCamera,
              ),
              const SizedBox(height: AppSpacing.md),
              // Gallery — outlined pill
              _PillButton(
                label: 'Pilih dari Galeri',
                icon: Icons.photo_library_rounded,
                backgroundColor: Colors.transparent,
                foregroundColor:
                    isLoading ? AppColors.secondary.withAlpha(128) : AppColors.secondary,
                borderColor:
                    isLoading ? AppColors.secondary.withAlpha(128) : AppColors.secondary,
                onTap: isLoading ? null : onGallery,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Preview pane (confirm / retake) ──────────────────────────────────────────

class _PreviewPane extends StatelessWidget {
  final Uint8List imageBytes;
  final VoidCallback onConfirm;
  final VoidCallback onRetake;

  const _PreviewPane({
    required this.imageBytes,
    required this.onConfirm,
    required this.onRetake,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Photo preview
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.containerPadding,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(
                    imageBytes,
                    fit: BoxFit.cover,
                  ),
                  // Subtle dark gradient at the bottom for readability
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 80,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withAlpha(100),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  // "Foto ini akan dianalisis" label
                  Positioned(
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    bottom: AppSpacing.md,
                    child: Text(
                      'Foto ini akan dikirim untuk dianalisis AI',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // CTA buttons
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.containerPadding,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            children: [
              // Confirm — primary
              _PillButton(
                label: 'Gunakan Foto Ini',
                icon: Icons.check_rounded,
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.onSecondary,
                onTap: onConfirm,
              ),
              const SizedBox(height: AppSpacing.md),
              // Retake — outlined
              _PillButton(
                label: 'Ambil Ulang',
                icon: Icons.refresh_rounded,
                backgroundColor: Colors.transparent,
                foregroundColor: AppColors.secondary,
                borderColor: AppColors.secondary,
                onTap: onRetake,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Reusable atoms ────────────────────────────────────────────────────────────

class _PillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  const _PillButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: borderColor != null
              ? Border.all(color: borderColor!, width: 1.5)
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: foregroundColor, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Text(
              label,
              style: AppTextStyles.bodyLarge.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _TipChip({required this.icon, required this.label});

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
          Icon(icon, color: AppColors.secondary, size: 14),
          const SizedBox(width: AppSpacing.xs),
          Text(label, style: AppTextStyles.labelSmall),
        ],
      ),
    );
  }
}

class _PulsingCameraIcon extends StatefulWidget {
  const _PulsingCameraIcon();

  @override
  State<_PulsingCameraIcon> createState() => _PulsingCameraIconState();
}

class _PulsingCameraIconState extends State<_PulsingCameraIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: const Icon(
        Icons.face_retouching_natural,
        color: AppColors.secondary,
        size: 40,
      ),
    );
  }
}
