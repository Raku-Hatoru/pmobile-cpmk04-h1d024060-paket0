import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/booking.dart';
import '../models/dosen.dart';
import '../services/booking_service.dart';
import '../services/dosen_service.dart';
import '../utils/error_mapper.dart';
import '../utils/formatters.dart';
import 'booking_detail_controller.dart';
import 'booking_list_controller.dart';

/// Controller untuk form tambah dan ubah booking konsultasi.
class BookingFormController extends GetxController {
  BookingFormController({
    BookingRepository? bookingRepository,
    DosenRepository? dosenRepository,
    this.initialBooking,
    this.editingBookingId,
  })  : _bookingRepository = bookingRepository ?? Get.find<BookingRepository>(),
        _dosenRepository = dosenRepository ?? Get.find<DosenRepository>();

  final BookingRepository _bookingRepository;
  final DosenRepository _dosenRepository;
  final Booking? initialBooking;
  final int? editingBookingId;

  final topikController = TextEditingController();

  final dosenList = <Dosen>[].obs;
  final sesiTerisi = <String>[].obs;
  final isLoadingInit = true.obs;
  final isLoadingSesi = false.obs;
  final isSubmitting = false.obs;
  final initErrorMessage = ''.obs;
  final sesiErrorMessage = ''.obs;
  final submitErrorMessage = ''.obs;

  final selectedDosenId = RxnInt();
  final selectedTanggal = Rxn<DateTime>();
  final selectedSesi = RxnString();
  final existingBooking = Rxn<Booking>();

  int? _targetId;
  int _sesiRequestVersion = 0;

  bool get isEditMode => _targetId != null || existingBooking.value != null;

  bool get isEditable =>
      !isEditMode || (existingBooking.value?.dapatDiubah ?? false);

