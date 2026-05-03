import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ai_health_app/core/constants/app_constants.dart';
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
        child: CircularProgressIndicator(color: AppColors.primary),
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
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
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

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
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
                        decoration: const BoxDecoration(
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
                    Expanded(
                      child: Text(
                        'Hasil Analisis Makanan',
                        style: AppTextStyles.h1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.primary,
                        size: 14,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Analisis Selesai',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                // Totals summary card — two columns
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: [AppColors.cardShadow],
                  ),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Nutrisi',
                        style: AppTextStyles.labelMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      entry.totalKaloriKkal
                                          .toStringAsFixed(0),
                                      style: AppTextStyles.h1.copyWith(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      'kkal',
                                      style: AppTextStyles.labelMedium
                                          .copyWith(color: AppColors.primary),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Kalori',
                                  style: AppTextStyles.labelMedium,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 48,
                            color: AppColors.outlineVariant,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      entry.totalGulaGram.toStringAsFixed(1),
                                      style: AppTextStyles.h1.copyWith(
                                        color: AppColors.tertiary,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      'gram',
                                      style: AppTextStyles.labelMedium
                                          .copyWith(
                                              color: AppColors.tertiary),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Gula',
                                  style: AppTextStyles.labelMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                // Komposisi section
                Text('Komposisi Makanan', style: AppTextStyles.h2),
                const SizedBox(height: AppSpacing.sm),
                ...entry.items.map((item) => _FoodItemCard(item: item)),
                // Catatan section
                if (entry.catatan.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.auto_awesome,
                          color: AppColors.onSecondary,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Catatan AI',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.onSurfaceVariant,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Text(
                      entry.catatan,
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
        // Tambah ke Log button pinned at bottom
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.containerPadding,
            AppSpacing.sm,
            AppSpacing.containerPadding,
            AppSpacing.md,
          ),
          child: GestureDetector(
            onTap: () => context.go(AppConstants.routeDashboard),
            child: Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40006780),
                    blurRadius: 24,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.bookmark_add_outlined,
                    color: AppColors.onPrimary,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Tambah ke Log',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FoodItemCard extends StatelessWidget {
  final FoodItem item;
  const _FoodItemCard({required this.item});

  bool get _isHighSugar => item.gulaGram > 10;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: _isHighSugar ? AppColors.errorContainer : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: [AppColors.cardShadow],
        border: _isHighSugar
            ? Border.all(color: AppColors.statusDanger.withValues(alpha: 0.2))
            : null,
      ),
      child: Stack(
        children: [
          if (_isHighSugar)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: AppColors.statusDanger,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(AppRadius.md),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                // Leading icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _isHighSugar
                        ? AppColors.surface.withValues(alpha: 0.5)
                        : AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(
                    _isHighSugar ? Icons.local_cafe : Icons.set_meal,
                    color: _isHighSugar
                        ? AppColors.statusDanger
                        : AppColors.onSurfaceVariant,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                // Name + porsi
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.nama,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: _isHighSugar
                              ? AppColors.onSurface
                              : AppColors.onSurface,
                        ),
                      ),
                      Text(
                        '${item.porsiGram.toStringAsFixed(0)}g',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: _isHighSugar
                              ? AppColors.statusDanger.withValues(alpha: 0.8)
                              : AppColors.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                // Calorie + sugar
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _isHighSugar
                            ? null
                            : AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '${item.kaloriKkal.toStringAsFixed(0)} kkal',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: _isHighSugar
                              ? AppColors.onSurface
                              : AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: _isHighSugar
                          ? BoxDecoration(
                              color: AppColors.statusDanger,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            )
                          : null,
                      child: Text(
                        '${item.gulaGram.toStringAsFixed(1)}g Gula',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: _isHighSugar
                              ? AppColors.onPrimary
                              : AppColors.outlineVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
