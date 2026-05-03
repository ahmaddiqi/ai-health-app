import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:ai_health_app/core/providers/llm_providers.dart';
import 'package:ai_health_app/core/providers/storage_providers.dart';
import 'package:ai_health_app/core/services/llm_service.dart';
import 'package:ai_health_app/core/utils/image_utils.dart';
import 'package:ai_health_app/data/models/face_analysis_result.dart';

sealed class FaceAnalysisState {}

class FaceAnalysisIdle extends FaceAnalysisState {}

class FaceAnalysisLoading extends FaceAnalysisState {}

class FaceAnalysisSuccess extends FaceAnalysisState {
  final FaceAnalysisResult result;
  FaceAnalysisSuccess(this.result);
}

class FaceAnalysisError extends FaceAnalysisState {
  final String message;
  FaceAnalysisError(this.message);
}

class FaceAnalysisNotifier extends Notifier<FaceAnalysisState> {
  @override
  FaceAnalysisState build() => FaceAnalysisIdle();

  Future<void> analyze(Uint8List imageBytes) async {
    state = FaceAnalysisLoading();
    try {
      final compressed = await ImageUtils.compress(imageBytes);

      final storage = ref.read(storageServiceProvider);
      final cacheKey = 'face_${compressed.hashCode}';
      final cached = await storage.getCachedResult(cacheKey);

      FaceAnalysisResult result;
      if (cached != null) {
        result = FaceAnalysisResult.fromJson({
          ...cached,
          'id': const Uuid().v4(),
          'timestamp': DateTime.now().toIso8601String(),
          'cacheKey': cacheKey,
        });
      } else {
        final llm = ref.read(llmServiceProvider);
        if (llm == null) {
          throw const LlmException('LLM not configured. Please set up your API key.');
        }
        result = await llm.analyzeFace(compressed);

        await storage.cacheResult(cacheKey, result.toJson(), const Duration(hours: 24));
      }

      await storage.saveFaceAnalysisResult(result);
      state = FaceAnalysisSuccess(result);
    } on LlmException catch (e) {
      state = FaceAnalysisError(e.message);
    } catch (e) {
      state = FaceAnalysisError('Terjadi kesalahan: $e');
    }
  }

  void reset() => state = FaceAnalysisIdle();
}

final faceAnalysisProvider =
    NotifierProvider<FaceAnalysisNotifier, FaceAnalysisState>(
  FaceAnalysisNotifier.new,
);
