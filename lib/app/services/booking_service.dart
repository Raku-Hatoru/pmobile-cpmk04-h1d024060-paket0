import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/booking.dart';
import '../utils/formatters.dart';

/// Kontrak repository booking agar controller dapat diuji dengan repository palsu.
abstract class BookingRepository {
  Future<List<Booking>> getBookings({
    String? search,
    int from = 0,
    int to = 9,
  });
  Future<Booking?> getBookingById(int id);
  Future<Booking> createBooking({
    required int dosenId,
    required DateTime tanggal,
    required String sesi,
    required String topik,
  });
  Future<Booking> updateBooking({
    required int id,
    required int dosenId,
    required DateTime tanggal,
    required String sesi,
    required String topik,
  });
  Future<Booking> cancelBooking(int id);
  Future<void> deleteBooking(int id);
  Future<List<String>> getSesiTerisi({
    required int dosenId,
    required DateTime tanggal,
  });
}

/// Service Supabase untuk operasi data pada tabel `public.booking`.
/// Hanya lapisan service yang mengakses `Supabase.instance.client`.
class BookingService implements BookingRepository {
  SupabaseClient get _client => Supabase.instance.client;

  /// Meng-escape karakter wildcard `%`, `_`, dan `\` sebelum dipakai di `.ilike()`.
  static String escapeLikePattern(String input) {
    return input
        .trim()
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
  }

  @override
  Future<List<Booking>> getBookings({
    String? search,
    int from = 0,
    int to = 9,
  }) async {
    // Satu query relasi untuk mengambil data booking sekaligus nama & kode dosen.
    var query = _client.from('booking').select('*, dosen(nama, kode)');

    final keyword = search?.trim() ?? '';
    if (keyword.isNotEmpty) {
      final escaped = escapeLikePattern(keyword);
      query = query.ilike('topik', '%$escaped%');
    }

    final rows = await query
        .order('tanggal', ascending: false)
        .order('sesi', ascending: true)
        .order('id', ascending: false)
        .range(from, to);

    return rows.map((row) => Booking.fromJson(row)).toList();
  }

  @override
  Future<Booking?> getBookingById(int id) async {
    final row = await _client
        .from('booking')
        .select('*, dosen(nama, kode, bidang)')
        .eq('id', id)
        .maybeSingle();

    if (row == null) return null;
    return Booking.fromJson(row);
  }

  @override
  Future<Booking> createBooking({
    required int dosenId,
    required DateTime tanggal,
    required String sesi,
    required String topik,
  }) async {
    final payload = {
      'dosen_id': dosenId,
      'tanggal': Formatters.toApiDate(tanggal),
      'sesi': sesi,
      'topik': topik.trim(),
    };

    final row = await _client
        .from('booking')
        .insert(payload)
        .select('*, dosen(nama, kode)')
        .single();

    return Booking.fromJson(row);
  }

  @override
  Future<Booking> updateBooking({
    required int id,
    required int dosenId,
    required DateTime tanggal,
    required String sesi,
    required String topik,
  }) async {
    final payload = {
      'dosen_id': dosenId,
      'tanggal': Formatters.toApiDate(tanggal),
      'sesi': sesi,
      'topik': topik.trim(),
    };

    final row = await _client
        .from('booking')
        .update(payload)
        .eq('id', id)
        .select('*, dosen(nama, kode)')
        .maybeSingle();

    // Jika tidak ada baris yang terubah karena policy RLS menolak status selain 'menunggu'.
    if (row == null) {
      throw const PostgrestException(
        message: 'Booking tidak dapat diubah karena status bukan menunggu',
        code: '42501',
      );
    }

    return Booking.fromJson(row);
  }

  @override
  Future<Booking> cancelBooking(int id) async {
    final row = await _client
        .from('booking')
        .update({'status': BookingConstants.statusBatal})
        .eq('id', id)
        .select('*, dosen(nama, kode, bidang)')
        .maybeSingle();

    if (row == null) {
      throw const PostgrestException(
        message: 'Booking tidak dapat dibatalkan karena status bukan menunggu',
        code: '42501',
      );
    }

    return Booking.fromJson(row);
  }

  @override
  Future<void> deleteBooking(int id) async {
    final row = await _client
        .from('booking')
        .delete()
        .eq('id', id)
        .select('id')
        .maybeSingle();

    if (row == null) {
      throw const PostgrestException(
        message: 'Booking tidak dapat dihapus',
        code: '42501',
      );
    }
  }

  @override
  Future<List<String>> getSesiTerisi({
    required int dosenId,
    required DateTime tanggal,
  }) async {
    // Memanggil fungsi SECURITY DEFINER `sesi_terisi` lewat RPC agar slot terisi
    // milik mahasiswa lain tetap terdeteksi tanpa membuka data booking mereka (RLS).
    final result = await _client.rpc<dynamic>(
      'sesi_terisi',
      params: {
        'p_dosen_id': dosenId,
        'p_tanggal': Formatters.toApiDate(tanggal),
      },
    );

    if (result is! List) return const [];
    return result
        .map((row) {
          if (row is Map) {
            return row['sesi']?.toString() ?? '';
          }
          return row?.toString() ?? '';
        })
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
