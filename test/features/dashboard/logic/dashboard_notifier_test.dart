import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ai_health_app/core/providers/storage_providers.dart';
import 'package:ai_health_app/core/services/storage_service.dart';
import 'package:ai_health_app/data/models/daily_summary.dart';
import 'package:ai_health_app/features/dashboard/logic/dashboard_notifier.dart';

class MockStorageService extends Mock implements StorageService {}

DailySummary _makeSummary({
  double gulaGram = 20.0,
  double batasGram = 50.0,
}) {
  return DailySummary(
    date: DateTime(2024, 1, 1),
    totalKaloriKkal: 1500,
    totalGulaGram: gulaGram,
    batasGulaGram: batasGram,
    foodLogCount: 3,
    faceAnalysisRisiko: null,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockStorageService mockStorage;

  setUpAll(() {
    registerFallbackValue(DateTime.now());
  });

  setUp(() {
    mockStorage = MockStorageService();
  });

  ProviderContainer buildContainer() {
    return ProviderContainer(
      overrides: [
        storageServiceProvider.overrideWithValue(mockStorage),
      ],
    );
  }

  group('DashboardNotifier', () {
    test('1. initial state: isLoading=true', () {
      final container = buildContainer();
      addTearDown(container.dispose);

      final state = container.read(dashboardProvider);
      expect(state.isLoading, isTrue);
      expect(state.summary, isNull);
      expect(state.error, isNull);
    });

    test('2. loadToday() success → state has summary, isLoading=false',
        () async {
      final container = buildContainer();
      addTearDown(container.dispose);

      final summary = _makeSummary();
      when(() => mockStorage.getDailySummary(any()))
          .thenAnswer((_) async => summary);

      await container.read(dashboardProvider.notifier).loadToday();

      final state = container.read(dashboardProvider);
      expect(state.isLoading, isFalse);
      expect(state.summary, equals(summary));
      expect(state.error, isNull);
    });

    test('3. loadToday() error → state has error message', () async {
      final container = buildContainer();
      addTearDown(container.dispose);

      when(() => mockStorage.getDailySummary(any()))
          .thenThrow(Exception('Storage error'));

      await container.read(dashboardProvider.notifier).loadToday();

      final state = container.read(dashboardProvider);
      expect(state.isLoading, isFalse);
      expect(state.summary, isNull);
      expect(state.error, isNotNull);
      expect(state.error, contains('Storage error'));
    });

    test(
        '4. loadToday() over limit → summary.isOverLimit == true, state has summary',
        () async {
      final container = buildContainer();
      addTearDown(container.dispose);

      // Gula 60g > batas 50g → isOverLimit
      final overLimitSummary = _makeSummary(gulaGram: 60.0, batasGram: 50.0);
      when(() => mockStorage.getDailySummary(any()))
          .thenAnswer((_) async => overLimitSummary);

      await container.read(dashboardProvider.notifier).loadToday();

      final state = container.read(dashboardProvider);
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
      expect(state.summary, isNotNull);
      expect(state.summary!.isOverLimit, isTrue);
    });
  });
}
