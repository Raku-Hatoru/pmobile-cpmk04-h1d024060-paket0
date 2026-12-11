import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/models/booking.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/models/dosen.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/routes/app_routes.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/services/auth_service.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/services/booking_service.dart';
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

class _FakeBookingRepository implements BookingRepository {
  _FakeBookingRepository([List<Booking>? initial]) : items = initial ?? [];

  List<Booking> items;

  @override
  Future<List<Booking>> getBookings() async => items;

  @override
  Future<Booking?> getBookingById(int id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}

List<Booking> _sampleBookings() {
  return [
    Booking(
      id: 1,
      userId: 'user-1',
      dosenId: 1,
      tanggal: DateTime(2026, 12, 14),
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
      tanggal: DateTime(2026, 12, 15),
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

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    expect(find.text('Booking Konsultasi Dosen'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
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

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    expect(Get.currentRoute, Routes.bookings);
    expect(find.text('Daftar Booking'), findsOneWidget);
    expect(find.text('Dr. Ahmad Fauzi, M.Kom.'), findsOneWidget);
    expect(find.text('Menunggu'), findsOneWidget);
    expect(find.text('Dikonfirmasi'), findsOneWidget);

    // Buka detail booking berstatus menunggu -> tombol Ubah, Batalkan, Hapus tampil.
    await tester.tap(find.text('Bimbingan bab 1 proposal skripsi'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Booking'), findsOneWidget);
    expect(find.text('Ubah Booking'), findsOneWidget);
    expect(find.text('Batalkan Booking'), findsOneWidget);
    expect(find.text('Hapus Booking'), findsOneWidget);

    // Kembali ke daftar lalu buka detail booking berstatus dikonfirmasi -> tombol aksi disembunyikan.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Diskusi model klasifikasi gambar'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Booking'), findsOneWidget);
    expect(find.text('Ubah Booking'), findsNothing);
    expect(find.text('Batalkan Booking'), findsNothing);
    expect(find.text('Hapus Booking'), findsNothing);
  });

  testWidgets('Login, navigasi ke register, dan logout berjalan lancar', (
    WidgetTester tester,
  ) async {
    final fakeAuth = _FakeAuthService(loggedIn: false)
      ..failInvalidCredentials = true;
    Get.put<AuthService>(fakeAuth, permanent: true);
    Get.put<BookingRepository>(_FakeBookingRepository(), permanent: true);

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
    expect(find.text('Belum ada booking konsultasi'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.login);
    expect(fakeAuth.isLoggedIn, isFalse);
  });

  testWidgets('Registrasi akun baru langsung masuk ke daftar booking', (
    WidgetTester tester,
  ) async {
    final fakeAuth = _FakeAuthService(loggedIn: false);
    Get.put<AuthService>(fakeAuth, permanent: true);
    Get.put<BookingRepository>(_FakeBookingRepository(), permanent: true);

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'baru@unsoed.ac.id',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'rahasia123');
    await tester.enterText(find.byType(TextFormField).at(2), 'rahasia123');
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, Routes.bookings);
    expect(fakeAuth.isLoggedIn, isTrue);
  });
}
