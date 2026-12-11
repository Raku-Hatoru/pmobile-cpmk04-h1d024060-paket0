import 'package:get/get.dart';

import '../controllers/booking_detail_controller.dart';
import '../services/booking_service.dart';

/// Binding untuk menyediakan repository dan controller halaman detail booking.
class BookingDetailBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<BookingRepository>()) {
      Get.lazyPut<BookingRepository>(() => BookingService(), fenix: true);
    }
    Get.lazyPut<BookingDetailController>(() => BookingDetailController());
  }
}
