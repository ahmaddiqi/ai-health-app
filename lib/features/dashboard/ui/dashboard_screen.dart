import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ai_health_app/core/constants/app_constants.dart';
import 'package:ai_health_app/core/providers/llm_providers.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';
import 'package:ai_health_app/data/models/daily_summary.dart';
import 'package:ai_health_app/features/dashboard/logic/dashboard_notifier.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dashboardProvider.notifier).loadToday();
    });
  }

  void _shareSummary(DailySummary summary) {
    final text = '''
GulaSmart — Ringkasan Harian
Tanggal: ${DateFormat('dd MMMM yyyy', 'id').format(summary.date)}
Kalori: ${summary.totalKaloriKkal.toStringAsFixed(0)} kkal
Gula: ${summary.totalGulaGram.toStringAsFixed(1)}g / ${summary.batasGulaGram.toStringAsFixed(1)}g
Status: ${summary.isOverLimit ? "⚠️ Melebihi batas" : "✅ Dalam batas"}
''';
    Share.share(text, subject: 'Ringkasan GulaSmart');
  }

  Color _sugarColor(double percentage) {
    if (percentage >= 1.0) return AppColors.statusDanger;
    if (percentage >= 0.8) return AppColors.statusCaution;
    return AppColors.statusHealthy;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(llmConfigProvider, (_, next) {
      next.whenData((config) {
        if (config == null) context.go(AppConstants.routeOnboarding);
      });
    });

    final state = ref.watch(dashboardProvider);

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: state.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : state.error != null
                ? _buildError(state.error!)
                : _buildContent(state.summary),
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.containerPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Terjadi kesalahan',
              style: AppTextStyles.h2.copyWith(color: AppColors.error),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              error,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            GestureDetector(
              onTap: () => ref.read(dashboardProvider.notifier).loadToday(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  'Coba Lagi',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.onPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(DailySummary? summary) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(dashboardProvider.notifier).loadToday(),
      child: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.containerPadding,
          vertical: AppSpacing.lg,
        ),
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GulaSmart',
                    style: AppTextStyles.h1.copyWith(color: AppColors.primary),
                  ),
                  Text(
                    DateFormat('EEEE, dd MMMM yyyy', 'id')
                        .format(DateTime.now()),
                    style: AppTextStyles.labelMedium,
                  ),
                ],
              ),
              if (summary != null)
                GestureDetector(
                  onTap: () => _shareSummary(summary),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      boxShadow: [AppColors.cardShadow],
                    ),
                    child: const Icon(
                      Icons.share_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (summary == null)
            _buildEmptyState()
          else ...[
            // Sugar card
            _buildSugarCard(summary),
            const SizedBox(height: AppSpacing.md),
            // Kalori card
            _buildKaloriCard(summary),
            const SizedBox(height: AppSpacing.md),
            // Face analysis shortcut
            _buildShortcutCard(
              title: 'Analisis Wajah',
              subtitle: summary.faceAnalysisRisiko != null
                  ? 'Risiko: ${summary.faceAnalysisRisiko}'
                  : 'Belum ada analisis hari ini',
              icon: Icons.face_outlined,
              onTap: () => context.go(AppConstants.routeFaceAnalysis),
            ),
            const SizedBox(height: AppSpacing.md),
            // Food tracker shortcut
            _buildShortcutCard(
              title: 'Catat Makanan',
              subtitle: summary.foodLogCount > 0
                  ? '${summary.foodLogCount} makanan dicatat hari ini'
                  : 'Belum ada catatan hari ini',
              icon: Icons.restaurant_outlined,
              onTap: () => context.go(AppConstants.routeFoodTracker),
            ),
            const SizedBox(height: AppSpacing.md),
            // History shortcut
            GestureDetector(
              onTap: () => context.go(AppConstants.routeHistory),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Lihat Riwayat',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.primary),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.chevron_right,
                      color: AppColors.outline,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [AppColors.cardShadow],
      ),
      child: Column(
        children: [
          const Icon(
            Icons.info_outline,
            color: AppColors.outline,
            size: 40,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Belum ada data hari ini',
            style: AppTextStyles.bodyLarge
                .copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Mulai catat makananmu untuk melihat ringkasan',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSugarCard(DailySummary summary) {
    final percentage = summary.gulaPercentage;
    final barColor = _sugarColor(percentage);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [AppColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.water_drop_outlined,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text('Gula Hari Ini', style: AppTextStyles.labelMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${summary.totalGulaGram.toStringAsFixed(1)}g',
                style: AppTextStyles.h2.copyWith(color: barColor),
              ),
              Text(
                '/ ${summary.batasGulaGram.toStringAsFixed(1)}g',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: AppColors.surfaceContainer,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
              minHeight: 8,
            ),
          ),
          if (summary.isOverLimit) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Batas harian terlampaui!',
              style: AppTextStyles.labelSmall
                  .copyWith(color: AppColors.statusDanger),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKaloriCard(DailySummary summary) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [AppColors.cardShadow],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_fire_department_outlined,
            color: AppColors.secondary,
            size: 22,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            'Kalori Hari Ini: ',
            style: AppTextStyles.bodyMedium,
          ),
          Text(
            '${summary.totalKaloriKkal.toStringAsFixed(0)} kkal',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [AppColors.cardShadow],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyLarge),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.labelMedium,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.outline,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
