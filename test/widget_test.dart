import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodquality/main.dart';

void main() {
  testWidgets('Aplikasi berhasil ditampilkan', (WidgetTester tester) async {
    // Build aplikasi utama
    await tester.pumpWidget(const FoodMonitorApp());

    // Pastikan teks judul muncul
    expect(find.text('Monitoring Kesegaran MBG'), findsOneWidget);

    // Pastikan ada ikon awan
    expect(find.byIcon(Icons.cloud_outlined), findsOneWidget);
  });
}
