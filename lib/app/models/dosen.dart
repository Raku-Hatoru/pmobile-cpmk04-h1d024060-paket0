/// Model referensi dosen dari tabel `public.dosen`.
class Dosen {
  const Dosen({
    required this.id,
    required this.nama,
    required this.kode,
    required this.bidang,
    this.createdAt,
  });

  final int id;
  final String nama;
  final String kode;
  final String bidang;
  final DateTime? createdAt;

  /// Membentuk objek [Dosen] dari map JSON (mendukung hasil join parsial seperti `dosen(nama, kode)`).
  factory Dosen.fromJson(Map<String, dynamic> json) {
    return Dosen(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nama: (json['nama'] as String?) ?? '',
      kode: (json['kode'] as String?) ?? '',
      bidang: (json['bidang'] as String?) ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'kode': kode,
      'bidang': bidang,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  Dosen copyWith({
    int? id,
    String? nama,
    String? kode,
    String? bidang,
    DateTime? createdAt,
  }) {
    return Dosen(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kode: kode ?? this.kode,
      bidang: bidang ?? this.bidang,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
