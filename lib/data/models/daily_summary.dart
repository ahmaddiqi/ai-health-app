class DailySummary {
  final DateTime date;
  final double totalKaloriKkal;
  final double totalGulaGram;
  final double batasGulaGram;
  final int foodLogCount;
  final String? faceAnalysisRisiko;

  const DailySummary({
    required this.date,
    required this.totalKaloriKkal,
    required this.totalGulaGram,
    required this.batasGulaGram,
    required this.foodLogCount,
    this.faceAnalysisRisiko,
  });

  double get gulaPercentage =>
      batasGulaGram > 0 ? (totalGulaGram / batasGulaGram).clamp(0.0, 1.0) : 0;

  bool get isOverLimit => totalGulaGram > batasGulaGram;

  factory DailySummary.fromJson(Map<String, dynamic> json) => DailySummary(
        date: DateTime.parse(json['date'] as String),
        totalKaloriKkal: (json['totalKaloriKkal'] as num).toDouble(),
        totalGulaGram: (json['totalGulaGram'] as num).toDouble(),
        batasGulaGram: (json['batasGulaGram'] as num).toDouble(),
        foodLogCount: json['foodLogCount'] as int,
        faceAnalysisRisiko: json['faceAnalysisRisiko'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'totalKaloriKkal': totalKaloriKkal,
        'totalGulaGram': totalGulaGram,
        'batasGulaGram': batasGulaGram,
        'foodLogCount': foodLogCount,
        'faceAnalysisRisiko': faceAnalysisRisiko,
      };
}
