import '../models/booking.dart';
import '../models/dosen.dart';
import 'formatters.dart';

/// Kumpulan fungsi validasi form berbahasa Indonesia sesuai constraint database.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  /// Validasi format email pada form login/register.
  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email wajib diisi';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  /// Validasi password minimal 6 karakter.
  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'Password wajib diisi';
    }
    if (text.length < 6) {
      return 'Password minimal 6 karakter';
    }
    return null;
  }

  /// Validasi konfirmasi password harus sama dengan [password].
  static String? confirmPassword(String? value, String password) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'Konfirmasi password wajib diisi';
    }
    if (text != password) {
      return 'Konfirmasi password tidak sama';
    }
    return null;
  }

  /// Validasi pilihan dosen wajib terisi.
  static String? dosen(Dosen? value) {
    if (value == null) {
      return 'Dosen wajib dipilih';
    }
    return null;
  }

  /// Validasi tanggal konsultasi: wajib, hari kerja Senin–Jumat, dan tidak di masa lalu.
  static String? tanggal(DateTime? value, {DateTime? today}) {
    if (value == null) {
      return 'Tanggal wajib dipilih';
    }
    final dateOnly = DateTime(value.year, value.month, value.day);
    if (dateOnly.weekday < DateTime.monday ||
        dateOnly.weekday > DateTime.friday) {
      return 'Tanggal harus hari kerja (Senin sampai Jumat)';
    }
    final referenceToday = today != null
        ? DateTime(today.year, today.month, today.day)
        : Formatters.wibToday();
    if (dateOnly.isBefore(referenceToday)) {
      return 'Tanggal tidak boleh di masa lalu';
    }
    return null;
  }

  /// Validasi sesi konsultasi wajib berasal dari daftar sesi yang diizinkan.
  static String? sesi(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Sesi wajib dipilih';
    }
    if (!BookingConstants.sesiTersedia.contains(trimmed)) {
      return 'Sesi tidak valid';
    }
    return null;
  }

  /// Validasi topik konsultasi wajib 5–100 karakter setelah di-trim.
  static String? topik(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Topik wajib diisi';
    }
    if (trimmed.length < 5) {
      return 'Topik minimal 5 karakter';
    }
    if (trimmed.length > 100) {
      return 'Topik maksimal 100 karakter';
    }
    return null;
  }
}
