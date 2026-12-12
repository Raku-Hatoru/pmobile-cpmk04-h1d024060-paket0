import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/controllers/booking_form_controller.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/models/booking.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/models/dosen.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/services/booking_service.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/services/dosen_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeDosenRepository implements DosenRepository {
  @override
  Future<List<Dosen>> getAllDosen() async => const [
        Dosen(
          id: 1,
          nama: 'Dr. Ahmad Fauzi, M.Kom.',
          kode: 'DSN01',
          bidang: 'RPL',
        ),
        Dosen(
          id: 2,
          nama: 'Ir. Ratna Sari, M.T.',
          kode: 'DSN02',
          bidang: 'AI',
        ),
      ];
}

class _FakeConflictBookingRepository implements BookingRepository {
  List<String> occupiedSessions = ['08.00'];
  int getSesiTerisiCount = 0;
  bool throwDuplicateOnCreate = false;

  @override
  Future<List<String>> getSesiTerisi({
    required int dosenId,
    required DateTime tanggal,
  }) async {
    getSesiTerisiCount++;
    return List<String>.from(occupiedSessions);
  }

  @override
  Future<Booking> createBooking({
    required int dosenId,
    required DateTime tanggal,
    required String sesi,
    required String topik,
  }) async {
    if (throwDuplicateOnCreate) {
      occupiedSessions = ['08.00', sesi];
      throw const PostgrestException(
        message: 'duplicate key value violates unique constraint "booking_slot_unik"',
        code: '23505',
      );
    }
    return Booking(
      id: 99,
      userId: 'user-1',
      dosenId: dosenId,
      tanggal: tanggal,
      sesi: sesi,
      topik: topik,
      status: BookingConstants.statusMenunggu,
    );
  }

  @override
  Future<Booking?> getBookingById(int id) async => Booking(
        id: id,
        userId: 'user-1',
        dosenId: 1,
        tanggal: DateTime(2026, 12, 14),
        sesi: '08.00',
        topik: 'Topik awal bimbingan',
        status: BookingConstants.statusMenunggu,
      );

  @override
  Future<List<Booking>> getBookings({
    String? search,
    int from = 0,
    int to = 9,
  }) async =>
      const [];

  @override
  Future<Booking> updateBooking({
    required int id,
    required int dosenId,
    required DateTime tanggal,
    required String sesi,
    required String topik,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Booking> cancelBooking(int id) => throw UnimplementedError();

  @override
  Future<void> deleteBooking(int id) => throw UnimplementedError();
}

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  test(
      'Error 23505 menghasilkan pesan bentrok dan memuat ulang sesi terisi dari server',
      () async {
    final repo = _FakeConflictBookingRepository()
      ..occupiedSessions = ['08.00']
      ..throwDuplicateOnCreate = true;

    final controller = BookingFormController(
      bookingRepository: repo,
      dosenRepository: _FakeDosenRepository(),
    );

    controller.onInit();
    await Future<void>.delayed(Duration.zero);

    controller.setDosen(1);
    controller.setTanggal(DateTime(2026, 12, 14));
    await Future<void>.delayed(Duration.zero);

    expect(repo.getSesiTerisiCount, 1);
    expect(controller.sesiTerisi, ['08.00']);

    controller.setSesi('10.00');
    controller.topikController.text = 'Konsultasi skripsi bab 2';

    final ok = await controller.submit();
    expect(ok, isFalse);
    expect(
      controller.submitErrorMessage.value,
      'Sesi sudah dipesan mahasiswa lain',
    );
    expect(repo.getSesiTerisiCount, 2);
    expect(controller.sesiTerisi, containsAll(['08.00', '10.00']));
    expect(controller.selectedSesi.value, isNull);

    controller.onClose();
  });

  test('Mode ubah tetap mengizinkan sesi milik booking itu sendiri dipilih',
      () async {
    final repo = _FakeConflictBookingRepository()
      ..occupiedSessions = ['08.00', '13.00'];

    final existing = Booking(
      id: 7,
      userId: 'user-1',
      dosenId: 1,
      tanggal: DateTime(2026, 12, 14),
      sesi: '08.00',
      topik: 'Topik awal bimbingan',
      status: BookingConstants.statusMenunggu,
    );

    final controller = BookingFormController(
      bookingRepository: repo,
      dosenRepository: _FakeDosenRepository(),
      initialBooking: existing,
    );

    controller.onInit();
    await Future<void>.delayed(Duration.zero);

    // Sesi 08.00 milik sendiri tidak masuk sesiTerisi, sedangkan 13.00 dinonaktifkan.
    expect(controller.sesiTerisi, ['13.00']);
    expect(controller.selectedSesi.value, '08.00');

    // Jika ganti tanggal ke tanggal lain, 08.00 yang terisi di tanggal baru ikut nonaktif.
    controller.setTanggal(DateTime(2026, 12, 15));
    await Future<void>.delayed(Duration.zero);
    expect(controller.sesiTerisi, ['08.00', '13.00']);
    expect(controller.selectedSesi.value, isNull);

    controller.onClose();
  });
}
