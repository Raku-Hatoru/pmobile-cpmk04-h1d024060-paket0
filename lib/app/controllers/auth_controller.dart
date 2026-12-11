import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../utils/error_mapper.dart';

/// Controller autentikasi untuk menangani login, registrasi, dan logout.
class AuthController extends GetxController {
  AuthController({AuthService? authService})
      : _authService = authService ?? Get.find<AuthService>();

  final AuthService _authService;

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;

  String? get currentUserEmail => _authService.currentUserEmail;

  void togglePasswordVisibility() => obscurePassword.toggle();

  void toggleConfirmPasswordVisibility() => obscureConfirmPassword.toggle();

  void clearError() {
    if (errorMessage.value.isNotEmpty) {
      errorMessage.value = '';
    }
  }

  /// Proses masuk dengan email dan password, lalu mengarahkan ke daftar booking.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    errorMessage.value = '';
    isLoading.value = true;
    try {
      await _authService.login(email: email, password: password);
      Get.offAllNamed(Routes.bookings);
    } catch (error) {
      final message = ErrorMapper.map(error);
      errorMessage.value = message;
      _showFeedback('Login Gagal', message, isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  /// Proses pendaftaran akun baru, lalu mengarahkan ke daftar booking.
  Future<void> register({
    required String email,
    required String password,
  }) async {
    errorMessage.value = '';
    isLoading.value = true;
    try {
      await _authService.register(email: email, password: password);
      _showFeedback(
        'Pendaftaran Berhasil',
        'Akun berhasil dibuat',
        isError: false,
      );
      Get.offAllNamed(Routes.bookings);
    } catch (error) {
      final message = ErrorMapper.map(error);
      errorMessage.value = message;
      _showFeedback('Pendaftaran Gagal', message, isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  /// Menghapus sesi user dan kembali ke halaman login.
  Future<void> logout() async {
    isLoading.value = true;
    try {
      await _authService.logout();
    } catch (error) {
      if (_authService.isLoggedIn) {
        _showFeedback('Logout Gagal', ErrorMapper.map(error), isError: true);
        return;
      }
    } finally {
      isLoading.value = false;
    }

    _showFeedback('Berhasil', 'Kamu telah keluar dari akun', isError: false);
    Get.offAllNamed(Routes.login);
  }

  void _showFeedback(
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
