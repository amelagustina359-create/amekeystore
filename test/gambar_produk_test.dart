import 'dart:convert';

import 'package:amekeystore/widgets/gambar_produk.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  testWidgets('sumber kosong menampilkan ikon pengganti', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: GambarProduk(sumber: '')));

    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
  });

  testWidgets('foto unggahan (data URI) ditampilkan sebagai gambar', (
    tester,
  ) async {
    final png = img.encodePng(img.Image(width: 8, height: 8));
    final sumber = 'data:image/png;base64,${base64Encode(png)}';

    await tester.pumpWidget(
      MaterialApp(home: GambarProduk(sumber: sumber, lebar: 40, tinggi: 40)),
    );

    expect(find.byType(Image), findsOneWidget);
  });
}
