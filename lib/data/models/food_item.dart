import 'package:hive_flutter/hive_flutter.dart';
part 'food_item.g.dart';

@HiveType(typeId: 3)
class FoodItem extends HiveObject {
  @HiveField(0)
  final String nama;
  @HiveField(1)
  final double porsiGram;
  @HiveField(2)
  final double kaloriKkal;
  @HiveField(3)
  final double gulaGram;

  FoodItem({
    required this.nama,
    required this.porsiGram,
    required this.kaloriKkal,
    required this.gulaGram,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
        nama: json['nama'] as String,
        porsiGram: (json['porsi_gram'] as num).toDouble(),
        kaloriKkal: (json['kalori_kkal'] as num).toDouble(),
        gulaGram: (json['gula_gram'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'porsi_gram': porsiGram,
        'kalori_kkal': kaloriKkal,
        'gula_gram': gulaGram,
      };
}
