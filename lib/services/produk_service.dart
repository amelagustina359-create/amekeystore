import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/produk.dart';

/// Katalog awal (Tahap 1) yang ikut terpasang di dalam aplikasi.
const String berkasKatalogAwal = 'api/products.json';

/// Katalog produk di Cloud Firestore (koleksi `products`), dikelola admin.
class ProdukService {
  ProdukService._();

  static CollectionReference<Map<String, dynamic>> get _koleksi =>
      FirebaseFirestore.instance.collection('products');

  /// Seluruh produk, diperbarui otomatis saat admin mengubah katalog.
  static Stream<List<Produk>> pantauSemua() {
    return _koleksi.snapshots().map((s) {
      final daftar = <Produk>[];
      for (final dok in s.docs) {
        try {
          daftar.add(Produk.fromJson({...dok.data(), 'id': dok.id}));
        } catch (_) {
          // Dokumen yang formatnya rusak dilewati agar katalog tetap tampil.
        }
      }
      daftar.sort((a, b) {
        final kategori = b.kategori.compareTo(a.kategori);
        return kategori != 0 ? kategori : a.nama.compareTo(b.nama);
      });
      return daftar;
    });
  }

  /// ID baru untuk produk yang akan ditambahkan.
  static String idBaru() => _koleksi.doc().id;

  /// Menambah produk baru atau memperbarui produk dengan ID yang sama.
  static Future<void> simpan(Produk produk) {
    return _koleksi.doc(produk.id).set(produk.toJson());
  }

  static Future<void> hapus(String id) => _koleksi.doc(id).delete();

  /// Menyalin katalog awal bawaan aplikasi ke Firestore (tanpa internet ke
  /// GitHub). Produk dengan ID yang sama ditimpa. Mengembalikan jumlah produk.
  static Future<int> imporDariKatalogGithub() async {
    final teks = await rootBundle.loadString(berkasKatalogAwal);
    final data = jsonDecode(teks) as Map<String, dynamic>;
    final daftar =
        (data['produk'] as List<dynamic>)
            .map((e) => Produk.fromJson(e as Map<String, dynamic>))
            .toList();
    final batch = FirebaseFirestore.instance.batch();
    for (final produk in daftar) {
      batch.set(_koleksi.doc(produk.id), produk.toJson());
    }
    await batch.commit();
    return daftar.length;
  }
}
