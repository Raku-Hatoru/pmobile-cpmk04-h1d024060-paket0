/// Konstanta nama route untuk navigasi GetX di seluruh aplikasi.
abstract class Routes {
  static const String login = '/login';
  static const String register = '/register';
  static const String bookings = '/bookings';
  static const String bookingCreate = '/bookings/new';
  static const String bookingDetail = '/bookings/:id';
  static const String bookingEdit = '/bookings/:id/edit';

  static String bookingDetailPath(int id) => '/bookings/$id';
  static String bookingEditPath(int id) => '/bookings/$id/edit';
}
