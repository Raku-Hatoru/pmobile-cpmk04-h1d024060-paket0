import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/controllers/booking_list_controller.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/models/booking.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/models/dosen.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/services/auth_service.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/app/services/booking_service.dart';

class _FakeAuthService extends AuthService {
  _FakeAuthService() : super(isSupabaseReady: false);

  @override
  bool get isLoggedIn => true;

  @override
  String? get currentUserEmail => 'mhs@unsoed.ac.id';
}

class _FakePaginatedBookingRepository implements BookingRepository {
  _FakePaginatedBookingRepository(this.allItems);

  final List<Booking> allItems;
  final List<({String? search, int from, int to})> calls = [];
  bool throwOffline = false;

  @override
  Future<List<Booking>> getBookings({
    String? search,
    int from = 0,
    int to = 9,
  }) async {
    calls.add((search: search, from: from, to: to));
    if (throwOffline) {
      throw const SocketException('No internet');
    }
    final keyword = (search ?? '').trim().toLowerCase();
    final filtered = keyword.isEmpty
        ? allItems
        : allItems
            .where((b) => b.topik.toLowerCase().contains(keyword))
            .toList();
    if (from >= filtered.length) return [];
    final end = (to + 1).clamp(0, filtered.length);
    return filtered.sublist(from, end);
  }

  @override
  Future<Booking?> getBookingById(int id) async => null;

  @override
  Future<Booking> createBooking({
    required int dosenId,
    required DateTime tanggal,
    required String sesi,
    required String topik,
  }) =>
      throw UnimplementedError();

  @override
  Future<Booking> updateBooking({
    required int id,
    required int dosenId,
    required DateTime tanggal,
    required String sesi,
    required String topik,
  }) =>
      throw UnimplementedError();

  @override
  Future<Booking> cancelBooking(int id) => throw UnimplementedError();

  @override
  Future<void> deleteBooking(int id) => throw UnimplementedError();

  @override
  Future<List<String>> getSesiTerisi({
    required int dosenId,
    required DateTime tanggal,
  }) async =>
      const [];
}

List<Booking> _buildBookings(int count) {
  return List.generate(count, (i) {
    final id = i + 1;
    return Booking(
      id: id,
      userId: 'user-1',
      dosenId: 1,
      tanggal: DateTime(2026, 12, 14).add(Duration(days: i % 5)),
      sesi: BookingConstants.sesiTersedia[i % 4],
      topik: id == 12
          ? 'Topik khusus skripsi bagian akhir'
          : 'Konsultasi topik ke-$id',
      status: BookingConstants.statusMenunggu,
      dosen: const Dosen(
        id: 1,
        nama: 'Dr. Ahmad Fauzi, M.Kom.',
        kode: 'DSN01',
        bidang: 'RPL',
      ),
    );
  });
}

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  test('BookingService.escapeLikePattern meng-escape %, _, dan backslash', () {
    expect(BookingService.escapeLikePattern('100% bab_1'), r'100\% bab\_1');
    expect(BookingService.escapeLikePattern(r'a\b_c%'), r'a\\b\_c\%');
  });

  test('Paginasi memuat 10 item per halaman dan refresh reset ke halaman 1',
      () async {
    final repo = _FakePaginatedBookingRepository(_buildBookings(12));
    final controller = BookingListController(
      bookingRepository: repo,
      authService: _FakeAuthService(),
    );

    controller.onInit();
    await Future<void>.delayed(Duration.zero);

    expect(controller.bookings.length, 10);
    expect(controller.hasMore.value, isTrue);
    expect(repo.calls.last, (search: '', from: 0, to: 9));

    await controller.loadMore();
    expect(controller.bookings.length, 12);
    expect(controller.hasMore.value, isFalse);
    expect(repo.calls.last, (search: '', from: 10, to: 19));

    await controller.refreshBookings();
    expect(controller.bookings.length, 10);
    expect(controller.hasMore.value, isTrue);
    expect(repo.calls.last, (search: '', from: 0, to: 9));

    controller.onClose();
  });

  test('Pencarian debounce 400 ms memanggil repository dan menangani error offline',
      () async {
    final repo = _FakePaginatedBookingRepository(_buildBookings(12));
    final controller = BookingListController(
      bookingRepository: repo,
      authService: _FakeAuthService(),
    );

    controller.onInit();
    await Future<void>.delayed(Duration.zero);

    controller.onSearchChanged('khusus');
    expect(repo.calls.length, 1);

    await Future<void>.delayed(const Duration(milliseconds: 450));
    expect(repo.calls.length, 2);
    expect(repo.calls.last.search, 'khusus');
    expect(controller.bookings.length, 1);
    expect(controller.bookings.first.id, 12);

    repo.throwOffline = true;
    controller.clearSearch();
    await Future<void>.delayed(Duration.zero);

    expect(controller.bookings, isEmpty);
    expect(
      controller.errorMessage.value,
      'Tidak ada koneksi internet. Coba lagi',
    );

    controller.onClose();
  });
}
