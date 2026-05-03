import 'package:hive_flutter/hive_flutter.dart';
part 'user_profile.g.dart';

@HiveType(typeId: 1)
class UserProfile extends HiveObject {
  @HiveField(0)
  final String userId;
  @HiveField(1)
  final String nama;
  @HiveField(2)
  final int usia;
  @HiveField(3)
  final double batasGulaHarianGram;

  UserProfile({
    required this.userId,
    required this.nama,
    required this.usia,
    this.batasGulaHarianGram = 50.0,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        userId: json['userId'] as String,
        nama: json['nama'] as String,
        usia: json['usia'] as int,
        batasGulaHarianGram: (json['batasGulaHarianGram'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'nama': nama,
        'usia': usia,
        'batasGulaHarianGram': batasGulaHarianGram,
      };
}
