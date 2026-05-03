import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ai_health_app/core/constants/app_constants.dart';
import 'package:ai_health_app/core/services/storage_service.dart';
import 'package:ai_health_app/data/models/daily_summary.dart';
import 'package:ai_health_app/data/models/face_analysis_result.dart';
import 'package:ai_health_app/data/models/food_item.dart';
import 'package:ai_health_app/data/models/food_log_entry.dart';
import 'package:ai_health_app/data/models/llm_config.dart';
import 'package:ai_health_app/data/models/user_profile.dart';

class StorageServiceImpl implements StorageService {
  late final Box<UserProfile> _profileBox;
  late final Box<FaceAnalysisResult> _faceBox;
  late final Box<FoodLogEntry> _foodBox;
  late final Box<String> _cacheBox;

  @override
  Future<void> init() async {
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(LlmProviderAdapter());
    }
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(LlmConfigAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(UserProfileAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(FaceAnalysisResultAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(FoodItemAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(FoodLogEntryAdapter());
    }

    _profileBox =
        await Hive.openBox<UserProfile>(AppConstants.hiveBoxUserProfile);
    _faceBox =
        await Hive.openBox<FaceAnalysisResult>(AppConstants.hiveBoxFaceAnalysis);
    _foodBox = await Hive.openBox<FoodLogEntry>(AppConstants.hiveBoxFoodLog);
    _cacheBox = await Hive.openBox<String>(AppConstants.hiveBoxCache);
  }

  @override
  Future<UserProfile?> getUserProfile() async => _profileBox.get('profile');

  @override
  Future<void> saveUserProfile(UserProfile profile) async =>
      _profileBox.put('profile', profile);

  @override
  Future<void> saveFaceAnalysisResult(FaceAnalysisResult result) async =>
      _faceBox.put(result.id, result);

  @override
  Future<FaceAnalysisResult?> getFaceAnalysisResultForDate(
      DateTime date) async {
    final dateStr = _dateKey(date);
    return _faceBox.values
        .where((r) => _dateKey(r.timestamp) == dateStr)
        .lastOrNull;
  }

  @override
  Future<List<FaceAnalysisResult>> getFaceAnalysisHistory(
      {int limit = 30}) async {
    final sorted = _faceBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted.take(limit).toList();
  }

  @override
  Future<void> saveFoodLogEntry(FoodLogEntry entry) async =>
      _foodBox.put(entry.id, entry);

  @override
  Future<List<FoodLogEntry>> getFoodLogsForDate(DateTime date) async {
    final dateStr = _dateKey(date);
    return _foodBox.values
        .where((e) => _dateKey(e.timestamp) == dateStr)
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  @override
  Future<List<FoodLogEntry>> getFoodLogHistory({int limit = 30}) async {
    final sorted = _foodBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted.take(limit).toList();
  }

  @override
  Future<DailySummary> getDailySummary(DateTime date) async {
    final foodLogs = await getFoodLogsForDate(date);
    final faceResult = await getFaceAnalysisResultForDate(date);
    final profile = await getUserProfile();

    final totalKalori =
        foodLogs.fold(0.0, (sum, e) => sum + e.totalKaloriKkal);
    final totalGula = foodLogs.fold(0.0, (sum, e) => sum + e.totalGulaGram);

    return DailySummary(
      date: date,
      totalKaloriKkal: totalKalori,
      totalGulaGram: totalGula,
      batasGulaGram:
          profile?.batasGulaHarianGram ?? AppConstants.defaultDailysugarLimitGram,
      foodLogCount: foodLogs.length,
      faceAnalysisRisiko: faceResult != null
          ? ['sehat', 'indikasi_awal', 'perlu_konsultasi'][faceResult.risikoIndex]
          : null,
    );
  }

  @override
  Future<List<DailySummary>> getWeeklySummary(DateTime weekStart) async {
    final summaries = <DailySummary>[];
    for (int i = 0; i < 7; i++) {
      summaries.add(await getDailySummary(weekStart.add(Duration(days: i))));
    }
    return summaries;
  }

  @override
  Future<void> cacheResult(
      String key, Map<String, dynamic> json, Duration ttl) async {
    final entry = {
      'data': json,
      'expiresAt': DateTime.now().add(ttl).toIso8601String(),
    };
    await _cacheBox.put(key, jsonEncode(entry));
  }

  @override
  Future<Map<String, dynamic>?> getCachedResult(String key) async {
    final raw = _cacheBox.get(key);
    if (raw == null) return null;
    final entry = jsonDecode(raw) as Map<String, dynamic>;
    final expiresAt = DateTime.parse(entry['expiresAt'] as String);
    if (DateTime.now().isAfter(expiresAt)) {
      await _cacheBox.delete(key);
      return null;
    }
    return entry['data'] as Map<String, dynamic>;
  }

  @override
  Future<void> clearExpiredCache() async {
    final now = DateTime.now();
    final expiredKeys = <dynamic>[];
    for (final k in _cacheBox.keys) {
      final raw = _cacheBox.get(k);
      if (raw == null) {
        expiredKeys.add(k);
        continue;
      }
      final entry = jsonDecode(raw) as Map<String, dynamic>;
      final expiresAt = DateTime.parse(entry['expiresAt'] as String);
      if (now.isAfter(expiresAt)) {
        expiredKeys.add(k);
      }
    }
    await _cacheBox.deleteAll(expiredKeys);
  }

  String _dateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}
