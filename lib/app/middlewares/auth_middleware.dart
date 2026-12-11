import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';

/// Middleware untuk memastikan hanya user yang sudah login bisa mengakses route terlindungi.
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    // Memeriksa status sesi melalui AuthService, bukan memanggil Supabase langsung.
    final auth = Get.find<AuthService>();
    return auth.isLoggedIn ? null : const RouteSettings(name: Routes.login);
  }
}

/// Middleware untuk halaman autentikasi agar user yang sudah login langsung diarahkan ke daftar.
class GuestMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthService>();
    return auth.isLoggedIn ? const RouteSettings(name: Routes.bookings) : null;
  }
}
