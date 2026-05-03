import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ai_health_app/core/services/llm_service.dart';
import 'package:ai_health_app/core/services/llm_service_factory.dart';
import 'package:ai_health_app/data/models/llm_config.dart';

const _storage = FlutterSecureStorage();
const _llmConfigKey = 'llm_config_v1';

// Returns null if not configured (triggers onboarding redirect)
final llmConfigProvider = FutureProvider<LlmConfig?>((ref) async {
  final raw = await _storage.read(key: _llmConfigKey);
  if (raw == null) return null;
  return LlmConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
});

final llmServiceProvider = Provider<LlmService?>((ref) {
  final configAsync = ref.watch(llmConfigProvider);
  return configAsync.maybeWhen(
    data: (config) => config != null ? LlmServiceFactory.create(config) : null,
    orElse: () => null,
  );
});

// Action provider for saving config
final saveLlmConfigProvider = Provider((ref) {
  return (LlmConfig config) async {
    await _storage.write(
      key: _llmConfigKey,
      value: jsonEncode(config.toJson()),
    );
    ref.invalidate(llmConfigProvider);
  };
});
