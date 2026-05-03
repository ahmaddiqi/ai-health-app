import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ai_health_app/core/providers/storage_providers.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';
import 'package:ai_health_app/data/models/daily_summary.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  List<DailySummary>? _summaries;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final storage = ref.read(storageServiceProvider);
      final today = DateTime.now();
      final weekStart = today.subtract(const Duration(days: 6));
      final summaries = await storage.getWeeklySummary(weekStart);
      if (mounted) {
        setState(() {
          _summaries = summaries;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  Color _statusColor(DailySummary s) {
    if (s.isOverLimit) return AppColors.statusDanger;
    if (s.gulaPercentage >= 0.8) return AppColors.statusCaution;
    return AppColors.statusHealthy;
  }

  String _statusLabel(DailySummary s) {
    if (s.isOverLimit) return 'Lewat Batas';
    if (s.gulaPercentage >= 0.8) return 'Hati-hati';
    return 'Sehat';
  }

  static const List<String> _dayLabels = [
    'Min',
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
  ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            // Custom top bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.containerPadding,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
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
                  Text('Riwayat', style: AppTextStyles.h1),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    )
                  : _error != null
                      ? _buildError()
                      : _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Text(
        'Gagal memuat data: $_error',
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
      ),
    );
  }

  Widget _buildContent() {
    final summaries = _summaries ?? [];
    if (summaries.isEmpty) {
      return Center(
        child: Text(
          'Belum ada riwayat minggu ini',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
        ),
      );
    }

    // Determine Y-axis max: use the highest batasGula + 10
    final maxBatas = summaries.map((s) => s.batasGulaGram).reduce((a, b) => a > b ? a : b);
    final yMax = maxBatas + 10;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.containerPadding,
        vertical: AppSpacing.sm,
      ),
      children: [
        // Weekly chart card
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [AppColors.cardShadow],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Gula 7 Hari Terakhir', style: AppTextStyles.h2),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 180,
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: yMax,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 36,
                          getTitlesWidget: (value, meta) => Text(
                            '${value.toInt()}g',
                            style: AppTextStyles.labelSmall,
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final idx = value.toInt();
                            if (idx < 0 || idx >= summaries.length) {
                              return const SizedBox.shrink();
                            }
                            final dayIdx = summaries[idx].date.weekday % 7;
                            return Text(
                              _dayLabels[dayIdx],
                              style: AppTextStyles.labelSmall,
                            );
                          },
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(
                          summaries.length,
                          (i) => FlSpot(i.toDouble(), summaries[i].totalGulaGram),
                        ),
                        isCurved: true,
                        color: AppColors.primary,
                        barWidth: 2,
                        dotData: FlDotData(
                          getDotPainter: (spot, _, __, idx) => FlDotCirclePainter(
                            radius: 4,
                            color: _statusColor(summaries[idx]),
                            strokeWidth: 2,
                            strokeColor: AppColors.surface,
                          ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.primary.withValues(alpha: 0.08),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // Daily list header
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [AppColors.cardShadow],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Daftar Harian', style: AppTextStyles.h2),
              const SizedBox(height: AppSpacing.sm),
              ...List.generate(summaries.length, (i) {
                final isLast = i == summaries.length - 1;
                return Column(
                  children: [
                    _buildDayRow(summaries[i]),
                    if (!isLast)
                      Container(
                        height: 1,
                        color: AppColors.outlineVariant,
                        margin: const EdgeInsets.symmetric(vertical: 2),
                      ),
                  ],
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }

  Widget _buildDayRow(DailySummary s) {
    final color = _statusColor(s);
    final label = _statusLabel(s);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEE, dd MMM', 'id').format(s.date),
                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${s.totalGulaGram.toStringAsFixed(1)}g gula',
                      style: AppTextStyles.labelMedium.copyWith(color: color),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '•',
                      style: AppTextStyles.labelMedium.copyWith(color: AppColors.outline),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${s.totalKaloriKkal.toStringAsFixed(0)} kkal',
                      style: AppTextStyles.labelMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Status chip
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
