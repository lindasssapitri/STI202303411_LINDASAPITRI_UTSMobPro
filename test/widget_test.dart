// lib/test/widget_test.dart (Ganti isinya)
import 'package:flutter_test/flutter_test.dart';
import 'package:sti202303411_lindasapitri_uts_mobpro/main.dart';// Sesuaikan import jika berbeda

void main() {
  testWidgets('Cek judul utama aplikasi', (WidgetTester tester) async {
    // Build aplikasi Anda
    await tester.pumpWidget(const PersonalJournalApp());

    // Verifikasi bahwa widget dengan teks 'Personal Journal' ada
    expect(find.text('Personal Journal'), findsOneWidget);
  });
}