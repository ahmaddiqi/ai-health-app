class FoodItem {
  final String nama;
  final double porsiGram;
  final double kaloriKkal;
  final double gulaGram;

  const FoodItem({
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
