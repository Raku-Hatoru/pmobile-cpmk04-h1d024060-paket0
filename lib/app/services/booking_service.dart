import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/booking.dart';

/// Kontrak repository booking agar controller dapat diuji dengan repository palsu.
abstract class BookingRepository {
  Future<List<Booking>> getBookings();
  Future<Booking?> getBookingById(int id);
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
}
