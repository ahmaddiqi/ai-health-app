import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ai_health_app/core/services/storage_service_impl.dart';
import 'package:ai_health_app/data/models/face_analysis_result.dart';
import 'package:ai_health_app/data/models/food_item.dart';
import 'package:ai_health_app/data/models/food_log_entry.dart';
import 'package:ai_health_app/data/models/user_profile.dart';

void main() {
  late StorageServiceImpl storage;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(tempDir.path);
    storage = StorageServiceImpl();
    await storage.init();
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  group('UserProfile', () {
    test('saveUserProfile → getUserProfile returns same data', () async {
      final profile = UserProfile(
        userId: 'user1',
        nama: 'Budi',
        usia: 16,
        batasGulaHarianGram: 45.0,
      );

      await storage.saveUserProfile(profile);
      final retrieved = await storage.getUserProfile();

      expect(retrieved, isNotNull);
      expect(retrieved!.userId, equals('user1'));
      expect(retrieved.nama, equals('Budi'));
      expect(retrieved.usia, equals(16));
      expect(retrieved.batasGulaHarianGram, equals(45.0));
    });

    test('getUserProfile returns null when no profile saved', () async {
      final retrieved = await storage.getUserProfile();
      expect(retrieved, isNull);
    });
  });

  group('FaceAnalysisResult', () {
    test('saveFaceAnalysisResult → getFaceAnalysisResultForDate(sameDate) returns it',
        () async {
      final now = DateTime(2024, 3, 15, 10, 30);
      final result = FaceAnalysisResult(
        id: 'face1',
        timestamp: now,
        risikoIndex: 0,
        alasanSingkat: 'Kulit sehat',
        saran: ['Minum air putih'],
        indikator: {'kulit': 'baik'},
      );

      await storage.saveFaceAnalysisResult(result);
      final retrieved = await storage.getFaceAnalysisResultForDate(now);

      expect(retrieved, isNotNull);
      expect(retrieved!.id, equals('face1'));
      expect(retrieved.risikoIndex, equals(0));
      expect(retrieved.alasanSingkat, equals('Kulit sehat'));
    });

    test('getFaceAnalysisResultForDate with different date → returns null', () async {
      final date1 = DateTime(2024, 3, 15, 10, 30);
      final date2 = DateTime(2024, 3, 16, 10, 30);
      final result = FaceAnalysisResult(
        id: 'face1',
        timestamp: date1,
        risikoIndex: 0,
        alasanSingkat: 'Sehat',
        saran: [],
        indikator: {},
      );

      await storage.saveFaceAnalysisResult(result);
      final retrieved = await storage.getFaceAnalysisResultForDate(date2);

      expect(retrieved, isNull);
    });

    test('getFaceAnalysisResultForDate — same date, different hour returns result',
        () async {
      final savedAt = DateTime(2024, 3, 15, 10, 30);
      final queriedAt = DateTime(2024, 3, 15, 22, 0);
      final result = FaceAnalysisResult(
        id: 'face2',
        timestamp: savedAt,
        risikoIndex: 1,
        alasanSingkat: 'Indikasi awal',
        saran: ['Kurangi gula'],
        indikator: {},
      );

      await storage.saveFaceAnalysisResult(result);
      final retrieved = await storage.getFaceAnalysisResultForDate(queriedAt);

      expect(retrieved, isNotNull);
      expect(retrieved!.id, equals('face2'));
    });

    test('getFaceAnalysisHistory — sorted by timestamp descending, respects limit',
        () async {
      final results = [
        FaceAnalysisResult(
          id: 'face_a',
          timestamp: DateTime(2024, 3, 10),
          risikoIndex: 0,
          alasanSingkat: 'A',
          saran: [],
          indikator: {},
        ),
        FaceAnalysisResult(
          id: 'face_b',
          timestamp: DateTime(2024, 3, 15),
          risikoIndex: 1,
          alasanSingkat: 'B',
          saran: [],
          indikator: {},
        ),
        FaceAnalysisResult(
          id: 'face_c',
          timestamp: DateTime(2024, 3, 12),
          risikoIndex: 2,
          alasanSingkat: 'C',
          saran: [],
          indikator: {},
        ),
      ];

      for (final r in results) {
        await storage.saveFaceAnalysisResult(r);
      }

      final history = await storage.getFaceAnalysisHistory(limit: 2);

      expect(history.length, equals(2));
      expect(history.first.id, equals('face_b'));
      expect(history.last.id, equals('face_c'));
    });

    test('getFaceAnalysisHistory — returns all when count less than limit', () async {
      final result = FaceAnalysisResult(
        id: 'face1',
        timestamp: DateTime(2024, 3, 15),
        risikoIndex: 0,
        alasanSingkat: 'Sehat',
        saran: [],
        indikator: {},
      );
      await storage.saveFaceAnalysisResult(result);

      final history = await storage.getFaceAnalysisHistory(limit: 30);
      expect(history.length, equals(1));
    });
  });

  group('FoodLogEntry', () {
    test('saveFoodLogEntry → getFoodLogsForDate returns it', () async {
      final now = DateTime(2024, 3, 15, 12, 0);
      final item = FoodItem(
        nama: 'Nasi',
        porsiGram: 200.0,
        kaloriKkal: 260.0,
        gulaGram: 0.5,
      );
      final entry = FoodLogEntry(
        id: 'food1',
        timestamp: now,
        items: [item],
        totalKaloriKkal: 260.0,
        totalGulaGram: 0.5,
        catatan: 'Makan siang',
      );

      await storage.saveFoodLogEntry(entry);
      final logs = await storage.getFoodLogsForDate(now);

      expect(logs.length, equals(1));
      expect(logs.first.id, equals('food1'));
      expect(logs.first.totalKaloriKkal, equals(260.0));
      expect(logs.first.items.length, equals(1));
      expect(logs.first.items.first.nama, equals('Nasi'));
    });

    test('getFoodLogsForDate — wrong date returns empty list', () async {
      final date1 = DateTime(2024, 3, 15, 12, 0);
      final date2 = DateTime(2024, 3, 16, 12, 0);
      final entry = FoodLogEntry(
        id: 'food1',
        timestamp: date1,
        items: [],
        totalKaloriKkal: 200.0,
        totalGulaGram: 5.0,
        catatan: '',
      );

      await storage.saveFoodLogEntry(entry);
      final logs = await storage.getFoodLogsForDate(date2);

      expect(logs, isEmpty);
    });

    test('getFoodLogHistory — sorted by timestamp descending, respects limit',
        () async {
      final entries = [
        FoodLogEntry(
          id: 'food_a',
          timestamp: DateTime(2024, 3, 10),
          items: [],
          totalKaloriKkal: 100.0,
          totalGulaGram: 2.0,
          catatan: '',
        ),
        FoodLogEntry(
          id: 'food_b',
          timestamp: DateTime(2024, 3, 15),
          items: [],
          totalKaloriKkal: 200.0,
          totalGulaGram: 4.0,
          catatan: '',
        ),
        FoodLogEntry(
          id: 'food_c',
          timestamp: DateTime(2024, 3, 12),
          items: [],
          totalKaloriKkal: 150.0,
          totalGulaGram: 3.0,
          catatan: '',
        ),
      ];

      for (final e in entries) {
        await storage.saveFoodLogEntry(e);
      }

      final history = await storage.getFoodLogHistory(limit: 2);

      expect(history.length, equals(2));
      expect(history.first.id, equals('food_b'));
      expect(history.last.id, equals('food_c'));
    });
  });

  group('DailySummary', () {
    test('getDailySummary — correct totals computed from food logs', () async {
      final date = DateTime(2024, 3, 15);
      final profile = UserProfile(
        userId: 'user1',
        nama: 'Budi',
        usia: 16,
        batasGulaHarianGram: 50.0,
      );
      await storage.saveUserProfile(profile);

      final entry1 = FoodLogEntry(
        id: 'food1',
        timestamp: DateTime(2024, 3, 15, 8, 0),
        items: [],
        totalKaloriKkal: 300.0,
        totalGulaGram: 10.0,
        catatan: '',
      );
      final entry2 = FoodLogEntry(
        id: 'food2',
        timestamp: DateTime(2024, 3, 15, 12, 0),
        items: [],
        totalKaloriKkal: 500.0,
        totalGulaGram: 20.0,
        catatan: '',
      );
      await storage.saveFoodLogEntry(entry1);
      await storage.saveFoodLogEntry(entry2);

      final summary = await storage.getDailySummary(date);

      expect(summary.totalKaloriKkal, equals(800.0));
      expect(summary.totalGulaGram, equals(30.0));
      expect(summary.foodLogCount, equals(2));
      expect(summary.batasGulaGram, equals(50.0));
      expect(summary.faceAnalysisRisiko, isNull);
    });

    test('getDailySummary — faceAnalysisRisiko populated when face result exists',
        () async {
      final date = DateTime(2024, 3, 15);
      final faceResult = FaceAnalysisResult(
        id: 'face1',
        timestamp: DateTime(2024, 3, 15, 10, 0),
        risikoIndex: 1,
        alasanSingkat: 'Indikasi awal gula tinggi',
        saran: ['Kurangi konsumsi gula'],
        indikator: {},
      );
      await storage.saveFaceAnalysisResult(faceResult);

      final summary = await storage.getDailySummary(date);

      expect(summary.faceAnalysisRisiko, equals('indikasi_awal'));
    });

    test('getDailySummary — uses default sugar limit when no profile', () async {
      final date = DateTime(2024, 3, 15);
      final summary = await storage.getDailySummary(date);

      expect(summary.batasGulaGram, equals(50.0));
      expect(summary.totalKaloriKkal, equals(0.0));
      expect(summary.totalGulaGram, equals(0.0));
      expect(summary.foodLogCount, equals(0));
    });

    test('getWeeklySummary — returns 7 summaries', () async {
      final weekStart = DateTime(2024, 3, 11);
      final summaries = await storage.getWeeklySummary(weekStart);

      expect(summaries.length, equals(7));
      expect(summaries.first.date.day, equals(11));
      expect(summaries.last.date.day, equals(17));
    });
  });

  group('Cache', () {
    test('cacheResult → getCachedResult returns data within TTL', () async {
      final data = {'key1': 'value1', 'key2': 42};
      await storage.cacheResult('test_key', data, const Duration(minutes: 5));

      final cached = await storage.getCachedResult('test_key');

      expect(cached, isNotNull);
      expect(cached!['key1'], equals('value1'));
      expect(cached['key2'], equals(42));
    });

    test('cacheResult with nested map — getCachedResult returns nested data', () async {
      final data = {'outer': 'val', 'nested': {'inner': 'data', 'count': 3}};
      await storage.cacheResult('nested_key', data, const Duration(minutes: 5));

      final cached = await storage.getCachedResult('nested_key');

      expect(cached, isNotNull);
      expect(cached!['outer'], equals('val'));
      final nested = cached['nested'] as Map<String, dynamic>;
      expect(nested['inner'], equals('data'));
      expect(nested['count'], equals(3));
    });

    test('getCachedResult returns null for missing key', () async {
      final result = await storage.getCachedResult('nonexistent');
      expect(result, isNull);
    });

    test('getCachedResult returns null after TTL expires', () async {
      final data = {'result': 'value'};
      await storage.cacheResult('expiry_key', data, const Duration(milliseconds: 1));

      await Future.delayed(const Duration(milliseconds: 10));

      final cached = await storage.getCachedResult('expiry_key');
      expect(cached, isNull);
    });

    test('clearExpiredCache — removes expired entries', () async {
      await storage.cacheResult(
          'valid_key', {'val': 1}, const Duration(minutes: 10));
      await storage.cacheResult(
          'expired_key', {'val': 2}, const Duration(milliseconds: 1));

      await Future.delayed(const Duration(milliseconds: 10));
      await storage.clearExpiredCache();

      final valid = await storage.getCachedResult('valid_key');
      final expired = await storage.getCachedResult('expired_key');

      expect(valid, isNotNull);
      expect(expired, isNull);
    });

    test('clearExpiredCache — does not remove valid entries', () async {
      await storage.cacheResult(
          'key1', {'data': 'a'}, const Duration(hours: 1));
      await storage.cacheResult(
          'key2', {'data': 'b'}, const Duration(hours: 2));

      await storage.clearExpiredCache();

      expect(await storage.getCachedResult('key1'), isNotNull);
      expect(await storage.getCachedResult('key2'), isNotNull);
    });
  });
}
