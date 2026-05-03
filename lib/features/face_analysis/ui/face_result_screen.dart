import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_health_app/core/providers/storage_providers.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';
import 'package:ai_health_app/data/models/face_analysis_result.dart';

class FaceResultScreen extends ConsumerWidget {
  final String resultId;
  const FaceResultScreen({super.key, required this.resultId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: FutureBuilder<FaceAnalysisResult?>(
          future: _loadResult(ref),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }
            final result = snapshot.data;
            if (result == null) {
              return _buildError(context);
            }
            return _buildContent(context, result);
          },
        ),
      ),
    );
  }

  Future<FaceAnalysisResult?> _loadResult(WidgetRef ref) async {
    final storage = ref.read(storageServiceProvider);
    final history = await storage.getFaceAnalysisHistory(limit: 100);
    try {
      return history.firstWhere((r) => r.id == resultId);
    } catch (_) {
      return null;
    }
  }

  Widget _buildError(BuildContext context) {
    return Column(
      children: [
        _buildTopBar(context),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.containerPadding),
          child: Text(
            'Hasil tidak ditemukan.',
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, FaceAnalysisResult result) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopBar(context),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.containerPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.md),
                _RiskBadge(risiko: result.risiko),
                const SizedBox(height: AppSpacing.lg),
                Text('Analisis', style: AppTextStyles.h2),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  result.alasanSingkat,
                  style: AppTextStyles.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Saran', style: AppTextStyles.h2),
                const SizedBox(height: AppSpacing.sm),
                ...result.saran.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(
                            top: 7,
                            right: AppSpacing.sm,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Text(s, style: AppTextStyles.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                ),
                if (result.indikator.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text('Indikator', style: AppTextStyles.h2),
                  const SizedBox(height: AppSpacing.sm),
                  ...result.indikator.entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Row(
                        children: [
                          Text(
                            '${entry.key}: ',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              entry.value,
                              style: AppTextStyles.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                const _DisclaimerWidget(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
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
          Text('Hasil Analisis', style: AppTextStyles.h1),
        ],
      ),
    );
  }
}

class _RiskBadge extends StatelessWidget {
  final RisikoLevel risiko;
  const _RiskBadge({required this.risiko});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (risiko) {
      RisikoLevel.sehat => ('Sehat', AppColors.statusHealthy),
      RisikoLevel.indikasiAwal => ('Indikasi Awal', AppColors.statusCaution),
      RisikoLevel.perluKonsultasi =>
        ('Perlu Konsultasi', AppColors.statusDanger),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: AppTextStyles.bodyMedium.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DisclaimerWidget extends StatelessWidget {
  const _DisclaimerWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('⚠️', style: TextStyle(fontSize: 16)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Hasil ini bersifat indikatif dan edukatif, bukan pengganti pemeriksaan dokter.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
