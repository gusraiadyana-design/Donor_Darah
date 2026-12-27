import 'package:flutter_test/flutter_test.dart';
import 'package:donor_darah/main.dart';

void main() {
  testWidgets('Aplikasi Donor Darah berhasil ditampilkan',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DonorDarahApp());

    expect(find.text('Donor Darah'), findsWidgets);
  });
}
