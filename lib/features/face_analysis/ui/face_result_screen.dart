import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_health_app/core/constants/app_constants.dart';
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
      crossAxisAlignment: CrossAxisAlignment.start,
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
    final riskColor = _riskColor(result.risiko);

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
                const SizedBox(height: AppSpacing.xs),

                // Risk badge header
                _RiskBannerCard(risiko: result.risiko, riskColor: riskColor),

                const SizedBox(height: AppSpacing.lg),

                // Indicator grid
                if (result.indikator.isNotEmpty) ...[
                  Text(
                    'INDIKATOR',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.onSurfaceVariant,
                      letterSpacing: 0.05 * 12,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _IndicatorGrid(indikator: result.indikator),
                  const SizedBox(height: AppSpacing.lg),
                ],

                // Analisis section
                Text(
                  'ANALISIS',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 0.05 * 12,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _InsightCard(
                  text: result.alasanSingkat,
                  riskColor: riskColor,
                  isPerluKonsultasi:
                      result.risiko == RisikoLevel.perluKonsultasi,
                ),

                const SizedBox(height: AppSpacing.lg),

                // Rekomendasi section
                Text(
                  'REKOMENDASI',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 0.05 * 12,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _SaranCard(saran: result.saran),

                const SizedBox(height: AppSpacing.lg),

                // Puskesmas button — only for perlu konsultasi
                if (result.risiko == RisikoLevel.perluKonsultasi) ...[
                  _PuskesmasButton(context: context),
                  const SizedBox(height: AppSpacing.lg),
                ],

                // Disclaimer
                const _DisclaimerWidget(),
                const SizedBox(height: AppSpacing.lg),

                // Primary CTA: Selesai → dashboard
                GestureDetector(
                  onTap: () => context.go(AppConstants.routeDashboard),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      boxShadow: [AppColors.cardShadow],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.home_rounded,
                          color: AppColors.onPrimary,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Selesai',
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: AppColors.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Secondary CTA: Analisis Lagi → face analysis
                GestureDetector(
                  onTap: () => context.go(AppConstants.routeFaceAnalysis),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.secondary, width: 1.5),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.secondary,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Analisis Lagi',
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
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
          Text('Hasil Analisis Wajah', style: AppTextStyles.h1),
        ],
      ),
    );
  }

  Color _riskColor(RisikoLevel risiko) => switch (risiko) {
        RisikoLevel.sehat => AppColors.statusHealthy,
        RisikoLevel.indikasiAwal => AppColors.statusCaution,
        RisikoLevel.perluKonsultasi => AppColors.statusDanger,
      };
}

// Full-width risk banner card
class _RiskBannerCard extends StatelessWidget {
  final RisikoLevel risiko;
  final Color riskColor;
  const _RiskBannerCard({required this.risiko, required this.riskColor});

  String get _label => switch (risiko) {
        RisikoLevel.sehat => 'Sehat',
        RisikoLevel.indikasiAwal => 'Indikasi Awal',
        RisikoLevel.perluKonsultasi => 'Perlu Konsultasi',
      };

  String get _description => switch (risiko) {
        RisikoLevel.sehat =>
          'Semua parameter dalam kondisi baik. Pertahankan gaya hidup sehat Anda.',
        RisikoLevel.indikasiAwal =>
          'Beberapa parameter menunjukkan tanda yang perlu diperhatikan.',
        RisikoLevel.perluKonsultasi =>
          'Beberapa parameter menunjukkan tingkat keparahan yang memerlukan perhatian medis.',
      };

