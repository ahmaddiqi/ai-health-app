import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

import 'package:ai_health_app/core/services/llm_service.dart';
import 'package:ai_health_app/core/services/openai_llm_service.dart';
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

String _openAiResponseBody(String text) => jsonEncode({
      'choices': [
        {
          'message': {'role': 'assistant', 'content': text},
        }
      ],
    });

const _validFaceJson = '''
{
  "indikator": {
    "jerawat_hormonal": "tidak ada",
    "bibir_kering": "ringan",
    "kulit_berminyak": "tidak ada",
    "dark_circle": "ringan"
  },
  "skor_risiko": "indikasi_awal",
  "alasan_singkat": "Terdapat tanda ringan bibir kering.",
  "saran": ["Minum lebih banyak air", "Kurangi kafein"]
}
''';

const _validFoodJson = '''
{
  "items": [
    {
      "nama": "Mie goreng",
      "porsi_gram": 300,
      "kalori_kkal": 450,
      "gula_gram": 5
    }
  ],
  "total_kalori_kkal": 450,
  "total_gula_gram": 5,
  "catatan": "Estimasi standar."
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
      apiKey: 'test-openai-key',
      baseUrl: 'https://api.openai.com',
      model: 'gpt-4o-mini',
      provider: LlmProvider.openAiCompatible,
    );
  });

  group('OpenAiLlmService.analyzeFace', () {
    test('valid API response returns FaceAnalysisResult', () async {
      when(() => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(
            _openAiResponseBody(_validFaceJson),
            200,
          ));

      final service = OpenAiLlmService(config, client: mockClient);
      final result = await service.analyzeFace(testPng);

      expect(result.alasanSingkat, 'Terdapat tanda ringan bibir kering.');
      expect(result.saran.length, 2);
    });

    test('401 response throws LlmException', () async {
      when(() => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response('Unauthorized', 401));

      final service = OpenAiLlmService(config, client: mockClient);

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

      final service = OpenAiLlmService(config, client: mockClient);

      expect(
        () => service.analyzeFace(testPng),
        throwsA(isA<LlmException>()),
      );
    });

    test('response with prose around JSON still parses correctly', () async {
      const withProse = 'Analysis complete:\n$_validFaceJson\nEnd of report.';
      when(() => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(
            _openAiResponseBody(withProse),
            200,
          ));

      final service = OpenAiLlmService(config, client: mockClient);
      final result = await service.analyzeFace(testPng);

      expect(result.alasanSingkat, 'Terdapat tanda ringan bibir kering.');
    });

    test('unparseable response throws LlmParseException', () async {
      when(() => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(
            _openAiResponseBody('I cannot analyze this image.'),
            200,
          ));

      final service = OpenAiLlmService(config, client: mockClient);

      expect(
        () => service.analyzeFace(testPng),
        throwsA(isA<LlmParseException>()),
      );
    });
  });

  group('OpenAiLlmService.analyzeFood', () {
    test('valid API response returns FoodLogEntry', () async {
      when(() => mockClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(
            _openAiResponseBody(_validFoodJson),
            200,
          ));

      final service = OpenAiLlmService(config, client: mockClient);
      final result = await service.analyzeFood(testPng);

      expect(result.items.length, 1);
      expect(result.items.first.nama, 'Mie goreng');
      expect(result.totalGulaGram, 5);
    });
  });
}
