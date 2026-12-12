import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Memetakan exception dari Supabase, Auth, maupun jaringan ke pesan berbahasa Indonesia.
class ErrorMapper {
  ErrorMapper._();

  /// Bernilai true jika error berasal dari unique constraint anti-bentrok (`23505`).
  static bool isDuplicateSlot(Object error) {
    return error is PostgrestException && error.code == '23505';
  }

  /// Mengubah [error] menjadi pesan yang ramah bagi pengguna.
  static String map(Object error) {
    if (error is PostgrestException) {
      return _mapPostgrest(error);
    }
    if (error is AuthException) {
      return _mapAuth(error);
    }
    if (error is SocketException ||
        error is ClientException ||
        error is TimeoutException) {
      return 'Tidak ada koneksi internet. Coba lagi';
    }
    return 'Terjadi kesalahan. Coba lagi';
  }

  static String _mapPostgrest(PostgrestException error) {
    switch (error.code) {
      case '23505':
        return 'Sesi sudah dipesan mahasiswa lain';
      case '23514':
        return 'Data tidak memenuhi aturan. Periksa tanggal, sesi, dan topik';
      case '23503':
        return 'Dosen tidak ditemukan';
      case '42501':
        return 'Kamu tidak berhak melakukan aksi ini';
      case 'P0001':
        final message = error.message.trim();
        return message.isNotEmpty ? message : 'Terjadi kesalahan. Coba lagi';
      default:
        return 'Terjadi kesalahan. Coba lagi';
    }
  }

  static String _mapAuth(AuthException error) {
    if (error is AuthRetryableFetchException) {
      // Gotrue membungkus kegagalan koneksi (SocketException/ClientException) tanpa statusCode.
      if (error.statusCode == null) {
        return 'Tidak ada koneksi internet. Coba lagi';
      }
      return 'Terjadi kesalahan. Coba lagi';
    }

    final code = error.code?.toLowerCase();
    final msg = error.message.toLowerCase();

    if (error is AuthWeakPasswordException ||
        code == 'weak_password' ||
        msg.contains('password should be at least') ||
        msg.contains('weak password')) {
      return 'Password minimal 6 karakter';
    }
    if (code == 'invalid_credentials' ||
        msg.contains('invalid login credentials') ||
        msg.contains('invalid credentials')) {
      return 'Email atau password salah';
    }
    if (code == 'user_already_exists' ||
        code == 'email_exists' ||
        msg.contains('already registered') ||
        msg.contains('already exists')) {
      return 'Email sudah terdaftar';
    }
    if (code == 'email_not_confirmed' ||
        msg.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Matikan Confirm email di Supabase lalu login';
    }
    if (code == 'validation_failed' && msg.contains('email')) {
      return 'Format email tidak valid';
    }
    if (msg.contains('konfigurasi supabase')) {
      return error.message;
    }

    return 'Terjadi kesalahan. Coba lagi';
  }
}
