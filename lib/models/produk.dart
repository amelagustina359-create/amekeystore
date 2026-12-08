import '../utils/format.dart';

/// Model data satu produk AmeKey.
///
/// Dibuat dari JSON REST API lewat [Produk.fromJson] dan dapat diubah
/// kembali menjadi JSON lewat [toJson].
class Produk {
  const Produk({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.hargaMulaiDari,
    required this.deskripsi,
    required this.gambar,
    required this.warna,
    required this.bentuk,
  });

  final String id;
  final String nama;

  /// 'Standar' atau 'Custom'.
  final String kategori;

  /// Harga dalam rupiah.
  final int harga;

  /// True bila harga berbunyi "Mulai dari" (produk custom).
  final bool hargaMulaiDari;
  final String deskripsi;

  /// Alamat gambar produk.
  final String gambar;

  /// Pilihan warna yang tersedia.
  final List<String> warna;

  /// Pilihan bentuk (kosong bila tidak ada).
  final List<String> bentuk;

  factory Produk.fromJson(Map<String, dynamic> json) {
    return Produk(
      id: json['id'] as String,
      nama: json['nama'] as String,
      kategori: json['kategori'] as String,
      harga: (json['harga'] as num).toInt(),
      hargaMulaiDari: json['harga_mulai_dari'] as bool? ?? false,
      deskripsi: json['deskripsi'] as String? ?? '',
      gambar: json['gambar'] as String? ?? '',
      warna: List<String>.from(json['warna'] as List<dynamic>? ?? <dynamic>[]),
      bentuk: List<String>.from(
        json['bentuk'] as List<dynamic>? ?? <dynamic>[],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'kategori': kategori,
      'harga': harga,
      'harga_mulai_dari': hargaMulaiDari,
      'deskripsi': deskripsi,
      'gambar': gambar,
      'warna': warna,
      'bentuk': bentuk,
    };
  }

  /// Teks harga untuk ditampilkan, misalnya "Rp15.000" atau "Mulai dari Rp20.000".
  String get labelHarga {
    final teks = formatRupiah(harga);
    return hargaMulaiDari ? 'Mulai dari $teks' : teks;
  }
}
