import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/booking.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/booking_service.dart';
import '../utils/error_mapper.dart';

/// Controller untuk halaman daftar booking (pencarian server, paginasi, refresh).
class BookingListController extends GetxController {
  BookingListController({
    BookingRepository? bookingRepository,
    AuthService? authService,
  })  : _bookingRepository = bookingRepository ?? Get.find<BookingRepository>(),
        _authService = authService ?? Get.find<AuthService>();

  static const int pageSize = 10;

  final BookingRepository _bookingRepository;
  final AuthService _authService;

  final searchController = TextEditingController();
  final scrollController = ScrollController();

  final bookings = <Booking>[].obs;
  final isLoading = true.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;
  final errorMessage = ''.obs;
  final refreshErrorMessage = ''.obs;
  final loadMoreErrorMessage = ''.obs;
  final searchQuery = ''.obs;

  Timer? _debounceTimer;
  int _fetchVersion = 0;

  String? get currentUserEmail => _authService.currentUserEmail;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    fetchBookings();
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    searchController.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      loadMore();
    }
  }

  /// Memicu pencarian server dengan debounce 400 ms saat input berubah.
  void onSearchChanged(String value) {
    searchQuery.value = value;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      fetchBookings();
    });
  }

  /// Menghapus kata kunci pencarian dan langsung memuat ulang halaman pertama.
  void clearSearch() {
    _debounceTimer?.cancel();
    searchController.clear();
    searchQuery.value = '';
    fetchBookings();
  }

  /// Memuat halaman pertama (10 data) sesuai kata kunci pencarian aktif.
  Future<void> fetchBookings({bool showLoading = true}) async {
    final requestVersion = ++_fetchVersion;
    if (showLoading) {
      isLoading.value = true;
      bookings.clear();
    }
    errorMessage.value = '';
    refreshErrorMessage.value = '';
    loadMoreErrorMessage.value = '';
    hasMore.value = true;

    try {
      final items = await _bookingRepository.getBookings(
        search: searchQuery.value,
        from: 0,
        to: pageSize - 1,
      );
      if (requestVersion != _fetchVersion) return;

      bookings.assignAll(items);
      hasMore.value = items.length >= pageSize;
    } catch (error) {
      if (requestVersion != _fetchVersion) return;
      final message = ErrorMapper.map(error);
      if (bookings.isEmpty) {
        errorMessage.value = message;
      } else {
        refreshErrorMessage.value = message;
      }
    } finally {
      if (requestVersion == _fetchVersion) {
        isLoading.value = false;
      }
    }
  }

  /// Memuat halaman berikutnya saat pengguna scroll mendekati akhir daftar.
  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;

    final requestVersion = _fetchVersion;
    isLoadingMore.value = true;
    loadMoreErrorMessage.value = '';

    try {
      final from = bookings.length;
      final to = from + pageSize - 1;
      final items = await _bookingRepository.getBookings(
        search: searchQuery.value,
        from: from,
        to: to,
      );
      if (requestVersion != _fetchVersion) return;

      final existingIds = bookings.map((b) => b.id).toSet();
      bookings.addAll(items.where((b) => !existingIds.contains(b.id)));
      hasMore.value = items.length >= pageSize;
    } catch (error) {
      if (requestVersion != _fetchVersion) return;
      loadMoreErrorMessage.value = ErrorMapper.map(error);
    } finally {
      if (requestVersion == _fetchVersion) {
        isLoadingMore.value = false;
      }
    }
  }

  /// Pull-to-refresh kembali ke halaman pertama.
  Future<void> refreshBookings() => fetchBookings(showLoading: false);

  /// Memperbarui satu item di list secara lokal setelah aksi ubah/batal.
  void upsertBookingLocally(Booking updated) {
    final idx = bookings.indexWhere((b) => b.id == updated.id);
    if (idx != -1) {
      bookings[idx] = updated;
    }
  }

  /// Menghapus item di list secara lokal setelah aksi hapus.
  void removeBookingLocally(int id) {
    bookings.removeWhere((b) => b.id == id);
  }

  /// Menghapus sesi dan kembali ke halaman login.
  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (error) {
      if (_authService.isLoggedIn) {
        _showSnackbar('Logout Gagal', ErrorMapper.map(error), isError: true);
        return;
      }
    }

    _showSnackbar('Berhasil', 'Kamu telah keluar dari akun', isError: false);
    Get.offAllNamed(Routes.login);
  }

  void _showSnackbar(
    String title,
    String message, {
    required bool isError,
  }) {
    if (Get.overlayContext == null) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      backgroundColor: isError ? Colors.red.shade50 : Colors.green.shade50,
      colorText: isError ? Colors.red.shade900 : Colors.green.shade900,
    );
  }
}
