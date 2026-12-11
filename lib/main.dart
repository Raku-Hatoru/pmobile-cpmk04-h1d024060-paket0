import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/routes/app_pages.dart';
import 'app/services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  // Memuat variabel lingkungan dari .env (isOptional agar tetap berjalan saat kredensial belum diisi).
  await dotenv.load(fileName: '.env', isOptional: true);

  final supabaseUrl = dotenv.maybeGet('SUPABASE_URL')?.trim() ?? '';
  final supabaseAnonKey = dotenv.maybeGet('SUPABASE_ANON_KEY')?.trim() ?? '';

  var supabaseReady = false;
  // Inisialisasi Supabase dilakukan setelah URL dan anon key tersedia di .env.
  if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
    );
    supabaseReady = true;
  }

  // Daftarkan AuthService permanen agar status sesi selalu tersedia bagi middleware dan controller.
  Get.put<AuthService>(
    AuthService(isSupabaseReady: supabaseReady),
    permanent: true,
  );

  runApp(const BookingKonsultasiApp());
}

/// Root widget aplikasi berbasis GetX.
class BookingKonsultasiApp extends StatelessWidget {
  const BookingKonsultasiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Booking Konsultasi Dosen',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
        ),
      ),
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
    );
  }
}
