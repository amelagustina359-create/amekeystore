import 'package:cloud_firestore/cloud_firestore.dart';

import 'keranjang_item.dart';

/// Urutan status pesanan yang dapat dipilih admin.
const List<String> daftarStatus = [
  'Menunggu',
  'Diproses',
  'Dikirim',
  'Selesai',
  'Dibatalkan',
];

/// Status pembayaran transfer manual.
const List<String> daftarStatusBayar = [
  'Belum Bayar',
  'Menunggu Verifikasi',
  'Terverifikasi',
  'Ditolak',
];

/// Satu produk di dalam pesanan (disalin saat checkout agar riwayat tetap utuh
/// walaupun katalog berubah).
class ItemPesanan {
  const ItemPesanan({
    required this.produkId,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.jumlah,
    required this.warna,
    required this.bentuk,
  });

  factory ItemPesanan.dariKeranjang(KeranjangItem item) {
    return ItemPesanan(
      produkId: item.produk.id,
      nama: item.produk.nama,
      kategori: item.produk.kategori,
      harga: item.produk.harga,
      jumlah: item.jumlah,
      warna: item.warna,
      bentuk: item.bentuk ?? '',
    );
  }

  factory ItemPesanan.fromMap(Map<String, dynamic> map) {
    return ItemPesanan(
      produkId: map['produkId'] as String? ?? '',
      nama: map['nama'] as String? ?? '',
      kategori: map['kategori'] as String? ?? '',
      harga: (map['harga'] as num? ?? 0).toInt(),
      jumlah: (map['jumlah'] as num? ?? 1).toInt(),
      warna: map['warna'] as String? ?? '',
      bentuk: map['bentuk'] as String? ?? '',
    );
  }

  final String produkId;
  final String nama;
  final String kategori;
  final int harga;
  final int jumlah;
  final String warna;
  final String bentuk;

  int get subtotal => harga * jumlah;

  Map<String, dynamic> toMap() {
    return {
      'produkId': produkId,
      'nama': nama,
      'kategori': kategori,
      'harga': harga,
      'jumlah': jumlah,
      'warna': warna,
      'bentuk': bentuk,
    };
  }
}

/// Satu transaksi/pesanan yang disimpan di Cloud Firestore (koleksi `orders`).
class Pesanan {
  const Pesanan({
    required this.id,
    required this.nomorPesanan,
    required this.userId,
    required this.emailPembeli,
    required this.tanggal,
    required this.items,
    required this.total,
    required this.namaPenerima,
    required this.noHp,
    required this.alamat,
    required this.catatanCustom,
    required this.jadwal,
    required this.status,
    required this.metodeBayar,
    required this.statusBayar,
  });

  factory Pesanan.fromMap(String id, Map<String, dynamic> map) {
    final daftarItem =
        (map['items'] as List<dynamic>? ?? <dynamic>[])
            .map((e) => ItemPesanan.fromMap(e as Map<String, dynamic>))
            .toList();
    return Pesanan(
      id: id,
      nomorPesanan: map['nomorPesanan'] as String? ?? id,
      userId: map['userId'] as String? ?? '',
      emailPembeli: map['emailPembeli'] as String? ?? '',
      tanggal: (map['tanggal'] as Timestamp?)?.toDate() ?? DateTime.now(),
      items: daftarItem,
      total: (map['total'] as num? ?? 0).toInt(),
      namaPenerima: map['namaPenerima'] as String? ?? '',
      noHp: map['noHp'] as String? ?? '',
      alamat: map['alamat'] as String? ?? '',
      catatanCustom: map['catatanCustom'] as String? ?? '',
      jadwal: (map['jadwal'] as Timestamp?)?.toDate(),
      status: map['status'] as String? ?? 'Menunggu',
      metodeBayar: map['metodeBayar'] as String? ?? 'Transfer Manual',
      statusBayar: map['statusBayar'] as String? ?? 'Belum Bayar',
    );
  }

  final String id;
  final String nomorPesanan;
  final String userId;
  final String emailPembeli;
  final DateTime tanggal;
  final List<ItemPesanan> items;
  final int total;
  final String namaPenerima;
  final String noHp;
  final String alamat;
  final String catatanCustom;
  final DateTime? jadwal;
  final String status;
  final String metodeBayar;
  final String statusBayar;

  Map<String, dynamic> toMap() {
    final tglJadwal = jadwal;
    return {
      'nomorPesanan': nomorPesanan,
      'userId': userId,
      'emailPembeli': emailPembeli,
      'tanggal': Timestamp.fromDate(tanggal),
      'items': items.map((e) => e.toMap()).toList(),
      'total': total,
      'namaPenerima': namaPenerima,
      'noHp': noHp,
      'alamat': alamat,
      'catatanCustom': catatanCustom,
      'jadwal': tglJadwal == null ? null : Timestamp.fromDate(tglJadwal),
      'status': status,
      'metodeBayar': metodeBayar,
      'statusBayar': statusBayar,
    };
  }
}
