import 'dart:convert';

class LlmJsonParser {
  LlmJsonParser._();

  /// Extracts and parses JSON from LLM response text.
  /// Handles: ```json fences, leading/trailing prose, partial responses.
  /// Throws [FormatException] if no valid JSON object found.
  static Map<String, dynamic> parse(String responseText) {
    var text = responseText.trim();

    // Strip markdown code fences
    text = text.replaceAll(RegExp(r'```json\s*'), '').replaceAll(RegExp(r'```\s*'), '');

    // Find balanced JSON object
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');

    if (start == -1 || end == -1 || end <= start) {
      throw FormatException('No JSON object found in response', responseText);
    }

    final jsonStr = text.substring(start, end + 1);
    try {
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } on FormatException {
      throw FormatException('Invalid JSON in response', responseText);
    }
  }
}
