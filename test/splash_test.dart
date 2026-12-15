import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:classic_car_catalog/features/splash/splash_screen.dart';

void main() {
  testWidgets('splash tampil dulu lalu berganti ke child', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: SplashGate(child: Text('HOME')),
    ));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('HOME'), findsNothing);

    // Animasi 2.6s + hold 0.5s, dimajukan bertahap karena timer hold baru
    // terdaftar setelah animasi selesai.
    for (var i = 0; i < 60 && find.text('HOME').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Awal transisi: aplikasi masih di luar layar sebelah kanan.
    expect(tester.getTopLeft(find.text('HOME')).dx, greaterThan(400));
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });
}
