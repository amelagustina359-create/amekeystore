import 'package:amekeystore/models/pesanan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toMap lalu fromMap menghasilkan data yang sama', () {
    final asli = Pesanan(
      id: 'abc',
      nomorPesanan: 'AK-20261207-1234',
      userId: 'uid1',
      emailPembeli: 'a@b.com',
      tanggal: DateTime(2026, 12, 7, 14, 5),
      items: const [
        ItemPesanan(
          produkId: 'cus-hati',
          nama: 'AmeKey Custom Hati',
          kategori: 'Custom',
          harga: 20000,
          jumlah: 2,
          warna: 'Pink',
          bentuk: 'Hati',
        ),
      ],
      total: 40000,
      namaPenerima: 'Amelia',
      noHp: '081234567890',
      alamat: 'Jl. Contoh No. 1, Jambi',
      catatanCustom: 'Nama: Amel',
      jadwal: DateTime(2026, 12, 20),
      status: 'Menunggu',
      metodeBayar: 'Transfer Manual',
      statusBayar: 'Belum Bayar',
    );

    final salinan = Pesanan.fromMap('abc', asli.toMap());

    expect(salinan.nomorPesanan, asli.nomorPesanan);
    expect(salinan.userId, 'uid1');
    expect(salinan.tanggal, asli.tanggal);
    expect(salinan.items.length, 1);
    expect(salinan.items.first.subtotal, 40000);
    expect(salinan.total, 40000);
    expect(salinan.catatanCustom, 'Nama: Amel');
    expect(salinan.jadwal, DateTime(2026, 12, 20));
    expect(salinan.status, 'Menunggu');
    expect(salinan.metodeBayar, 'Transfer Manual');
    expect(salinan.statusBayar, 'Belum Bayar');
  });

  test('pesanan lama tanpa kolom pembayaran dianggap Belum Bayar', () {
    final p = Pesanan.fromMap('x', {'nomorPesanan': 'AK-1'});
    expect(p.statusBayar, 'Belum Bayar');
    expect(p.metodeBayar, 'Transfer Manual');
  });

  test('daftar status berisi lima status', () {
    expect(daftarStatus, [
      'Menunggu',
      'Diproses',
      'Dikirim',
      'Selesai',
      'Dibatalkan',
    ]);
  });
}
