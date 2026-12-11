import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/booking.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/booking_service.dart';
import '../utils/error_mapper.dart';

/// Controller untuk halaman daftar booking konsultasi.
class BookingListController extends GetxController {
  BookingListController({
    BookingRepository? bookingRepository,
    AuthService? authService,
  })  : _bookingRepository = bookingRepository ?? Get.find<BookingRepository>(),
        _authService = authService ?? Get.find<AuthService>();

  final BookingRepository _bookingRepository;
  final AuthService _authService;

  final bookings = <Booking>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  String? get currentUserEmail => _authService.currentUserEmail;

  @override
  void onInit() {
    super.onInit();
    fetchBookings();
  }

  /// Memuat daftar booking milik user yang sedang login.
  Future<void> fetchBookings({bool showLoading = true}) async {
    if (showLoading || bookings.isEmpty) {
      isLoading.value = true;
    }
    errorMessage.value = '';
    try {
      final items = await _bookingRepository.getBookings();
      bookings.assignAll(items);
    } catch (error) {
      final message = ErrorMapper.map(error);
      if (bookings.isEmpty) {
        errorMessage.value = message;
      } else {
        _showSnackbar('Gagal Memuat Ulang', message, isError: true);
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh daftar lewat pull-to-refresh tanpa mengosongkan tampilan lebih dulu.
  Future<void> refreshBookings() => fetchBookings(showLoading: false);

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
