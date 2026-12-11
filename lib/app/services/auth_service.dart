import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Layanan autentikasi yang membungkus akses ke Supabase Auth.
/// Hanya lapisan service yang boleh mengakses `Supabase.instance.client`.
class AuthService extends GetxService {
  AuthService({this.isSupabaseReady = true});

  final bool isSupabaseReady;

  SupabaseClient get _client => Supabase.instance.client;

  /// Bernilai true jika user sudah memiliki sesi aktif (termasuk hasil auto-login).
  bool get isLoggedIn =>
      isSupabaseReady && _client.auth.currentSession != null;

  String? get currentUserId =>
      isSupabaseReady ? _client.auth.currentUser?.id : null;

  String? get currentUserEmail =>
      isSupabaseReady ? _client.auth.currentUser?.email : null;

  /// Masuk dengan email dan password yang terdaftar.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    _ensureSupabaseReady();
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Mendaftarkan akun baru dengan email dan password.
  Future<void> register({
    required String email,
    required String password,
  }) async {
    _ensureSupabaseReady();
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
    );

    // Pastikan sesi langsung terbentuk (Confirm email di Supabase harus dimatikan).
    if (response.session == null) {
      throw const AuthException(
        'Email belum dikonfirmasi',
        code: 'email_not_confirmed',
      );
    }
  }

  /// Menghapus sesi user dari perangkat.
  Future<void> logout() async {
    if (!isSupabaseReady) return;
    await _client.auth.signOut();
  }

  void _ensureSupabaseReady() {
    if (!isSupabaseReady) {
      throw const AuthException(
        'Konfigurasi Supabase di .env belum diisi',
      );
    }
  }
}
