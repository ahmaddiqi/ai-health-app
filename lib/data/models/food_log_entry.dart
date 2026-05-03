import 'package:hive_flutter/hive_flutter.dart';
import 'package:ai_health_app/data/models/food_item.dart';
part 'food_log_entry.g.dart';

@HiveType(typeId: 4)
class FoodLogEntry extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final DateTime timestamp;
  @HiveField(2)
  final List<FoodItem> items;
  @HiveField(3)
  final double totalKaloriKkal;
  @HiveField(4)
  final double totalGulaGram;
  @HiveField(5)
  final String catatan;
  @HiveField(6)
  final String? cacheKey;

  FoodLogEntry({
    required this.id,
    required this.timestamp,
    required this.items,
    required this.totalKaloriKkal,
    required this.totalGulaGram,
    required this.catatan,
    this.cacheKey,
  });

  factory FoodLogEntry.fromJson(Map<String, dynamic> json) => FoodLogEntry(
        id: json['id'] as String? ?? DateTime.now().toIso8601String(),
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : DateTime.now(),
        items: (json['items'] as List<dynamic>)
            .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalKaloriKkal: (json['total_kalori_kkal'] as num).toDouble(),
        totalGulaGram: (json['total_gula_gram'] as num).toDouble(),
        catatan: json['catatan'] as String? ?? '',
        cacheKey: json['cacheKey'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
        'total_kalori_kkal': totalKaloriKkal,
        'total_gula_gram': totalGulaGram,
        'catatan': catatan,
        'cacheKey': cacheKey,
      };
}
