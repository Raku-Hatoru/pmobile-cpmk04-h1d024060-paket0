/// Kumpulan fungsi validasi form berbahasa Indonesia.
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
}
