import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ai_health_app/core/constants/app_constants.dart';
import 'package:ai_health_app/core/providers/llm_providers.dart';
import 'package:ai_health_app/core/providers/storage_providers.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';
import 'package:ai_health_app/data/models/daily_summary.dart';
import 'package:ai_health_app/data/models/user_profile.dart';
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
    Share.share(
      'GulaSmart — ${DateFormat('dd MMM yyyy').format(summary.date)}\n'
      'Gula: ${summary.totalGulaGram.toStringAsFixed(1)}g / ${summary.batasGulaGram.toStringAsFixed(0)}g\n'
      'Kalori: ${summary.totalKaloriKkal.toStringAsFixed(0)} kkal\n'
      '${summary.isOverLimit ? "⚠️ Melebihi batas harian" : "✅ Dalam batas"}',
    );
  }

  Color _progressColor(double pct) {
    if (pct > 1.0) return AppColors.statusDanger;
    if (pct > 0.8) return AppColors.statusCaution;
    return AppColors.statusHealthy;
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    return 'Selamat sore';
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(llmConfigProvider, (_, next) {
      next.whenData((config) {
        if (config == null && context.mounted) {
          context.go(AppConstants.routeOnboarding);
        }
      });
    });

    final state = ref.watch(dashboardProvider);

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: state.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    )
                  : state.error != null
                      ? _buildError(state.error!)
                      : _buildContent(state.summary),
            ),
            _buildBottomNav(context, activeIndex: 0),
          ],
        ),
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
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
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
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onPrimary),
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
      child: FutureBuilder<UserProfile?>(
        future: ref.read(storageServiceProvider).getUserProfile(),
        builder: (context, profileSnap) {
          final nama = profileSnap.data?.nama ?? 'Pengguna';
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.containerPadding,
              AppSpacing.lg,
              AppSpacing.containerPadding,
              AppSpacing.md,
            ),
            children: [
              // Header
              _buildHeader(nama, summary),
              const SizedBox(height: AppSpacing.lg),
              if (summary == null)
                _buildEmptyState()
              else ...[
                _buildSugarCard(summary),
                const SizedBox(height: AppSpacing.md),
                _buildKaloriCard(summary),
                const SizedBox(height: AppSpacing.md),
                _buildQuickActions(context),
                const SizedBox(height: AppSpacing.md),
                _buildShareButton(summary),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(String nama, DailySummary? summary) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_greeting()} 👋',
              style: AppTextStyles.h1.copyWith(color: AppColors.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              nama,
              style: AppTextStyles.h2.copyWith(color: AppColors.primary),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('EEEE, dd MMMM yyyy', 'id').format(DateTime.now()),
              style: AppTextStyles.labelMedium,
            ),
          ],
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.notifications_outlined,
            color: AppColors.primary,
            size: 22,
          ),
        ),
      ],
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
          const Icon(Icons.info_outline, color: AppColors.outline, size: 40),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Belum ada data hari ini',
            style: AppTextStyles.bodyLarge.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Mulai catat makananmu untuk melihat ringkasan',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSugarCard(DailySummary summary) {
    final pct = summary.totalGulaGram / summary.batasGulaGram;
    final barColor = _progressColor(pct);
    final clampedPct = pct.clamp(0.0, 1.0);
    final isApproaching = pct >= 0.8 && !summary.isOverLimit;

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
              const Icon(Icons.water_drop_outlined, color: AppColors.primary, size: 18),
              const SizedBox(width: AppSpacing.xs),
              Text('Gula Hari Ini', style: AppTextStyles.labelMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${summary.totalGulaGram.toStringAsFixed(1)}g',
                style: AppTextStyles.display.copyWith(color: barColor),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '/ ${summary.batasGulaGram.toStringAsFixed(0)}g',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Custom progress bar — no Material LinearProgressIndicator
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xs),
            child: Container(
              height: 8,
              color: AppColors.surfaceContainer,
              child: FractionallySizedBox(
                widthFactor: clampedPct,
                alignment: Alignment.centerLeft,
                child: ColoredBox(color: barColor),
              ),
            ),
          ),
          if (isApproaching) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.statusCaution.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                  color: AppColors.statusCaution.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.statusCaution, size: 16),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Batas gula harianmu hampir terlampaui!',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.statusCaution),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (summary.isOverLimit) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.statusDanger.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                  color: AppColors.statusDanger.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.statusDanger, size: 16),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Batas harian terlampaui!',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.statusDanger),
                    ),
                  ),
                ],
              ),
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
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.secondaryContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(Icons.local_fire_department_outlined, color: AppColors.secondary, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kalori Hari Ini', style: AppTextStyles.labelMedium),
              const SizedBox(height: 2),
              Text(
                '${summary.totalKaloriKkal.toStringAsFixed(0)} kkal',
                style: AppTextStyles.h2.copyWith(color: AppColors.secondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                title: 'Analisis Wajah',
                subtitle: 'Scan indikator kesehatan',
                iconBgColor: AppColors.secondaryContainer.withValues(alpha: 0.5),
                iconColor: AppColors.secondary,
                icon: Icons.face_outlined,
                onTap: () => context.go(AppConstants.routeFaceAnalysis),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _buildActionCard(
                title: 'Food Tracker',
                subtitle: 'Catat asupan makanan',
                iconBgColor: AppColors.primaryContainer.withValues(alpha: 0.5),
                iconColor: AppColors.primary,
                icon: Icons.restaurant_outlined,
                onTap: () => context.go(AppConstants.routeFoodTracker),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required Color iconBgColor,
    required Color iconColor,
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppTextStyles.h2),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_forward, color: AppColors.primary, size: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareButton(DailySummary summary) {
    return GestureDetector(
      onTap: () => _shareSummary(summary),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.primary, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.share_outlined, color: AppColors.primary, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Bagikan Ringkasan',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, {required int activeIndex}) {
    final items = [
      _NavItem(icon: Icons.grid_view_rounded, label: 'Home'),
      _NavItem(icon: Icons.history_rounded, label: 'History'),
      _NavItem(icon: Icons.person_rounded, label: 'Profil'),
    ];
    final routes = [
      AppConstants.routeDashboard,
      AppConstants.routeHistory,
      AppConstants.routeProfile,
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.pill)),
        boxShadow: [
          BoxShadow(
            color: const Color(0x0D0D9484),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final isActive = i == activeIndex;
              return GestureDetector(
                onTap: () {
                  if (i != activeIndex) {
                    context.go(routes[i]);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: isActive
                      ? BoxDecoration(
                          color: AppColors.primaryContainer.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        )
                      : null,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[i].icon,
                        color: isActive ? AppColors.primary : AppColors.onSurfaceVariant,
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        items[i].label,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: isActive ? AppColors.primary : AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
