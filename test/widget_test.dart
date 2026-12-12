import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/models/booking.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/models/dosen.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/routes/app_routes.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/services/auth_service.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/services/booking_service.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/services/dosen_service.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/utils/formatters.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthService extends AuthService {
  _FakeAuthService({this.loggedIn = false, this.email})
      : super(isSupabaseReady: false);

  bool loggedIn;
  String? email;
  bool failInvalidCredentials = false;

  @override
  bool get isLoggedIn => loggedIn;

  @override
  String? get currentUserEmail => email;

  @override
  Future<void> login({
    required String email,
    required String password,
  }) async {
    if (failInvalidCredentials) {
      throw const AuthException(
        'Invalid login credentials',
        code: 'invalid_credentials',
      );
    }
    loggedIn = true;
    this.email = email;
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    loggedIn = true;
    this.email = email;
  }

  @override
  Future<void> logout() async {
    loggedIn = false;
    email = null;
  }
}

class _FakeDosenRepository implements DosenRepository {
  @override
  Future<List<Dosen>> getAllDosen() async => const [
        Dosen(
          id: 1,
          nama: 'Dr. Ahmad Fauzi, M.Kom.',
          kode: 'DSN01',
          bidang: 'Rekayasa Perangkat Lunak',
        ),
        Dosen(
          id: 2,
          nama: 'Ir. Ratna Sari, M.T.',
          kode: 'DSN02',
          bidang: 'Kecerdasan Buatan',
        ),
      ];
}

class _FakeBookingRepository implements BookingRepository {
  _FakeBookingRepository([List<Booking>? initial])
      : items = List<Booking>.from(initial ?? []);

  final List<Booking> items;
  int _nextId = 100;
  bool throwOffline = false;
  bool throwDuplicateOnCreate = false;
  List<String> occupiedSessions = [];

  @override
  Future<List<String>> getSesiTerisi({
    required int dosenId,
    required DateTime tanggal,
  }) async {
    if (throwOffline) {
      throw const SocketException('No internet');
    }
    return List<String>.from(occupiedSessions);
  }

  @override
  Future<List<Booking>> getBookings({
    String? search,
    int from = 0,
    int to = 9,
  }) async {
    if (throwOffline) {
      throw const SocketException('No internet');
    }
    final keyword = (search ?? '').trim().toLowerCase();
    final filtered = keyword.isEmpty
        ? items
        : items.where((b) => b.topik.toLowerCase().contains(keyword)).toList();
    if (from >= filtered.length) return [];
    final end = (to + 1).clamp(0, filtered.length);
    return List<Booking>.from(filtered.sublist(from, end));
  }

