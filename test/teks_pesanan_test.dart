import 'package:amekeystore/models/pesanan.dart';
import 'package:amekeystore/utils/teks_pesanan.dart';
import 'package:flutter_test/flutter_test.dart';

Pesanan _contoh({String catatan = ''}) {
  return Pesanan(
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
    catatanCustom: catatan,
    jadwal: null,
    status: 'Menunggu',
    metodeBayar: 'Transfer Manual',
    statusBayar: 'Belum Bayar',
  );
}

void main() {
  test('normalisasiNomor mengubah 08 menjadi 628', () {
    expect(normalisasiNomor('081234567890'), '6281234567890');
    expect(normalisasiNomor('6281234567890'), '6281234567890');
    expect(normalisasiNomor('0812-3456 7890'), '6281234567890');
  });

  test('teks WhatsApp memuat detail pesanan', () {
    final teks = teksPesananWa(_contoh(catatan: 'Nama: Amel'));

    expect(teks, contains('AK-20261207-1234'));
    expect(teks, contains('2x AmeKey Custom Hati (Pink, Hati)'));
    expect(teks, contains('Rp40.000'));
    expect(teks, contains('Transfer Manual (Belum Bayar)'));
    expect(teks, contains('Amelia / 081234567890'));
    expect(teks, contains('Catatan custom: Nama: Amel'));
  });

  test('teks WhatsApp tanpa catatan tidak memuat baris catatan', () {
    expect(teksPesananWa(_contoh()), isNot(contains('Catatan custom')));
  });
}
