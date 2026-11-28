import 'package:flutter_test/flutter_test.dart';
import 'package:tes_akhir_11_707012530002/main.dart';

void main() {
  testWidgets('Aplikasi Transjakarta tampil', (WidgetTester tester) async {
    await tester.pumpWidget(const TransjakartaApp());
    expect(find.text('Layanan Penumpang'), findsOneWidget);
  });
}