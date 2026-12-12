import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/booking.dart';
import '../utils/formatters.dart';

/// Kontrak repository booking agar controller dapat diuji dengan repository palsu.
abstract class BookingRepository {
  Future<List<Booking>> getBookings();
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
}

/// Service Supabase untuk operasi data pada tabel `public.booking`.
/// Hanya lapisan service yang mengakses `Supabase.instance.client`.
class BookingService implements BookingRepository {
  SupabaseClient get _client => Supabase.instance.client;

  @override
  Future<List<Booking>> getBookings() async {
    // Satu query relasi untuk mengambil data booking sekaligus nama & kode dosen.
    final rows = await _client
        .from('booking')
        .select('*, dosen(nama, kode)')
        .order('tanggal', ascending: false)
        .order('sesi', ascending: true);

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
}
