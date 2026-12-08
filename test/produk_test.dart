import 'dart:convert';
import 'dart:io';

import 'package:amekeystore/models/produk.dart';
import 'package:amekeystore/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatRupiah', () {
    test('memberi titik pemisah ribuan', () {
      expect(formatRupiah(15000), 'Rp15.000');
      expect(formatRupiah(20000), 'Rp20.000');
      expect(formatRupiah(1250000), 'Rp1.250.000');
    });

    test('bilangan kecil tanpa titik', () {
      expect(formatRupiah(0), 'Rp0');
      expect(formatRupiah(500), 'Rp500');
    });
  });

  group('Produk', () {
    final contoh = <String, dynamic>{
      'id': 'std-mint',
      'nama': 'AmeKey Standar Hijau Mint',
      'kategori': 'Standar',
      'harga': 15000,
      'harga_mulai_dari': false,
      'deskripsi': 'Contoh deskripsi',
      'gambar': 'https://contoh.id/gambar.jpg',
      'warna': ['Hijau Mint'],
      'bentuk': <String>[],
    };

    test('fromJson membaca semua kolom', () {
      final p = Produk.fromJson(contoh);
      expect(p.id, 'std-mint');
      expect(p.nama, 'AmeKey Standar Hijau Mint');
      expect(p.kategori, 'Standar');
      expect(p.harga, 15000);
      expect(p.hargaMulaiDari, false);
      expect(p.warna, ['Hijau Mint']);
      expect(p.bentuk, isEmpty);
    });

    test('toJson lalu fromJson menghasilkan data yang sama', () {
      final asli = Produk.fromJson(contoh);
      final salinan = Produk.fromJson(asli.toJson());
      expect(salinan.id, asli.id);
      expect(salinan.nama, asli.nama);
      expect(salinan.harga, asli.harga);
      expect(salinan.warna, asli.warna);
    });

    test('labelHarga produk standar dan custom', () {
      final standar = Produk.fromJson(contoh);
      expect(standar.labelHarga, 'Rp15.000');

      final custom = Produk.fromJson({
        ...contoh,
        'harga': 20000,
        'harga_mulai_dari': true,
      });
      expect(custom.labelHarga, 'Mulai dari Rp20.000');
    });
  });

  group('Data katalog api/products.json', () {
    test('berisi 9 produk dengan harga dan gambar terisi', () {
      final isi =
          jsonDecode(File('api/products.json').readAsStringSync())
              as Map<String, dynamic>;
      final daftar =
          (isi['produk'] as List<dynamic>)
              .map((e) => Produk.fromJson(e as Map<String, dynamic>))
              .toList();

      expect(daftar.length, 9);
      expect(daftar.where((p) => p.kategori == 'Standar').length, 5);
      expect(daftar.where((p) => p.kategori == 'Custom').length, 4);
      for (final p in daftar) {
        expect(p.harga, greaterThan(0));
        expect(p.gambar, startsWith('https://'));
      }
    });
  });
}
