import 'package:get/get.dart';

import '../models/booking.dart';
import '../services/booking_service.dart';
import '../utils/error_mapper.dart';

/// Controller untuk halaman detail booking konsultasi.
class BookingDetailController extends GetxController {
  BookingDetailController({BookingRepository? bookingRepository})
      : _bookingRepository = bookingRepository ?? Get.find<BookingRepository>();

  final BookingRepository _bookingRepository;

  final Rxn<Booking> booking = Rxn<Booking>();
  final isLoading = true.obs;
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
}