  Dosen? get selectedDosen {
    final id = selectedDosenId.value;
    if (id == null) return null;
    for (final dosen in dosenList) {
      if (dosen.id == id) return dosen;
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    final arg = initialBooking ?? Get.arguments;
    if (arg is Booking) {
      existingBooking.value = arg;
      _targetId = arg.id;
      _applyBookingFields(arg);
    } else {
      _targetId = editingBookingId ?? int.tryParse(Get.parameters['id'] ?? '');
    }
    loadInitialData();
  }

  @override
  void onClose() {
    topikController.dispose();
    super.onClose();
  }

  void _applyBookingFields(Booking booking) {
    selectedDosenId.value = booking.dosenId;
    selectedTanggal.value = booking.tanggal;
    selectedSesi.value = booking.sesi;
    topikController.text = booking.topik;
  }

  /// Memuat daftar dosen serta data booking jika sedang dalam mode ubah.
  Future<void> loadInitialData() async {
    isLoadingInit.value = true;
    initErrorMessage.value = '';
    try {
      final loadedDosen = await _dosenRepository.getAllDosen();
      dosenList.assignAll(loadedDosen);

      if (_targetId != null) {
        final detail = await _bookingRepository.getBookingById(_targetId!);
        if (detail == null) {
          initErrorMessage.value = 'Data booking tidak ditemukan';
          return;
        }
        existingBooking.value = detail;
        if (topikController.text.isEmpty) {
          _applyBookingFields(detail);
        } else {
          selectedDosenId.value ??= detail.dosenId;
          selectedTanggal.value ??= detail.tanggal;
          selectedSesi.value ??= detail.sesi;
        }
      }
    } catch (error) {
      initErrorMessage.value = ErrorMapper.map(error);
    } finally {
      isLoadingInit.value = false;
    }

    if (initErrorMessage.value.isEmpty &&
        selectedDosenId.value != null &&
        selectedTanggal.value != null) {
      await loadSesiTerisi();
    }
  }

  /// Mengembalikan true bila [sesi] merupakan slot milik booking yang sedang diedit
  /// pada dosen dan tanggal yang sama, sehingga tetap boleh dipilih.
  bool _isOwnExistingSlot(String sesi) {
    final existing = existingBooking.value;
    final dosenId = selectedDosenId.value;
    final tanggal = selectedTanggal.value;
    if (existing == null || dosenId == null || tanggal == null) {
      return false;
    }
    final sameDate = existing.tanggal.year == tanggal.year &&
        existing.tanggal.month == tanggal.month &&
        existing.tanggal.day == tanggal.day;
    return existing.dosenId == dosenId && sameDate && existing.sesi == sesi;
  }

  /// Memanggil `rpc('sesi_terisi')` untuk menonaktifkan sesi yang sudah dipesan.
  Future<void> loadSesiTerisi() async {
    final dosenId = selectedDosenId.value;
    final tanggal = selectedTanggal.value;
    if (dosenId == null || tanggal == null) {
      sesiTerisi.clear();
      sesiErrorMessage.value = '';
      isLoadingSesi.value = false;
      return;
    }

    final requestVersion = ++_sesiRequestVersion;
    isLoadingSesi.value = true;
    sesiErrorMessage.value = '';
    try {
      final occupied = await _bookingRepository.getSesiTerisi(
        dosenId: dosenId,
        tanggal: tanggal,
      );
      if (requestVersion != _sesiRequestVersion) return;

      final disabled = occupied.where((s) => !_isOwnExistingSlot(s)).toList();
      sesiTerisi.assignAll(disabled);

      final current = selectedSesi.value;
      if (current != null && disabled.contains(current)) {
        selectedSesi.value = null;
      }
    } catch (error) {
      if (requestVersion != _sesiRequestVersion) return;
      sesiErrorMessage.value = ErrorMapper.map(error);
    } finally {
      if (requestVersion == _sesiRequestVersion) {
        isLoadingSesi.value = false;
      }
    }
  }

  void setDosen(int? dosenId) {
    selectedDosenId.value = dosenId;
    clearSubmitError();
    loadSesiTerisi();
  }

  void setTanggal(DateTime tanggal) {
    selectedTanggal.value = DateTime(tanggal.year, tanggal.month, tanggal.day);
    clearSubmitError();
    loadSesiTerisi();
  }

  void setSesi(String sesi) {
    if (sesiTerisi.contains(sesi)) return;
    selectedSesi.value = sesi;
    clearSubmitError();
  }

  void clearSubmitError() {
    if (submitErrorMessage.value.isNotEmpty) {
      submitErrorMessage.value = '';
    }
  }

  /// Menyimpan booking baru atau perubahan booking berstatus `menunggu`.
  Future<bool> submit() async {
    if (!isEditable) {
      final statusLabel =
          Formatters.formatStatus(existingBooking.value?.status ?? '');
      submitErrorMessage.value =
          'Booking dengan status $statusLabel tidak dapat diubah';
      _showSnackbar('Tidak Dapat Diubah', submitErrorMessage.value,
          isError: true);
      return false;
    }

    final dosenId = selectedDosenId.value;
    final tanggal = selectedTanggal.value;
    final sesi = selectedSesi.value;
    if (dosenId == null || tanggal == null || sesi == null) {
      return false;
    }

    isSubmitting.value = true;
    submitErrorMessage.value = '';
    try {
      final Booking saved;
      final isUpdating = isEditMode;
      if (isUpdating) {
        final id = existingBooking.value?.id ?? _targetId!;
        saved = await _bookingRepository.updateBooking(
          id: id,
          dosenId: dosenId,
          tanggal: tanggal,
          sesi: sesi,
          topik: topikController.text,
        );
      } else {
        saved = await _bookingRepository.createBooking(
          dosenId: dosenId,
          tanggal: tanggal,
          sesi: sesi,
          topik: topikController.text,
        );
      }

      if (Get.isRegistered<BookingListController>()) {
        unawaited(Get.find<BookingListController>().refreshBookings());
      }
      if (Get.isRegistered<BookingDetailController>()) {
        Get.find<BookingDetailController>().booking.value = saved;
      }

      if (Get.key.currentState?.canPop() == true) {
        Get.back<Booking>(result: saved);
      }

      _showSnackbar(
        'Berhasil',
        isUpdating
            ? 'Booking berhasil diperbarui'
            : 'Booking berhasil dibuat',
        isError: false,
      );
      return true;
    } catch (error) {
      final message = ErrorMapper.map(error);
      submitErrorMessage.value = message;
      // Bila terjadi bentrok (23505), muat ulang daftar sesi terisi dari server.
      if (ErrorMapper.isDuplicateSlot(error)) {
        await loadSesiTerisi();
      }
      _showSnackbar('Gagal Menyimpan', message, isError: true);
      return false;
    } finally {
      isSubmitting.value = false;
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
