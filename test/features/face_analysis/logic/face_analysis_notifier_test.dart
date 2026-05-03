import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ai_health_app/core/providers/llm_providers.dart';
import 'package:ai_health_app/core/providers/storage_providers.dart';
import 'package:ai_health_app/core/services/llm_service.dart';
import 'package:ai_health_app/core/services/storage_service.dart';
import 'package:ai_health_app/data/models/face_analysis_result.dart';
import 'package:ai_health_app/features/face_analysis/logic/face_analysis_notifier.dart';

class MockLlmService extends Mock implements LlmService {}

class MockStorageService extends Mock implements StorageService {}

Future<Uint8List> _makeSyntheticPng() async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder, ui.Rect.fromLTWH(0, 0, 1, 1));
  final picture = recorder.endRecording();
  final image = await picture.toImage(1, 1);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return byteData!.buffer.asUint8List();
}

FaceAnalysisResult _makeResult({String id = 'test-id', int risikoIndex = 0}) {
  return FaceAnalysisResult(
    id: id,
    timestamp: DateTime(2024, 1, 1),
    risikoIndex: risikoIndex,
    alasanSingkat: 'Kulit sehat',
    saran: ['Minum air putih', 'Tidur cukup', 'Kurangi gula'],
    indikator: {'kulit': 'baik'},
    cacheKey: null,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockLlmService mockLlm;
  late MockStorageService mockStorage;
  late Uint8List validPng;

  setUpAll(() async {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(_makeResult());
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(const Duration(hours: 24));
    registerFallbackValue(DateTime.now());
    validPng = await _makeSyntheticPng();
  });

  setUp(() {
    mockLlm = MockLlmService();
    mockStorage = MockStorageService();
  });

  ProviderContainer buildContainer({bool nullLlm = false}) {
    return ProviderContainer(
      overrides: [
        llmServiceProvider.overrideWithValue(nullLlm ? null : mockLlm),
        storageServiceProvider.overrideWithValue(mockStorage),
      ],
    );
  }

  group('FaceAnalysisNotifier', () {
    test('1. initial state is FaceAnalysisIdle', () {
      final container = buildContainer();
      addTearDown(container.dispose);

      expect(container.read(faceAnalysisProvider), isA<FaceAnalysisIdle>());
    });

    test(
        '2. analyze() — cache HIT → skips LLM, saves to storage, state = FaceAnalysisSuccess',
        () async {
      final container = buildContainer();
      addTearDown(container.dispose);

      final cachedJson = {
        'skor_risiko': 'sehat',
        'alasan_singkat': 'Kulit sehat dari cache',
        'saran': ['Minum air'],
        'indikator': <String, dynamic>{'kulit': 'baik'},
      };

      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => cachedJson);
      when(() => mockStorage.saveFaceAnalysisResult(any()))
          .thenAnswer((_) async {});

      await container.read(faceAnalysisProvider.notifier).analyze(validPng);

      final state = container.read(faceAnalysisProvider);
      expect(state, isA<FaceAnalysisSuccess>());

      verifyNever(() => mockLlm.analyzeFace(any()));
      verify(() => mockStorage.saveFaceAnalysisResult(any())).called(1);
    });

    test(
        '3. analyze() — cache MISS → calls LLM, caches result, saves to storage, state = FaceAnalysisSuccess',
        () async {
      final container = buildContainer();
      addTearDown(container.dispose);

      final result = _makeResult();

      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => null);
      when(() => mockLlm.analyzeFace(any())).thenAnswer((_) async => result);
      when(() => mockStorage.cacheResult(any(), any(), any()))
          .thenAnswer((_) async {});
      when(() => mockStorage.saveFaceAnalysisResult(any()))
          .thenAnswer((_) async {});

      await container.read(faceAnalysisProvider.notifier).analyze(validPng);

      final state = container.read(faceAnalysisProvider);
      expect(state, isA<FaceAnalysisSuccess>());
      expect((state as FaceAnalysisSuccess).result.id, equals('test-id'));

      verify(() => mockLlm.analyzeFace(any())).called(1);
      verify(() => mockStorage.cacheResult(any(), any(), any())).called(1);
      verify(() => mockStorage.saveFaceAnalysisResult(any())).called(1);
    });

    test(
        '4. analyze() — LLM null (not configured) → state = FaceAnalysisError with config message',
        () async {
      final container = buildContainer(nullLlm: true);
      addTearDown(container.dispose);

      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => null);

      await container.read(faceAnalysisProvider.notifier).analyze(validPng);

      final state = container.read(faceAnalysisProvider);
      expect(state, isA<FaceAnalysisError>());
      expect(
        (state as FaceAnalysisError).message,
        contains('LLM not configured'),
      );
    });

    test('5. analyze() — LlmException → state = FaceAnalysisError', () async {
      final container = buildContainer();
      addTearDown(container.dispose);

      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => null);
      when(() => mockLlm.analyzeFace(any()))
          .thenThrow(const LlmException('API error'));

      await container.read(faceAnalysisProvider.notifier).analyze(validPng);

      final state = container.read(faceAnalysisProvider);
      expect(state, isA<FaceAnalysisError>());
      expect((state as FaceAnalysisError).message, equals('API error'));
    });

    test('6. analyze() — LlmParseException → state = FaceAnalysisError',
        () async {
      final container = buildContainer();
      addTearDown(container.dispose);

      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => null);
      when(() => mockLlm.analyzeFace(any()))
          .thenThrow(const LlmParseException('Invalid JSON response'));

      await container.read(faceAnalysisProvider.notifier).analyze(validPng);

      final state = container.read(faceAnalysisProvider);
      expect(state, isA<FaceAnalysisError>());
      expect((state as FaceAnalysisError).message,
          equals('Invalid JSON response'));
    });

    test('7. reset() → state = FaceAnalysisIdle', () async {
      final container = buildContainer();
      addTearDown(container.dispose);

      final result = _makeResult();
      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => null);
      when(() => mockLlm.analyzeFace(any())).thenAnswer((_) async => result);
      when(() => mockStorage.cacheResult(any(), any(), any()))
          .thenAnswer((_) async {});
      when(() => mockStorage.saveFaceAnalysisResult(any()))
          .thenAnswer((_) async {});

      await container.read(faceAnalysisProvider.notifier).analyze(validPng);
      expect(container.read(faceAnalysisProvider), isA<FaceAnalysisSuccess>());

      container.read(faceAnalysisProvider.notifier).reset();
      expect(container.read(faceAnalysisProvider), isA<FaceAnalysisIdle>());
    });

    test('8. analyze() sets state = FaceAnalysisLoading before completing',
        () async {
      final container = buildContainer();
      addTearDown(container.dispose);

      final result = _makeResult();
      when(() => mockStorage.getCachedResult(any()))
          .thenAnswer((_) async => null);
      when(() => mockLlm.analyzeFace(any())).thenAnswer((_) async => result);
      when(() => mockStorage.cacheResult(any(), any(), any()))
          .thenAnswer((_) async {});
      when(() => mockStorage.saveFaceAnalysisResult(any()))
          .thenAnswer((_) async {});

      final states = <FaceAnalysisState>[];
      final subscription = container.listen(
        faceAnalysisProvider,
        (_, next) => states.add(next),
      );

      await container.read(faceAnalysisProvider.notifier).analyze(validPng);

      subscription.close();

      expect(states.any((s) => s is FaceAnalysisLoading), isTrue);
      expect(states.last, isA<FaceAnalysisSuccess>());
    });
  });
}
