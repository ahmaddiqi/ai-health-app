import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_health_app/core/services/storage_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError(
      'Call storageServiceProvider.overrideWithValue() in main');
});

// Usage: override in main.dart after init:
// ProviderScope(overrides: [storageServiceProvider.overrideWithValue(impl)])
