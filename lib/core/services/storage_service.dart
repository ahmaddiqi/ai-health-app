import 'package:ai_health_app/data/models/face_analysis_result.dart';
import 'package:ai_health_app/data/models/food_log_entry.dart';
import 'package:ai_health_app/data/models/user_profile.dart';
import 'package:ai_health_app/data/models/daily_summary.dart';

abstract class StorageService {
  Future<void> init();

  Future<UserProfile?> getUserProfile();
  Future<void> saveUserProfile(UserProfile profile);

  Future<void> saveFaceAnalysisResult(FaceAnalysisResult result);
  Future<FaceAnalysisResult?> getFaceAnalysisResultForDate(DateTime date);
  Future<List<FaceAnalysisResult>> getFaceAnalysisHistory({int limit = 30});

  Future<void> saveFoodLogEntry(FoodLogEntry entry);
  Future<List<FoodLogEntry>> getFoodLogsForDate(DateTime date);
  Future<List<FoodLogEntry>> getFoodLogHistory({int limit = 30});

  Future<DailySummary> getDailySummary(DateTime date);
  Future<List<DailySummary>> getWeeklySummary(DateTime weekStart);

  Future<void> cacheResult(String key, Map<String, dynamic> json, Duration ttl);
  Future<Map<String, dynamic>?> getCachedResult(String key);
  Future<void> clearExpiredCache();
}
