import 'package:amekeystore/models/keranjang_item.dart';
import 'package:amekeystore/models/produk.dart';
import 'package:amekeystore/providers/keranjang_provider.dart';
import 'package:flutter_test/flutter_test.dart';

Produk _produk(String id, String kategori, int harga) {
  return Produk(
    id: id,
    nama: 'Produk $id',
    kategori: kategori,
    harga: harga,
    hargaMulaiDari: kategori == 'Custom',
    deskripsi: '',
    gambar: 'https://contoh.id/$id.jpg',
    warna: const ['Pink'],
    bentuk: const [],
  );
}

void main() {
  test('item yang sama digabung dan total dihitung benar', () {
    final k = KeranjangProvider();
    final p = _produk('std-pink', 'Standar', 15000);
    k.tambah(KeranjangItem(produk: p, warna: 'Pink'));
    k.tambah(KeranjangItem(produk: p, warna: 'Pink', jumlah: 2));

    expect(k.items.length, 1);
    expect(k.jumlahItem, 3);
    expect(k.total, 45000);
    expect(k.adaCustom, false);
  });

  test('warna berbeda menjadi baris berbeda, custom terdeteksi', () {
    final k = KeranjangProvider();
    final p = _produk('cus-hati', 'Custom', 20000);
    k.tambah(KeranjangItem(produk: p, warna: 'Pink', bentuk: 'Hati'));
    k.tambah(KeranjangItem(produk: p, warna: 'Biru', bentuk: 'Hati'));

    expect(k.items.length, 2);
    expect(k.adaCustom, true);
    expect(k.total, 40000);
  });

  test('ubah jumlah ke nol menghapus item, kosongkan mengosongkan', () {
    final k = KeranjangProvider();
    final p = _produk('std-mint', 'Standar', 15000);
    final item = KeranjangItem(produk: p, warna: 'Hijau Mint');
    k.tambah(item);
    k.ubahJumlah(item, 0);
    expect(k.kosong, true);

    k.tambah(KeranjangItem(produk: p, warna: 'Hijau Mint'));
    k.kosongkan();
    expect(k.kosong, true);
  });
}
