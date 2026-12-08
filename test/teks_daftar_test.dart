import 'package:amekeystore/utils/teks_daftar.dart';
import 'package:amekeystore/utils/validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('pisahDaftar', () {
    test('memecah, merapikan, dan membuang duplikat', () {
      expect(pisahDaftar(' Pink, Biru ,, Pink ,Hijau Mint'), [
        'Pink',
        'Biru',
        'Hijau Mint',
      ]);
    });

    test('teks kosong menghasilkan daftar kosong', () {
      expect(pisahDaftar(''), isEmpty);
      expect(pisahDaftar(' , , '), isEmpty);
    });
  });

  group('validasi produk dan toko', () {
    test('harga', () {
      expect(validasiHarga(''), 'Harga wajib diisi');
      expect(validasiHarga('12a'), 'Harga hanya boleh berisi angka');
      expect(validasiHarga('0'), 'Harga harus lebih dari 0');
      expect(validasiHarga('15000'), isNull);
    });

    test('nomor rekening', () {
      expect(validasiNomorRekening(''), 'Nomor rekening wajib diisi');
      expect(validasiNomorRekening('12'), isNotNull);
      expect(validasiNomorRekening('1234567890'), isNull);
    });
  });
}
