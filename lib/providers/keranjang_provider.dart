import 'package:flutter/foundation.dart';

import '../models/keranjang_item.dart';

/// Keranjang belanja. Disimpan di memori selama aplikasi berjalan;
/// yang disimpan permanen hanyalah pesanan yang sudah di-checkout.
class KeranjangProvider extends ChangeNotifier {
  final List<KeranjangItem> _items = [];

  List<KeranjangItem> get items => List.unmodifiable(_items);
  bool get kosong => _items.isEmpty;
  int get jumlahItem => _items.fold(0, (jml, e) => jml + e.jumlah);
  int get total => _items.fold(0, (jml, e) => jml + e.subtotal);
  bool get adaCustom => _items.any((e) => e.produk.kategori == 'Custom');

  void tambah(KeranjangItem item) {
    final indeks = _items.indexWhere((e) => e.kunci == item.kunci);
    if (indeks >= 0) {
      _items[indeks].jumlah += item.jumlah;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void ubahJumlah(KeranjangItem item, int jumlah) {
    if (jumlah <= 0) {
      hapus(item);
      return;
    }
    item.jumlah = jumlah;
    notifyListeners();
  }

  void hapus(KeranjangItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void kosongkan() {
    _items.clear();
    notifyListeners();
  }
}

/// Satu keranjang untuk seluruh aplikasi.
final KeranjangProvider keranjang = KeranjangProvider();
