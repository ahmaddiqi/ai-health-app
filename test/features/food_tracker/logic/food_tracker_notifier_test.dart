import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:ai_health_app/core/providers/llm_providers.dart';
import 'package:ai_health_app/core/providers/storage_providers.dart';
import 'package:ai_health_app/core/services/llm_service.dart';
import 'package:ai_health_app/core/services/storage_service.dart';
import 'package:ai_health_app/data/models/food_item.dart';
import 'package:ai_health_app/data/models/food_log_entry.dart';
import 'package:ai_health_app/features/food_tracker/logic/food_tracker_notifier.dart';

class MockLlmService extends Mock implements LlmService {}

class MockStorageService extends Mock implements StorageService {}

Future<Uint8List> _makeSyntheticPng(int w, int h) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder, ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()));
  final picture = recorder.endRecording();
  final image = await picture.toImage(w, h);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return byteData!.buffer.asUint8List();
}

FoodLogEntry _makeFoodEntry({String id = 'entry-1'}) {
  return FoodLogEntry(
    id: id,
    timestamp: DateTime(2024, 3, 15, 12, 0),
    items: [
      FoodItem(
        nama: 'Nasi Putih',
        porsiGram: 200.0,
        kaloriKkal: 260.0,
        gulaGram: 0.5,
      ),
    ],
    totalKaloriKkal: 260.0,
    totalGulaGram: 0.5,
    catatan: 'Makan siang biasa',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockLlmService mockLlm;
  late MockStorageService mockStorage;
  late ProviderContainer container;
  late Uint8List testImageBytes;

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(_makeFoodEntry());
    registerFallbackValue(const Duration(hours: 1));
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() async {
    mockLlm = MockLlmService();
    mockStorage = MockStorageService();
    testImageBytes = await _makeSyntheticPng(10, 10);

    container = ProviderContainer(overrides: [
      llmServiceProvider.overrideWithValue(mockLlm),
      storageServiceProvider.overrideWithValue(mockStorage),
    ]);
    addTearDown(container.dispose);
  });

  group('FoodTrackerNotifier', () {
    test('1. initial state is FoodTrackerIdle', () {
      final state = container.read(foodTrackerProvider);
      expect(state, isA<FoodTrackerIdle>());
    });

    test(
        '2. analyzeFood() — cache HIT → skips LLM, saves entry, state = FoodTrackerSuccess',
        () async {
      final entry = _makeFoodEntry();
      final cachedJson = entry.toJson();

      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => cachedJson);
      when(() => mockStorage.saveFoodLogEntry(any())).thenAnswer((_) async {});
      when(() => mockStorage.cacheResult(any(), any(), any()))
          .thenAnswer((_) async {});

      await container
          .read(foodTrackerProvider.notifier)
          .analyzeFood(testImageBytes);

      final state = container.read(foodTrackerProvider);
      expect(state, isA<FoodTrackerSuccess>());

      verifyNever(() => mockLlm.analyzeFood(any()));
      verify(() => mockStorage.saveFoodLogEntry(any())).called(1);
    });

    test(
        '3. analyzeFood() — cache MISS → calls LLM, caches result, saves entry, state = FoodTrackerSuccess',
        () async {
      final entry = _makeFoodEntry();

      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => null);
      when(() => mockLlm.analyzeFood(any())).thenAnswer((_) async => entry);
      when(() => mockStorage.cacheResult(any(), any(), any()))
          .thenAnswer((_) async {});
      when(() => mockStorage.saveFoodLogEntry(any())).thenAnswer((_) async {});

      await container
          .read(foodTrackerProvider.notifier)
          .analyzeFood(testImageBytes);

      final state = container.read(foodTrackerProvider);
      expect(state, isA<FoodTrackerSuccess>());

      verify(() => mockLlm.analyzeFood(any())).called(1);
      verify(() => mockStorage.cacheResult(any(), any(), any())).called(1);
      verify(() => mockStorage.saveFoodLogEntry(any())).called(1);
    });

    test(
        '4. analyzeFood() — LLM null → state = FoodTrackerError with config message',
        () async {
      final nullLlmContainer = ProviderContainer(overrides: [
        llmServiceProvider.overrideWithValue(null),
        storageServiceProvider.overrideWithValue(mockStorage),
      ]);
      addTearDown(nullLlmContainer.dispose);

      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => null);

      await nullLlmContainer
          .read(foodTrackerProvider.notifier)
          .analyzeFood(testImageBytes);

      final state = nullLlmContainer.read(foodTrackerProvider);
      expect(state, isA<FoodTrackerError>());
      final errorState = state as FoodTrackerError;
      expect(errorState.message, contains('LLM not configured'));
    });

    test('5. analyzeFood() — LlmException → state = FoodTrackerError', () async {
      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => null);
      when(() => mockLlm.analyzeFood(any()))
          .thenThrow(const LlmException('API rate limit exceeded'));

      await container
          .read(foodTrackerProvider.notifier)
          .analyzeFood(testImageBytes);

      final state = container.read(foodTrackerProvider);
      expect(state, isA<FoodTrackerError>());
      final errorState = state as FoodTrackerError;
      expect(errorState.message, equals('API rate limit exceeded'));
    });

    test('6. analyzeFood() — LlmParseException → state = FoodTrackerError',
        () async {
      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => null);
      when(() => mockLlm.analyzeFood(any()))
          .thenThrow(const LlmParseException('Invalid JSON response'));

      await container
          .read(foodTrackerProvider.notifier)
          .analyzeFood(testImageBytes);

      final state = container.read(foodTrackerProvider);
      expect(state, isA<FoodTrackerError>());
      final errorState = state as FoodTrackerError;
      expect(errorState.message, equals('Invalid JSON response'));
    });

    test('7. reset() → state = FoodTrackerIdle', () async {
      final entry = _makeFoodEntry();

      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => entry.toJson());
      when(() => mockStorage.saveFoodLogEntry(any())).thenAnswer((_) async {});

      await container
          .read(foodTrackerProvider.notifier)
          .analyzeFood(testImageBytes);

      expect(container.read(foodTrackerProvider), isA<FoodTrackerSuccess>());

      container.read(foodTrackerProvider.notifier).reset();

      expect(container.read(foodTrackerProvider), isA<FoodTrackerIdle>());
    });

    test(
        '8. FoodTrackerSuccess.entry has correct items and totals from LLM result',
        () async {
      final entry = _makeFoodEntry();

      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => null);
      when(() => mockLlm.analyzeFood(any())).thenAnswer((_) async => entry);
      when(() => mockStorage.cacheResult(any(), any(), any()))
          .thenAnswer((_) async {});
      when(() => mockStorage.saveFoodLogEntry(any())).thenAnswer((_) async {});

      await container
          .read(foodTrackerProvider.notifier)
          .analyzeFood(testImageBytes);

      final state = container.read(foodTrackerProvider);
      expect(state, isA<FoodTrackerSuccess>());
      final successState = state as FoodTrackerSuccess;
      expect(successState.entry.totalKaloriKkal, equals(260.0));
      expect(successState.entry.totalGulaGram, equals(0.5));
      expect(successState.entry.items.length, equals(1));
      expect(successState.entry.items.first.nama, equals('Nasi Putih'));
      expect(successState.entry.catatan, equals('Makan siang biasa'));
    });
  });
}
