import 'package:get/get.dart';

import '../controllers/booking_form_controller.dart';
import '../services/booking_service.dart';
import '../services/dosen_service.dart';

/// Binding untuk form tambah dan ubah booking.
class BookingFormBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<BookingRepository>()) {
      Get.lazyPut<BookingRepository>(() => BookingService(), fenix: true);
    }
    if (!Get.isRegistered<DosenRepository>()) {
      Get.lazyPut<DosenRepository>(() => DosenService(), fenix: true);
    }
    Get.lazyPut<BookingFormController>(() => BookingFormController());
  }
}