  @override
  Future<Booking?> getBookingById(int id) async {
    if (throwOffline) {
      throw const SocketException('No internet');
    }
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<Booking> createBooking({
    required int dosenId,
    required DateTime tanggal,
    required String sesi,
    required String topik,
  }) async {
    if (throwDuplicateOnCreate) {
      occupiedSessions = [...occupiedSessions, sesi];
      throw const PostgrestException(
        message: 'duplicate',
        code: '23505',
      );
    }
    final created = Booking(
      id: _nextId++,
      userId: 'user-1',
      dosenId: dosenId,
      tanggal: tanggal,
      sesi: sesi,
      topik: topik,
      status: BookingConstants.statusMenunggu,
      createdAt: DateTime(2026, 12, 12, 14, 0),
      dosen: Dosen(
        id: dosenId,
        nama: dosenId == 1
            ? 'Dr. Ahmad Fauzi, M.Kom.'
            : 'Ir. Ratna Sari, M.T.',
        kode: dosenId == 1 ? 'DSN01' : 'DSN02',
        bidang: '',
      ),
    );
    items.insert(0, created);
    return created;
  }

  @override
  Future<Booking> updateBooking({
    required int id,
    required int dosenId,
    required DateTime tanggal,
    required String sesi,
    required String topik,
  }) async {
    final idx = items.indexWhere((e) => e.id == id);
    final updated = items[idx].copyWith(
      dosenId: dosenId,
      tanggal: tanggal,
      sesi: sesi,
      topik: topik,
    );
    items[idx] = updated;
    return updated;
  }

  @override
  Future<Booking> cancelBooking(int id) async {
    final idx = items.indexWhere((e) => e.id == id);
    final updated = items[idx].copyWith(status: BookingConstants.statusBatal);
    items[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteBooking(int id) async {
    items.removeWhere((e) => e.id == id);
  }
}

List<Booking> _sampleBookings() {
  final nextMon = Formatters.nearestWeekday(
    Formatters.wibToday().add(const Duration(days: 2)),
  );
  return [
    Booking(
      id: 1,
      userId: 'user-1',
      dosenId: 1,
      tanggal: nextMon,
      sesi: '08.00',
      topik: 'Bimbingan bab 1 proposal skripsi',
      status: BookingConstants.statusMenunggu,
      createdAt: DateTime(2026, 12, 11, 10, 0),
      dosen: const Dosen(
        id: 1,
        nama: 'Dr. Ahmad Fauzi, M.Kom.',
        kode: 'DSN01',
        bidang: 'Rekayasa Perangkat Lunak',
      ),
    ),
    Booking(
      id: 2,
      userId: 'user-1',
      dosenId: 2,
      tanggal: nextMon.add(const Duration(days: 1)),
      sesi: '10.00',
      topik: 'Diskusi model klasifikasi gambar',
      status: BookingConstants.statusDikonfirmasi,
      createdAt: DateTime(2026, 12, 10, 9, 0),
      dosen: const Dosen(
        id: 2,
        nama: 'Ir. Ratna Sari, M.T.',
        kode: 'DSN02',
        bidang: 'Kecerdasan Buatan',
      ),
    ),
  ];
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Tanpa sesi diarahkan ke halaman login oleh AuthMiddleware', (
    WidgetTester tester,
  ) async {
    Get.put<AuthService>(_FakeAuthService(loggedIn: false), permanent: true);
    Get.put<BookingRepository>(_FakeBookingRepository(), permanent: true);
    Get.put<DosenRepository>(_FakeDosenRepository(), permanent: true);

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    expect(find.text('Booking Konsultasi Dosen'), findsOneWidget);
    expect(Get.currentRoute, Routes.login);
  });

  testWidgets(
      'Dengan sesi aktif langsung menampilkan daftar booking dan bisa buka detail',
      (WidgetTester tester) async {
    Get.put<AuthService>(
      _FakeAuthService(loggedIn: true, email: 'mhs@unsoed.ac.id'),
      permanent: true,
    );
    Get.put<BookingRepository>(
      _FakeBookingRepository(_sampleBookings()),
      permanent: true,
    );
    Get.put<DosenRepository>(_FakeDosenRepository(), permanent: true);

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    expect(Get.currentRoute, Routes.bookings);
    expect(find.text('Daftar Booking'), findsOneWidget);

    await tester.tap(find.text('Bimbingan bab 1 proposal skripsi'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Booking'), findsOneWidget);
    expect(find.text('Ubah Booking'), findsOneWidget);
    expect(find.text('Batalkan Booking'), findsOneWidget);
    expect(find.text('Hapus Booking'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Diskusi model klasifikasi gambar'));
    await tester.pumpAndSettle();
    expect(find.text('Ubah Booking'), findsNothing);
    expect(find.text('Batalkan Booking'), findsNothing);
    expect(find.text('Hapus Booking'), findsNothing);
  });

  testWidgets('Batalkan dan hapus booking lewat Get.dialog dan Get.snackbar', (
    WidgetTester tester,
  ) async {
    final repo = _FakeBookingRepository(_sampleBookings());
    Get.put<AuthService>(
      _FakeAuthService(loggedIn: true, email: 'mhs@unsoed.ac.id'),
      permanent: true,
    );
    Get.put<BookingRepository>(repo, permanent: true);
    Get.put<DosenRepository>(_FakeDosenRepository(), permanent: true);

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bimbingan bab 1 proposal skripsi'));
    await tester.pumpAndSettle();

    // Batalkan booking lewat dialog konfirmasi.
    await tester.ensureVisible(find.text('Batalkan Booking'));
    await tester.tap(find.text('Batalkan Booking'));
    await tester.pumpAndSettle();
    expect(find.text('Batalkan Booking?'), findsOneWidget);

    await tester.tap(find.text('Ya, Batalkan'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(repo.items.first.status, BookingConstants.statusBatal);
    expect(find.text('Ubah Booking'), findsNothing);
    expect(find.text('Hapus Booking'), findsOneWidget);

    // Hapus booking berstatus batal lewat dialog konfirmasi.
    await tester.ensureVisible(find.text('Hapus Booking'));
    await tester.tap(find.text('Hapus Booking'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Booking?'), findsOneWidget);

    await tester.tap(find.text('Ya, Hapus'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, Routes.bookings);
    expect(find.text('Bimbingan bab 1 proposal skripsi'), findsNothing);
  });

  testWidgets(
      'Pencarian server dengan debounce, paginasi, dan error offline dengan Coba Lagi',
      (WidgetTester tester) async {
    final many = List.generate(
      12,
      (i) => Booking(
        id: i + 1,
        userId: 'user-1',
        dosenId: 1,
        tanggal: DateTime(2026, 12, 14).add(Duration(days: i % 5)),
        sesi: BookingConstants.sesiTersedia[i % 4],
        topik: i == 11 ? 'Topik akhir unik' : 'Topik konsultasi ${i + 1}',
        status: BookingConstants.statusMenunggu,
        dosen: const Dosen(
          id: 1,
          nama: 'Dr. Ahmad Fauzi, M.Kom.',
          kode: 'DSN01',
          bidang: 'RPL',
        ),
      ),
    );
    final repo = _FakeBookingRepository(many);
    Get.put<AuthService>(
      _FakeAuthService(loggedIn: true, email: 'mhs@unsoed.ac.id'),
      permanent: true,
    );
    Get.put<BookingRepository>(repo, permanent: true);
    Get.put<DosenRepository>(_FakeDosenRepository(), permanent: true);

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    // Awal hanya 10 data dimuat, scroll ke bawah memicu paginasi halaman ke-2 (item ke-12).
    expect(find.text('Topik akhir unik'), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Topik akhir unik'), findsOneWidget);

    // Cari topik dengan debounce 400 ms.
    await tester.enterText(find.byType(TextField), 'akhir unik');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(find.text('Topik akhir unik'), findsOneWidget);
    expect(find.text('Topik konsultasi 1'), findsNothing);

    // Uji error offline + tombol Coba Lagi.
    repo.throwOffline = true;
    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada koneksi internet. Coba lagi'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);

    repo.throwOffline = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Topik konsultasi 1'), findsOneWidget);
  });

  testWidgets('Tambah booking memvalidasi form lalu menyimpan dan kembali', (
    WidgetTester tester,
  ) async {
    Get.put<AuthService>(
      _FakeAuthService(loggedIn: true, email: 'mhs@unsoed.ac.id'),
      permanent: true,
    );
    Get.put<BookingRepository>(_FakeBookingRepository(), permanent: true);
    Get.put<DosenRepository>(_FakeDosenRepository(), permanent: true);

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.bookingCreate);

    await tester.ensureVisible(find.text('Simpan Booking'));
    await tester.tap(find.text('Simpan Booking'));
    await tester.pumpAndSettle();
    expect(find.text('Dosen wajib dipilih'), findsOneWidget);
    expect(find.text('Tanggal wajib dipilih'), findsOneWidget);
    expect(find.text('Sesi wajib dipilih'), findsOneWidget);
    expect(find.text('Topik wajib diisi'), findsOneWidget);

    await tester.ensureVisible(find.byType(DropdownButtonFormField<int>));
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dr. Ahmad Fauzi, M.Kom. (DSN01)').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pilih tanggal konsultasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('10.00 WIB'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).last,
      'Konsultasi rancangan bab 3',
    );

    await tester.ensureVisible(find.text('Simpan Booking'));
    await tester.tap(find.text('Simpan Booking'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, Routes.bookings);
    expect(find.text('Konsultasi rancangan bab 3'), findsOneWidget);
  });

  testWidgets(
      'Form menampilkan sesi terisi nonaktif dan menangani error bentrok 23505',
      (WidgetTester tester) async {
    final repo = _FakeBookingRepository()
      ..occupiedSessions = ['13.00']
      ..throwDuplicateOnCreate = true;
    Get.put<AuthService>(
      _FakeAuthService(loggedIn: true, email: 'mhs@unsoed.ac.id'),
      permanent: true,
    );
    Get.put<BookingRepository>(repo, permanent: true);
    Get.put<DosenRepository>(_FakeDosenRepository(), permanent: true);

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(DropdownButtonFormField<int>));
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dr. Ahmad Fauzi, M.Kom. (DSN01)').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pilih tanggal konsultasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    // Sesi 13.00 tampil nonaktif dengan label (Terisi) dan tidak bisa dipilih.
    expect(find.text('13.00 WIB (Terisi)'), findsOneWidget);
    await tester.tap(find.text('13.00 WIB (Terisi)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('10.00 WIB'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).last,
      'Konsultasi bentrok sesi',
    );

    await tester.ensureVisible(find.text('Simpan Booking'));
    await tester.tap(find.text('Simpan Booking'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Sesi sudah dipesan mahasiswa lain'), findsWidgets);
    expect(find.text('10.00 WIB (Terisi)'), findsOneWidget);
  });

  testWidgets('Ubah booking hanya berlaku untuk status menunggu', (
    WidgetTester tester,
  ) async {
    final sample = _sampleBookings();
    Get.put<AuthService>(
      _FakeAuthService(loggedIn: true, email: 'mhs@unsoed.ac.id'),
      permanent: true,
    );
    Get.put<BookingRepository>(
      _FakeBookingRepository(sample),
      permanent: true,
    );
    Get.put<DosenRepository>(_FakeDosenRepository(), permanent: true);

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bimbingan bab 1 proposal skripsi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ubah Booking'));
    await tester.pumpAndSettle();

    expect(find.text('Ubah Booking'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).last,
      'Revisi bab 1 setelah seminar',
    );
    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Revisi bab 1 setelah seminar'), findsOneWidget);

    Get.toNamed(Routes.bookingEditPath(2));
    await tester.pumpAndSettle();
    expect(find.text('Booking Tidak Dapat Diubah'), findsOneWidget);
  });

  testWidgets('Login, navigasi ke register, dan logout berjalan lancar', (
    WidgetTester tester,
  ) async {
    final fakeAuth = _FakeAuthService(loggedIn: false)
      ..failInvalidCredentials = true;
    Get.put<AuthService>(fakeAuth, permanent: true);
    Get.put<BookingRepository>(_FakeBookingRepository(), permanent: true);
    Get.put<DosenRepository>(_FakeDosenRepository(), permanent: true);

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.register);

    await tester.tap(find.text('Sudah punya akun? Masuk'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.login);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'mhs@unsoed.ac.id',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'salah123');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Email atau password salah'), findsWidgets);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    fakeAuth.failInvalidCredentials = false;
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.bookings);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.login);
    expect(fakeAuth.isLoggedIn, isFalse);
  });
}