  IconData get _icon => switch (risiko) {
        RisikoLevel.sehat => Icons.check_circle_rounded,
        RisikoLevel.indikasiAwal => Icons.warning_amber_rounded,
        RisikoLevel.perluKonsultasi => Icons.warning_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: riskColor.withAlpha(38),
        border: Border.all(color: riskColor, width: 1),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.surface.withAlpha(128),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _icon,
              color: riskColor,
              size: 32,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            _label,
            style: AppTextStyles.display.copyWith(color: riskColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _description,
            style: AppTextStyles.bodyMedium.copyWith(
              color: riskColor.withAlpha(204),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// 2x2 grid of indicator cards
class _IndicatorGrid extends StatelessWidget {
  final Map<String, String> indikator;
  const _IndicatorGrid({required this.indikator});

  static const _iconMap = <String, IconData>{
    'jerawat': Icons.face_retouching_natural,
    'acne': Icons.face_retouching_natural,
    'bibir': Icons.water_drop_rounded,
    'kulit': Icons.opacity_rounded,
    'dark': Icons.visibility_rounded,
    'lingkaran': Icons.visibility_rounded,
    'mata': Icons.visibility_rounded,
    'kerutan': Icons.face_rounded,
    'pigmen': Icons.blur_circular_rounded,
    'pori': Icons.grain_rounded,
  };

  IconData _iconFor(String name) {
    final lower = name.toLowerCase();
    for (final entry in _iconMap.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return Icons.health_and_safety_rounded;
  }

  Color _badgeBg(String severity) => switch (severity.toLowerCase().trim()) {
        'tidak ada' => AppColors.surfaceContainer,
        'ringan' => AppColors.primaryContainer,
        'sedang' => AppColors.tertiaryContainer,
        'berat' => AppColors.errorContainer,
        _ => AppColors.surfaceContainer,
      };

  Color _badgeFg(String severity) => switch (severity.toLowerCase().trim()) {
        'tidak ada' => AppColors.onSurfaceVariant,
        'ringan' => AppColors.onSurface,
        'sedang' => AppColors.onSurface,
        'berat' => AppColors.error,
        _ => AppColors.onSurfaceVariant,
      };

  Color _iconColor(String severity) => switch (severity.toLowerCase().trim()) {
        'tidak ada' => AppColors.outline,
        'ringan' => AppColors.primary,
        'sedang' => AppColors.tertiary,
        'berat' => AppColors.error,
        _ => AppColors.outline,
      };

  @override
  Widget build(BuildContext context) {
    final entries = indikator.entries.toList();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 1.3,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final name = entry.key;
        final severity = entry.value;
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.surfaceContainerLow),
            boxShadow: [AppColors.cardShadow],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                _iconFor(name),
                color: _iconColor(severity),
                size: 24,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.outline,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _badgeBg(severity),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      severity,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: _badgeFg(severity),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// AI insight card
class _InsightCard extends StatelessWidget {
  final String text;
  final Color riskColor;
  final bool isPerluKonsultasi;
  const _InsightCard({
    required this.text,
    required this.riskColor,
    required this.isPerluKonsultasi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: riskColor.withAlpha(20),
        border: Border.all(color: riskColor.withAlpha(51)),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            color: riskColor,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'INSIGHT AI',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: riskColor,
                    letterSpacing: 0.05 * 11,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  text,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Rekomendasi/Saran card
class _SaranCard extends StatelessWidget {
  final List<String> saran;
  const _SaranCard({required this.saran});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.surfaceContainerLow),
        boxShadow: [AppColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rekomendasi Tindakan',
            style: AppTextStyles.h2,
          ),
          const SizedBox(height: AppSpacing.md),
          ...saran.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(26),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: AppColors.primary,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                  Expanded(
                    child: Text(
                      s,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Puskesmas button
class _PuskesmasButton extends StatelessWidget {
  final BuildContext context;
  const _PuskesmasButton({required this.context});

  @override
  Widget build(BuildContext outerContext) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(outerContext).showSnackBar(
          const SnackBar(
            content: Text(
              'Fitur ini memerlukan aplikasi Maps.',
            ),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: [AppColors.cardShadow],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.local_hospital_rounded,
              color: AppColors.onPrimary,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Cari Puskesmas Terdekat',
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.onPrimary,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.02 * 12,
              ),
            ),
          ],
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
