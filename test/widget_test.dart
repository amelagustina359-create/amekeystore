import 'package:amekeystore/main.dart';
import 'package:amekeystore/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Halaman login menampilkan nama AmeKey Store', (tester) async {
    await tester.pumpWidget(const AmekeyApp(home: LoginScreen()));

    expect(find.text('AmeKey Store'), findsOneWidget);
    expect(find.text('Terhubung, Ditemukan, Kembali.'), findsOneWidget);
  });

  testWidgets('Login dengan kolom kosong menampilkan pesan kesalahan', (
    tester,
  ) async {
    await tester.pumpWidget(const AmekeyApp(home: LoginScreen()));

    final tombol = find.widgetWithText(FilledButton, 'Masuk');
    await tester.ensureVisible(tombol);
    await tester.tap(tombol);
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
  });

  testWidgets('Beralih ke mode daftar menampilkan kolom nama', (tester) async {
    await tester.pumpWidget(const AmekeyApp(home: LoginScreen()));

    final beralih = find.text('Belum punya akun? Daftar');
    await tester.ensureVisible(beralih);
    await tester.tap(beralih);
    await tester.pump();

    expect(find.text('Nama lengkap'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Daftar Sekarang'),
      findsOneWidget,
    );
  });
}
