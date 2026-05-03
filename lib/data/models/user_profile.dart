class UserProfile {
  final String userId;
  final String nama;
  final int usia;
  final double batasGulaHarianGram;

  const UserProfile({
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
