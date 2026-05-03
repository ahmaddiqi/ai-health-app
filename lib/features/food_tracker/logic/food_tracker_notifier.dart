import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:ai_health_app/core/providers/llm_providers.dart';
import 'package:ai_health_app/core/providers/storage_providers.dart';
import 'package:ai_health_app/core/services/llm_service.dart';
import 'package:ai_health_app/core/utils/image_utils.dart';
import 'package:ai_health_app/data/models/food_log_entry.dart';

sealed class FoodTrackerState {}

class FoodTrackerIdle extends FoodTrackerState {}

class FoodTrackerLoading extends FoodTrackerState {}

class FoodTrackerSuccess extends FoodTrackerState {
  final FoodLogEntry entry;
  FoodTrackerSuccess(this.entry);
}

class FoodTrackerError extends FoodTrackerState {
  final String message;
  FoodTrackerError(this.message);
}

class FoodTrackerNotifier extends Notifier<FoodTrackerState> {
  @override
  FoodTrackerState build() => FoodTrackerIdle();

  Future<void> analyzeFood(Uint8List imageBytes) async {
    state = FoodTrackerLoading();
    try {
      final compressed = await ImageUtils.compress(imageBytes);
      final storage = ref.read(storageServiceProvider);
      final cacheKey = 'food_${compressed.hashCode}';
      final cached = await storage.getCachedResult(cacheKey);

      FoodLogEntry entry;
      if (cached != null) {
        entry = FoodLogEntry.fromJson({
          ...cached,
          'id': const Uuid().v4(),
          'timestamp': DateTime.now().toIso8601String(),
          'cacheKey': cacheKey,
        });
      } else {
        final llm = ref.read(llmServiceProvider);
        if (llm == null) {
          throw const LlmException(
              'LLM not configured. Please set up your API key.');
        }
        entry = await llm.analyzeFood(compressed);
        await storage.cacheResult(
            cacheKey, entry.toJson(), const Duration(hours: 24));
      }

      await storage.saveFoodLogEntry(entry);
      state = FoodTrackerSuccess(entry);
    } on LlmException catch (e) {
      state = FoodTrackerError(e.message);
    } catch (e) {
      state = FoodTrackerError('Terjadi kesalahan: $e');
    }
  }

  void reset() => state = FoodTrackerIdle();
}

final foodTrackerProvider =
    NotifierProvider<FoodTrackerNotifier, FoodTrackerState>(
  FoodTrackerNotifier.new,
);
