import 'package:cloud_firestore/cloud_firestore.dart';

/// Data QR Profil satu pemilik (koleksi `qr_profiles`).
///
/// Dokumen ini dapat dibaca publik lewat QR, sehingga hanya berisi data yang
/// pemilik izinkan. Alamat dan data akun tidak pernah disimpan di sini.
class QrProfil {
  const QrProfil({
    required this.id,
    required this.ownerId,
    required this.aktif,
    required this.persetujuan,
    required this.persetujuanPada,
    required this.nama,
    required this.pesan,
    required this.noWa,
  });

  factory QrProfil.fromMap(String id, Map<String, dynamic> map) {
    return QrProfil(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      aktif: map['aktif'] as bool? ?? false,
      persetujuan: map['persetujuan'] as bool? ?? false,
      persetujuanPada: (map['persetujuanPada'] as Timestamp?)?.toDate(),
      nama: map['nama'] as String? ?? '',
      pesan: map['pesan'] as String? ?? '',
      noWa: map['noWa'] as String? ?? '',
    );
  }

  final String id;
  final String ownerId;

  /// QR hanya menampilkan data bila true.
  final bool aktif;

  /// Pemilik sudah menyetujui data ditampilkan lewat QR.
  final bool persetujuan;
  final DateTime? persetujuanPada;
  final String nama;
  final String pesan;
  final String noWa;

  Map<String, dynamic> toMap() {
    final waktu = persetujuanPada;
    return {
      'ownerId': ownerId,
      'aktif': aktif,
      'persetujuan': persetujuan,
      'persetujuanPada': waktu == null ? null : Timestamp.fromDate(waktu),
      'nama': nama,
      'pesan': pesan,
      'noWa': noWa,
    };
  }
}
