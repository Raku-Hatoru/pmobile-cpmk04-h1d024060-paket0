import 'package:flutter_test/flutter_test.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/models/dosen.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/utils/validators.dart';

void main() {
  group('Validators.topik', () {
    test('menolak topik kurang dari 5 karakter setelah trim', () {
      expect(Validators.topik('   '), 'Topik wajib diisi');
      expect(Validators.topik('  abcd  '), 'Topik minimal 5 karakter');
    });

    test('menerima topik tepat 5 dan 100 karakter setelah trim', () {
      expect(Validators.topik('  abcde  '), isNull);
      expect(Validators.topik('a' * 100), isNull);
    });

    test('menolak topik lebih dari 100 karakter', () {
      expect(Validators.topik('a' * 101), 'Topik maksimal 100 karakter');
    });
  });

  group('Validators.tanggal', () {
    final rabu = DateTime(2026, 12, 16);

    test('menolak tanggal kosong, akhir pekan, dan masa lalu', () {
      expect(Validators.tanggal(null, today: rabu), 'Tanggal wajib dipilih');
      expect(
        Validators.tanggal(DateTime(2026, 12, 19), today: rabu),
        'Tanggal harus hari kerja (Senin sampai Jumat)',
      );
      expect(
        Validators.tanggal(DateTime(2026, 12, 20), today: rabu),
        'Tanggal harus hari kerja (Senin sampai Jumat)',
      );
      expect(
        Validators.tanggal(DateTime(2026, 12, 15), today: rabu),
        'Tanggal tidak boleh di masa lalu',
      );
    });

    test('menerima hari ini jika hari kerja dan hari kerja mendatang', () {
      expect(Validators.tanggal(rabu, today: rabu), isNull);
      expect(Validators.tanggal(DateTime(2026, 12, 17), today: rabu), isNull);
    });
  });

  group('Validators.sesi & Validators.dosen', () {
    test('menolak sesi di luar daftar dan menerima sesi valid', () {
      expect(Validators.sesi(null), 'Sesi wajib dipilih');
      expect(Validators.sesi('09.00'), 'Sesi tidak valid');
      expect(Validators.sesi('08.00'), isNull);
      expect(Validators.sesi('15.00'), isNull);
    });

    test('menolak dosen null dan menerima dosen terpilih', () {
      expect(Validators.dosen(null), 'Dosen wajib dipilih');
      expect(
        Validators.dosen(
          const Dosen(
            id: 1,
            nama: 'Dr. Ahmad Fauzi, M.Kom.',
            kode: 'DSN01',
            bidang: 'RPL',
          ),
        ),
        isNull,
      );
    });
  });
}
