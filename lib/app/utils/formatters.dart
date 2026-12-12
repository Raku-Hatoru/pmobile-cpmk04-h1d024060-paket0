import 'package:intl/intl.dart';

/// Kumpulan helper pemformatan tanggal, waktu, dan label status berbahasa Indonesia.
class Formatters {
  Formatters._();

  /// Mengembalikan tanggal hari ini menurut zona waktu WIB (UTC+7).
  static DateTime wibToday([DateTime? now]) {
    final wibNow = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 7));
    return DateTime(wibNow.year, wibNow.month, wibNow.day);
  }

  /// Mengembalikan hari kerja terdekat (>= [from]) untuk initialDate DatePicker.
  static DateTime nearestWeekday(DateTime from) {
    var date = DateTime(from.year, from.month, from.day);
    while (date.weekday > DateTime.friday) {
      date = date.add(const Duration(days: 1));
    }
    return date;
  }

  /// Format tanggal ISO (`YYYY-MM-DD`) untuk query/payload Supabase.
  static String toApiDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Format tanggal lengkap, misalnya `Senin, 14 Desember 2026`.
  static String formatTanggal(DateTime date) {
    return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
  }

  /// Format tanggal ringkas untuk kartu daftar, misalnya `Sen, 14 Des 2026`.
  static String formatTanggalSingkat(DateTime date) {
    return DateFormat('EEE, d MMM yyyy', 'id_ID').format(date);
  }

  /// Format timestamp lokal Indonesia, misalnya `14 Des 2026, 09.30 WIB`.
  static String formatTanggalWaktu(DateTime? dateTime) {
    if (dateTime == null) return '-';
    final local = dateTime.toLocal();
    final formatted = DateFormat('d MMM yyyy, HH.mm', 'id_ID').format(local);
    return '$formatted WIB';
  }

  /// Mengubah nilai status dari database menjadi label tampilan yang rapi.
  static String formatStatus(String status) {
    switch (status) {
      case 'menunggu':
        return 'Menunggu';
      case 'dikonfirmasi':
        return 'Dikonfirmasi';
      case 'selesai':
        return 'Selesai';
      case 'batal':
        return 'Batal';
      default:
        return status;
    }
  }
}
