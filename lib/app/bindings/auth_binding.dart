import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

/// Binding untuk menyediakan AuthController secara lazy pada halaman autentikasi.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
  }
}
