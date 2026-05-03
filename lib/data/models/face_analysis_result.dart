import 'package:hive_flutter/hive_flutter.dart';
part 'face_analysis_result.g.dart';

enum RisikoLevel { sehat, indikasiAwal, perluKonsultasi }

@HiveType(typeId: 2)
class FaceAnalysisResult extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final DateTime timestamp;
  @HiveField(2)
  final int risikoIndex;
  @HiveField(3)
  final String alasanSingkat;
  @HiveField(4)
  final List<String> saran;
  @HiveField(5)
  final Map<String, String> indikator;
  @HiveField(6)
  final String? cacheKey;

  FaceAnalysisResult({
    required this.id,
    required this.timestamp,
    required this.risikoIndex,
    required this.alasanSingkat,
    required this.saran,
    required this.indikator,
    this.cacheKey,
  });

  RisikoLevel get risiko => RisikoLevel.values[risikoIndex];

  factory FaceAnalysisResult.fromJson(Map<String, dynamic> json) {
    final risikoStr = json['skor_risiko'] as String? ?? 'sehat';
    final risikoIndex = switch (risikoStr) {
      'indikasi_awal' => 1,
      'perlu_konsultasi' => 2,
      _ => 0,
    };
    return FaceAnalysisResult(
      id: json['id'] as String? ?? DateTime.now().toIso8601String(),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      risikoIndex: risikoIndex,
      alasanSingkat: json['alasan_singkat'] as String? ?? '',
      saran: (json['saran'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      indikator: (json['indikator'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v as String)) ??
          {},
      cacheKey: json['cacheKey'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'skor_risiko': switch (risiko) {
          RisikoLevel.sehat => 'sehat',
          RisikoLevel.indikasiAwal => 'indikasi_awal',
          RisikoLevel.perluKonsultasi => 'perlu_konsultasi',
        },
        'alasan_singkat': alasanSingkat,
        'saran': saran,
        'indikator': indikator,
        'cacheKey': cacheKey,
      };
}
