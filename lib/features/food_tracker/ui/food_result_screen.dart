import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ai_health_app/core/providers/storage_providers.dart';
import 'package:ai_health_app/core/theme/app_theme.dart';
import 'package:ai_health_app/data/models/food_log_entry.dart';
import 'package:ai_health_app/data/models/food_item.dart';

class FoodResultScreen extends ConsumerWidget {
  final String entryId;
  const FoodResultScreen({super.key, required this.entryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: _FoodResultBody(entryId: entryId),
      ),
    );
  }
}

class _FoodResultBody extends ConsumerStatefulWidget {
  final String entryId;
  const _FoodResultBody({required this.entryId});

  @override
  ConsumerState<_FoodResultBody> createState() => _FoodResultBodyState();
}

class _FoodResultBodyState extends ConsumerState<_FoodResultBody> {
  FoodLogEntry? _entry;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEntry();
  }

  Future<void> _loadEntry() async {
    final storage = ref.read(storageServiceProvider);
    final logs = await storage.getFoodLogsForDate(DateTime.now());
    final found = logs.where((e) => e.id == widget.entryId).firstOrNull;
    if (mounted) {
      setState(() {
        _entry = found;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.secondary),
      );
    }

    if (_entry == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.containerPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.md),
            GestureDetector(
              onTap: () => context.pop(),
              child: const Icon(
                Icons.arrow_back,
                color: AppColors.onSurface,
                size: 24,
              ),
            ),
            const Expanded(
              child: Center(
                child: Text(
                  'Data tidak ditemukan',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final entry = _entry!;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.containerPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.md),
          GestureDetector(
            onTap: () => context.pop(),
            child: const Icon(
              Icons.arrow_back,
              color: AppColors.onSurface,
              size: 24,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Hasil Analisis', style: AppTextStyles.h1),
          const SizedBox(height: AppSpacing.lg),
          _SummaryCard(entry: entry),
          const SizedBox(height: AppSpacing.lg),
          Text('Detail Makanan', style: AppTextStyles.h2),
          const SizedBox(height: AppSpacing.sm),
          ...entry.items.map((item) => _FoodItemRow(item: item)),
          if (entry.catatan.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Catatan', style: AppTextStyles.labelMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(entry.catatan, style: AppTextStyles.bodyMedium),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final FoodLogEntry entry;
  const _SummaryCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [AppColors.cardShadow],
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: _StatColumn(
              label: 'Kalori',
              value: '${entry.totalKaloriKkal.toStringAsFixed(0)} kkal',
              color: AppColors.secondary,
            ),
          ),
          Container(
            width: 1,
            height: 48,
            color: AppColors.outlineVariant,
          ),
          Expanded(
            child: _StatColumn(
              label: 'Gula',
              value: '${entry.totalGulaGram.toStringAsFixed(1)} g',
              color: AppColors.statusCaution,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.h1.copyWith(color: color),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: AppTextStyles.labelMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _FoodItemRow extends StatelessWidget {
  final FoodItem item;
  const _FoodItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nama, style: AppTextStyles.bodyLarge),
                Text(
                  '${item.porsiGram.toStringAsFixed(0)} g',
                  style: AppTextStyles.labelMedium,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${item.kaloriKkal.toStringAsFixed(0)} kkal',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.secondary,
                ),
              ),
              Text(
                '${item.gulaGram.toStringAsFixed(1)} g gula',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.statusCaution,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
