import 'package:flutter_test/flutter_test.dart';
import 'package:template_pekan_11/main.dart';

void main() {
  testWidgets('Menampilkan beranda Bel Sekolah Digital', (WidgetTester tester) async {
    await tester.pumpWidget(BelSekolahApp());
    expect(find.text('Bel Sekolah Digital'), findsOneWidget);
  });
}
