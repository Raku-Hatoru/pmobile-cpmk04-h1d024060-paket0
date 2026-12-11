/// Konstanta nama route untuk navigasi GetX di seluruh aplikasi.
abstract class Routes {
  static const String login = '/login';
  static const String register = '/register';
  static const String bookings = '/bookings';
  static const String bookingDetail = '/bookings/:id';

  static String bookingDetailPath(int id) => '/bookings/$id';
}
