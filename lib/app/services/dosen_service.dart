import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/dosen.dart';

/// Kontrak repository dosen agar controller mudah diuji dengan implementasi palsu.
abstract class DosenRepository {
  Future<List<Dosen>> getAllDosen();
}

/// Service Supabase untuk membaca daftar referensi dosen.
/// Hanya lapisan service yang mengakses `Supabase.instance.client`.
class DosenService implements DosenRepository {
  SupabaseClient get _client => Supabase.instance.client;

  @override
  Future<List<Dosen>> getAllDosen() async {
    final rows = await _client
        .from('dosen')
        .select()
        .order('nama', ascending: true);

    return rows.map((row) => Dosen.fromJson(row)).toList();
  }
}
