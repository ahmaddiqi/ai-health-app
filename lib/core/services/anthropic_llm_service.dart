import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:ai_health_app/core/constants/app_constants.dart';
import 'package:ai_health_app/core/constants/prompts.dart';
import 'package:ai_health_app/core/services/llm_service.dart';
import 'package:ai_health_app/core/utils/image_utils.dart';
import 'package:ai_health_app/core/utils/llm_json_parser.dart';
import 'package:ai_health_app/data/models/face_analysis_result.dart';
import 'package:ai_health_app/data/models/food_log_entry.dart';
import 'package:ai_health_app/data/models/llm_config.dart';

class AnthropicLlmService implements LlmService {
  final LlmConfig config;
  final http.Client _client;

  AnthropicLlmService(this.config, {http.Client? client})
      : _client = client ?? http.Client();

  @override
  Future<FaceAnalysisResult> analyzeFace(Uint8List imageBytes) async {
    final compressed = await ImageUtils.compress(imageBytes);
    final base64Image = base64Encode(compressed);

    final response = await _post({
      'model': config.model,
      'max_tokens': 1024,
      'messages': [
        {
          'role': 'user',
          'content': [
            {
              'type': 'image',
              'source': {
                'type': 'base64',
                'media_type': 'image/png',
                'data': base64Image,
              },
            },
            {'type': 'text', 'text': LlmPrompts.faceAnalysis},
          ],
        }
      ],
    });

    try {
      final json = LlmJsonParser.parse(response);
      return FaceAnalysisResult.fromJson({
        ...json,
        'id': DateTime.now().toIso8601String(),
        'timestamp': DateTime.now().toIso8601String(),
      });
    } on FormatException catch (e) {
      throw LlmParseException('Face analysis parse failed: ${e.message}');
    }
  }

  @override
  Future<FoodLogEntry> analyzeFood(Uint8List imageBytes) async {
    final compressed = await ImageUtils.compress(imageBytes);
    final base64Image = base64Encode(compressed);

    final response = await _post({
      'model': config.model,
      'max_tokens': 1024,
      'messages': [
        {
          'role': 'user',
          'content': [
            {
              'type': 'image',
              'source': {
                'type': 'base64',
                'media_type': 'image/png',
                'data': base64Image,
              },
            },
            {'type': 'text', 'text': LlmPrompts.foodAnalysis},
          ],
        }
      ],
    });

    try {
      final json = LlmJsonParser.parse(response);
      return FoodLogEntry.fromJson({
        ...json,
        'id': DateTime.now().toIso8601String(),
        'timestamp': DateTime.now().toIso8601String(),
      });
    } on FormatException catch (e) {
      throw LlmParseException('Food analysis parse failed: ${e.message}');
    }
  }

  Future<String> _post(Map<String, dynamic> body) async {
    final uri = Uri.parse('${config.baseUrl}/v1/messages');
    final response = await _client.post(
      uri,
      headers: {
        'x-api-key': config.apiKey,
        'anthropic-version': AppConstants.anthropicVersion,
        'content-type': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw LlmException(
          'Anthropic API error ${response.statusCode}: ${response.body}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final content = decoded['content'] as List<dynamic>;
    return (content.first as Map<String, dynamic>)['text'] as String;
  }
}
