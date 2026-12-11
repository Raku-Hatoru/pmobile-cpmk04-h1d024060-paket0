import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/routes/app_routes.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/services/auth_service.dart';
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

void main() {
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

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    expect(find.text('Booking Konsultasi Dosen'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(Get.currentRoute, Routes.login);
  });

  testWidgets('Dengan sesi aktif langsung masuk ke daftar tanpa login', (
    WidgetTester tester,
  ) async {
    Get.put<AuthService>(
      _FakeAuthService(loggedIn: true, email: 'mhs@unsoed.ac.id'),
      permanent: true,
    );

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    expect(find.text('Daftar Booking'), findsOneWidget);
    expect(find.text('mhs@unsoed.ac.id'), findsOneWidget);
    expect(Get.currentRoute, Routes.bookings);
  });

  testWidgets('Login, navigasi ke register, dan logout berjalan lancar', (
    WidgetTester tester,
  ) async {
    final fakeAuth = _FakeAuthService(loggedIn: false)
      ..failInvalidCredentials = true;
    Get.put<AuthService>(fakeAuth, permanent: true);

    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    // Coba pindah ke halaman register dan kembali ke login.
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.register);
    expect(find.text('Buat Akun Baru'), findsOneWidget);

    await tester.tap(find.text('Sudah punya akun? Masuk'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.login);

    // Isi form login dengan kredensial salah.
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

    // Login berhasil dan diarahkan ke /bookings, lalu logout kembali ke /login.
    fakeAuth.failInvalidCredentials = false;
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.bookings);
    expect(find.text('Daftar Booking'), findsOneWidget);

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
    expect(find.text('baru@unsoed.ac.id'), findsOneWidget);
    expect(fakeAuth.isLoggedIn, isTrue);
  });
}
