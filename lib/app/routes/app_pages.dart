import 'package:get/get.dart';

import '../bindings/auth_binding.dart';
import '../bindings/booking_detail_binding.dart';
import '../bindings/booking_form_binding.dart';
import '../bindings/booking_list_binding.dart';
import '../middlewares/auth_middleware.dart';
import '../views/booking_detail_view.dart';
import '../views/booking_form_view.dart';
import '../views/booking_list_view.dart';
import '../views/login_view.dart';
import '../views/register_view.dart';
import 'app_routes.dart';

/// Daftar named route, binding, dan middleware aplikasi.
class AppPages {
  static const String initial = Routes.bookings;

  static final List<GetPage<dynamic>> pages = [
    GetPage<dynamic>(
      name: Routes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
      middlewares: [GuestMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
      middlewares: [GuestMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.bookings,
      page: () => const BookingListView(),
      binding: BookingListBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // Route statis /bookings/new dan /bookings/:id/edit didaftarkan sebelum /bookings/:id.
    GetPage<dynamic>(
      name: Routes.bookingCreate,
      page: () => const BookingFormView(),
      binding: BookingFormBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.bookingEdit,
      page: () => const BookingFormView(),
      binding: BookingFormBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.bookingDetail,
      page: () => const BookingDetailView(),
      binding: BookingDetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
