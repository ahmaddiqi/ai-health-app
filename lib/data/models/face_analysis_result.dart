enum RisikoLevel { sehat, indikasiAwal, perluKonsultasi }

class FaceAnalysisResult {
  final String id;
  final DateTime timestamp;
  final RisikoLevel risiko;
  final String alasanSingkat;
  final List<String> saran;
  final Map<String, String> indikator;
  final String? cacheKey;

  const FaceAnalysisResult({
    required this.id,
    required this.timestamp,
    required this.risiko,
    required this.alasanSingkat,
    required this.saran,
    required this.indikator,
    this.cacheKey,
  });

  factory FaceAnalysisResult.fromJson(Map<String, dynamic> json) {
    final risikoStr = json['skor_risiko'] as String? ?? 'sehat';
    final risiko = switch (risikoStr) {
      'indikasi_awal' => RisikoLevel.indikasiAwal,
      'perlu_konsultasi' => RisikoLevel.perluKonsultasi,
      _ => RisikoLevel.sehat,
    };
    return FaceAnalysisResult(
      id: json['id'] as String? ?? DateTime.now().toIso8601String(),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      risiko: risiko,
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
