import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_health_app/core/providers/storage_providers.dart';
import 'package:ai_health_app/data/models/daily_summary.dart';
import 'package:ai_health_app/features/dashboard/logic/notification_service.dart';

class DashboardState {
  final bool isLoading;
  final DailySummary? summary;
  final String? error;

  const DashboardState({
    this.isLoading = false,
    this.summary,
    this.error,
  });

  DashboardState copyWith({
    bool? isLoading,
    DailySummary? summary,
    String? error,
  }) =>
      DashboardState(
        isLoading: isLoading ?? this.isLoading,
        summary: summary ?? this.summary,
        error: error ?? this.error,
      );
}

class DashboardNotifier extends Notifier<DashboardState> {
  @override
  DashboardState build() => const DashboardState(isLoading: true);

  Future<void> loadToday() async {
    state = const DashboardState(isLoading: true);
    try {
      final storage = ref.read(storageServiceProvider);
      final summary = await storage.getDailySummary(DateTime.now());
      state = DashboardState(summary: summary);
      if (summary.isOverLimit) {
        await _triggerSugarLimitNotification(summary);
      }
    } catch (e) {
      state = DashboardState(error: e.toString());
    }
  }

  // Notification failures must not corrupt state — treated as a fire-and-forget side effect.
  Future<void> _triggerSugarLimitNotification(DailySummary summary) async {
    try {
      await NotificationService.showSugarLimitAlert(summary);
    } catch (_) {}
  }
}

final dashboardProvider = NotifierProvider<DashboardNotifier, DashboardState>(
  DashboardNotifier.new,
);
