import 'package:flutter_test/flutter_test.dart';
import 'package:pmobile_cpmk04_h1d024060_paket0/main.dart';

void main() {
  testWidgets('Halaman awal aplikasi tampil dengan benar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BookingKonsultasiApp());
    await tester.pumpAndSettle();

    expect(find.text('Booking Konsultasi Dosen'), findsOneWidget);
    expect(find.text('Konsultasi Dosen'), findsOneWidget);
  });
}
