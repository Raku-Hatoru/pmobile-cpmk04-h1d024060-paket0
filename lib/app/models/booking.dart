import '../utils/formatters.dart';
import 'dosen.dart';

/// Konstanta status dan sesi konsultasi yang sesuai constraint database.
abstract class BookingConstants {
  static const List<String> sesiTersedia = [
    '08.00',
    '10.00',
    '13.00',
    '15.00',
  ];

  static const String statusMenunggu = 'menunggu';
  static const String statusDikonfirmasi = 'dikonfirmasi';
  static const String statusSelesai = 'selesai';
  static const String statusBatal = 'batal';

  static const List<String> statusSemua = [
    statusMenunggu,
    statusDikonfirmasi,
    statusSelesai,
    statusBatal,
  ];
}

/// Model data booking konsultasi dosen dari tabel `public.booking`.
class Booking {
  const Booking({
    required this.id,
    required this.userId,
    required this.dosenId,
    required this.tanggal,
    required this.sesi,
    required this.topik,
    required this.status,
    this.createdAt,
    this.dosen,
  });

  final int id;
  final String userId;
  final int dosenId;
  final DateTime tanggal;
  final String sesi;
  final String topik;
  final String status;
  final DateTime? createdAt;
  final Dosen? dosen;

  /// Apakah booking masih berstatus `menunggu` sehingga boleh diubah atau dibatalkan.
  bool get dapatDiubah => status == BookingConstants.statusMenunggu;

  /// Apakah booking boleh dihapus oleh mahasiswa (`menunggu` atau `batal`).
  bool get dapatDihapus =>
      status == BookingConstants.statusMenunggu ||
      status == BookingConstants.statusBatal;

  /// Membentuk [Booking] dari JSON Supabase, termasuk objek `dosen` bersarang jika tersedia.
  factory Booking.fromJson(Map<String, dynamic> json) {
    final rawDate = DateTime.parse(json['tanggal'].toString());
    final dateOnly = DateTime(rawDate.year, rawDate.month, rawDate.day);

    final rawDosen = json['dosen'];
    Dosen? parsedDosen;
    if (rawDosen is Map<String, dynamic>) {
      parsedDosen = Dosen.fromJson(rawDosen);
    } else if (rawDosen is Map) {
      parsedDosen = Dosen.fromJson(Map<String, dynamic>.from(rawDosen));
    }

    return Booking(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as String?) ?? '',
      dosenId: (json['dosen_id'] as num).toInt(),
      tanggal: dateOnly,
      sesi: (json['sesi'] as String?) ?? '',
      topik: (json['topik'] as String?) ?? '',
      status: (json['status'] as String?) ?? BookingConstants.statusMenunggu,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      dosen: parsedDosen,
    );
  }

  /// Serialisasi lengkap model termasuk relasi `dosen` bersarang bila ada.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'dosen_id': dosenId,
      'tanggal': Formatters.toApiDate(tanggal),
      'sesi': sesi,
      'topik': topik,
      'status': status,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (dosen != null) 'dosen': dosen!.toJson(),
    };
  }

  /// Payload kolom yang boleh ditulis oleh klien saat insert/update ke Supabase.
  Map<String, dynamic> toPayloadJson() {
    return {
      'dosen_id': dosenId,
      'tanggal': Formatters.toApiDate(tanggal),
      'sesi': sesi,
      'topik': topik.trim(),
    };
  }

  Booking copyWith({
    int? id,
    String? userId,
    int? dosenId,
    DateTime? tanggal,
    String? sesi,
    String? topik,
    String? status,
    DateTime? createdAt,
    Dosen? dosen,
  }) {
    return Booking(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      dosenId: dosenId ?? this.dosenId,
      tanggal: tanggal ?? this.tanggal,
      sesi: sesi ?? this.sesi,
      topik: topik ?? this.topik,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      dosen: dosen ?? this.dosen,
    );
  }
}
