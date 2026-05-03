import 'dart:typed_data';
import 'package:ai_health_app/data/models/face_analysis_result.dart';
import 'package:ai_health_app/data/models/food_log_entry.dart';

abstract class LlmService {
  Future<FaceAnalysisResult> analyzeFace(Uint8List imageBytes);
  Future<FoodLogEntry> analyzeFood(Uint8List imageBytes);
}

class LlmException implements Exception {
  final String message;
  const LlmException(this.message);
  @override
  String toString() => 'LlmException: $message';
}

class LlmParseException extends LlmException {
  const LlmParseException(super.message);
}
