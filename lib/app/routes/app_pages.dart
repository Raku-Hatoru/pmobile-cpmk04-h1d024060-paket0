import 'package:get/get.dart';

import '../views/home_view.dart';
import 'app_routes.dart';

/// Daftar route dan konfigurasi halaman awal aplikasi.
class AppPages {
  static const String initial = Routes.home;

  static final List<GetPage<dynamic>> pages = [
    GetPage<dynamic>(
      name: Routes.home,
      page: () => const HomeView(),
    ),
  ];
}
