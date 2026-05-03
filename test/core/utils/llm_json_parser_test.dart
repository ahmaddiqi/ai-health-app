import 'package:flutter_test/flutter_test.dart';
import 'package:ai_health_app/core/utils/llm_json_parser.dart';

void main() {
  group('LlmJsonParser.parse', () {
    test('plain JSON object returns Map', () {
      const input = '{"key": "value", "num": 42}';
      final result = LlmJsonParser.parse(input);
      expect(result['key'], 'value');
      expect(result['num'], 42);
    });

    test('JSON wrapped in ```json fences returns Map', () {
      const input = '```json\n{"key": "value"}\n```';
      final result = LlmJsonParser.parse(input);
      expect(result['key'], 'value');
    });

    test('JSON wrapped in plain ``` fences returns Map', () {
      const input = '```\n{"key": "value"}\n```';
      final result = LlmJsonParser.parse(input);
      expect(result['key'], 'value');
    });

    test('JSON with leading prose text returns Map', () {
      const input = 'Here is the analysis result:\n{"key": "value"}';
      final result = LlmJsonParser.parse(input);
      expect(result['key'], 'value');
    });

    test('JSON with trailing prose returns Map', () {
      const input = '{"key": "value"}\nPlease note this is an estimate.';
      final result = LlmJsonParser.parse(input);
      expect(result['key'], 'value');
    });

    test('no JSON object throws FormatException', () {
      const input = 'This response has no JSON object at all.';
      expect(
        () => LlmJsonParser.parse(input),
        throwsA(isA<FormatException>()),
      );
    });

    test('malformed/truncated JSON throws FormatException', () {
      const input = '{"key": "value", "incomplete":';
      expect(
        () => LlmJsonParser.parse(input),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
