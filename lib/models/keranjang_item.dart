import 'produk.dart';

/// Satu baris di keranjang: produk + warna + bentuk + jumlah.
class KeranjangItem {
  KeranjangItem({
    required this.produk,
    required this.warna,
    this.bentuk,
    this.jumlah = 1,
  });

  final Produk produk;
  final String warna;
  final String? bentuk;
  int jumlah;

  int get subtotal => produk.harga * jumlah;

  /// Dua baris dianggap sama bila produk, warna, dan bentuknya sama.
  String get kunci => '${produk.id}|$warna|${bentuk ?? ''}';
}
