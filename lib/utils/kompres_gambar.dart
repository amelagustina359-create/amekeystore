import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Memperkecil foto bukti agar muat di Firestore. Ditulis dengan Dart murni
/// sehingga berjalan sama di Android dan Web.
Uint8List kompresBukti(
  Uint8List data, {
  int lebarMaks = 1024,
  int kualitas = 70,
}) {
  final gambar = img.decodeImage(data);
  if (gambar == null) {
    throw const FormatException('Foto tidak dapat dibaca');
  }
  final hasil =
      gambar.width > lebarMaks
          ? img.copyResize(gambar, width: lebarMaks)
          : gambar;
  return Uint8List.fromList(img.encodeJpg(hasil, quality: kualitas));
}
