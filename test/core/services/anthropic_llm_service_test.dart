import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

import 'package:ai_health_app/core/services/anthropic_llm_service.dart';
import 'package:ai_health_app/core/services/llm_service.dart';
import 'package:ai_health_app/data/models/llm_config.dart';

class MockHttpClient extends Mock implements http.Client {}

Future<Uint8List> _makeSyntheticPng(int w, int h) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder, ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()));
  final picture = recorder.endRecording();
  final image = await picture.toImage(w, h);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return byteData!.buffer.asUint8List();
}

String _anthropicResponseBody(String text) => jsonEncode({
      'content': [
        {'type': 'text', 'text': text},
      ],
    });

const _validFaceJson = '''
{
  "indikator": {
    "jerawat_hormonal": "ringan",
    "bibir_kering": "tidak ada",
    "kulit_berminyak": "sedang",
    "dark_circle": "tidak ada"
  },
  "skor_risiko": "sehat",
  "alasan_singkat": "Kulit terlihat sehat secara keseluruhan.",
  "saran": ["Minum air yang cukup", "Kurangi makanan manis", "Tidur cukup"]
}
''';

const _validFoodJson = '''
{
  "items": [
    {
      "nama": "Nasi putih",
      "porsi_gram": 200,
      "kalori_kkal": 260,
      "gula_gram": 0
    }
  ],
  "total_kalori_kkal": 260,
  "total_gula_gram": 0,
  "catatan": "Estimasi berdasarkan porsi standar."
}
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Uint8List testPng;
  late MockHttpClient mockClient;
  late LlmConfig config;

  setUpAll(() async {
    registerFallbackValue(Uri.parse('http://fallback.test'));
    testPng = await _makeSyntheticPng(10, 10);
  });

  setUp(() {
    mockClient = MockHttpClient();
    config = const LlmConfig(
      apiKey: 'test-key',
      baseUrl: 'https://api.anthropic.com',
      model: 'claude-haiku-4-5-20251001',
      provider: LlmProvider.anthropic,
    );
  });

  group('AnthropicLlmService.analyzeFace', () {
    test('valid API response returns FaceAnalysisResult', () async {
      when(() => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(
            _anthropicResponseBody(_validFaceJson),
            200,
          ));

      final service = AnthropicLlmService(config, client: mockClient);
      final result = await service.analyzeFace(testPng);

      expect(result.alasanSingkat, 'Kulit terlihat sehat secara keseluruhan.');
      expect(result.saran.length, 3);
      expect(result.indikator['jerawat_hormonal'], 'ringan');
    });

    test('401 response throws LlmException', () async {
      when(() => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response('Unauthorized', 401));

      final service = AnthropicLlmService(config, client: mockClient);

      expect(
        () => service.analyzeFace(testPng),
        throwsA(isA<LlmException>()),
      );
    });

    test('500 response throws LlmException', () async {
      when(() => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer(
          (_) async => http.Response('Internal Server Error', 500));

      final service = AnthropicLlmService(config, client: mockClient);

      expect(
        () => service.analyzeFace(testPng),
        throwsA(isA<LlmException>()),
      );
    });

    test('response with prose around JSON still parses correctly', () async {
      const withProse =
          'Based on my analysis:\n$_validFaceJson\nHope that helps!';
      when(() => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(
            _anthropicResponseBody(withProse),
            200,
          ));

      final service = AnthropicLlmService(config, client: mockClient);
      final result = await service.analyzeFace(testPng);

      expect(result.alasanSingkat, 'Kulit terlihat sehat secara keseluruhan.');
    });

    test('unparseable response throws LlmParseException', () async {
      when(() => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(
            _anthropicResponseBody('Sorry, I cannot analyze this image.'),
            200,
          ));

      final service = AnthropicLlmService(config, client: mockClient);

      expect(
        () => service.analyzeFace(testPng),
        throwsA(isA<LlmParseException>()),
      );
    });
  });

  group('AnthropicLlmService.analyzeFood', () {
    test('valid API response returns FoodLogEntry', () async {
      when(() => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(
            _anthropicResponseBody(_validFoodJson),
            200,
          ));

      final service = AnthropicLlmService(config, client: mockClient);
      final result = await service.analyzeFood(testPng);

      expect(result.items.length, 1);
      expect(result.items.first.nama, 'Nasi putih');
      expect(result.totalKaloriKkal, 260);
    });
  });
}
