import 'dart:typed_data';

import 'package:amekeystore/utils/kompres_gambar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('foto besar diperkecil ke lebar maksimum', () {
    final besar = img.Image(width: 2000, height: 1000);
    final asli = Uint8List.fromList(img.encodePng(besar));

    final hasil = kompresBukti(asli);
    final dekode = img.decodeJpg(hasil);

    expect(dekode, isNotNull);
    expect(dekode!.width, 1024);
    expect(dekode.height, 512);
  });

  test('foto kecil tidak diperbesar', () {
    final kecil = img.Image(width: 300, height: 200);
    final hasil = kompresBukti(Uint8List.fromList(img.encodePng(kecil)));

    expect(img.decodeJpg(hasil)!.width, 300);
  });

  test('data yang bukan gambar ditolak', () {
    expect(
      () => kompresBukti(Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
  });
}
