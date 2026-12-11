import 'package:get/get.dart';

import '../bindings/auth_binding.dart';
import '../middlewares/auth_middleware.dart';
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
      binding: AuthBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
