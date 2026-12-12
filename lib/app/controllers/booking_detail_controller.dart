import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/booking.dart';
import '../services/booking_service.dart';
import '../utils/error_mapper.dart';
import 'booking_list_controller.dart';

/// Controller untuk halaman detail booking konsultasi.
class BookingDetailController extends GetxController {
  BookingDetailController({BookingRepository? bookingRepository})
      : _bookingRepository = bookingRepository ?? Get.find<BookingRepository>();

  final BookingRepository _bookingRepository;

  final Rxn<Booking> booking = Rxn<Booking>();
  final isLoading = true.obs;
  final isActionLoading = false.obs;
  final errorMessage = ''.obs;

  late final int bookingId;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is Booking) {
      booking.value = arg;
      bookingId = arg.id;
    } else {
      bookingId = int.tryParse(Get.parameters['id'] ?? '') ?? 0;
    }
    fetchDetail();
  }

  /// Memuat ulang detail booking terbaru dari repository berdasarkan [bookingId].
  Future<void> fetchDetail() async {
    if (bookingId <= 0) {
      errorMessage.value = 'ID booking tidak valid';
      isLoading.value = false;
      return;
    }

    if (booking.value == null) {
      isLoading.value = true;
    }
    errorMessage.value = '';
    try {
      final result = await _bookingRepository.getBookingById(bookingId);
      if (result == null) {
        booking.value = null;
        errorMessage.value = 'Data booking tidak ditemukan';
      } else {
        booking.value = result;
      }
    } catch (error) {
      if (booking.value == null) {
        errorMessage.value = ErrorMapper.map(error);
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Mengubah status booking ke `batal` (hanya valid dari `menunggu`).
  Future<bool> cancelCurrentBooking() async {
    final current = booking.value;
    if (current == null || !current.dapatDiubah) {
      _showSnackbar(
        'Aksi Ditolak',
        'Hanya booking berstatus menunggu yang dapat dibatalkan',
        isError: true,
      );
      return false;
    }

    isActionLoading.value = true;
    try {
      final updated = await _bookingRepository.cancelBooking(current.id);
      booking.value = updated;
      if (Get.isRegistered<BookingListController>()) {
        final listController = Get.find<BookingListController>();
        listController.upsertBookingLocally(updated);
        unawaited(listController.refreshBookings());
      }
      _showSnackbar('Berhasil', 'Booking berhasil dibatalkan', isError: false);
      return true;
    } catch (error) {
      _showSnackbar('Gagal Membatalkan', ErrorMapper.map(error), isError: true);
      return false;
    } finally {
      isActionLoading.value = false;
    }
  }

  /// Menghapus booking (berlaku untuk status `menunggu` atau `batal`).
  Future<bool> deleteCurrentBooking() async {
    final current = booking.value;
    if (current == null || !current.dapatDihapus) {
      _showSnackbar(
        'Aksi Ditolak',
        'Booking ini tidak dapat dihapus',
        isError: true,
      );
      return false;
    }

    isActionLoading.value = true;
    try {
      await _bookingRepository.deleteBooking(current.id);
      if (Get.isRegistered<BookingListController>()) {
        final listController = Get.find<BookingListController>();
        listController.removeBookingLocally(current.id);
        unawaited(listController.refreshBookings());
      }
      if (Get.key.currentState?.canPop() == true) {
        Get.back<bool>(result: true);
      }
      _showSnackbar('Berhasil', 'Booking berhasil dihapus', isError: false);
      return true;
    } catch (error) {
      _showSnackbar('Gagal Menghapus', ErrorMapper.map(error), isError: true);
      return false;
    } finally {
      isActionLoading.value = false;
    }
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
