import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/qr_profil.dart';

/// Menyimpan dan mencabut QR Profil di Cloud Firestore.
class QrService {
  QrService._();

  static CollectionReference<Map<String, dynamic>> get _koleksi =>
      FirebaseFirestore.instance.collection('qr_profiles');

  /// QR Profil milik satu pemilik (null bila belum pernah dibuat).
  static Stream<QrProfil?> profilSaya(String uid) {
    return _koleksi.where('ownerId', isEqualTo: uid).limit(1).snapshots().map((
      s,
    ) {
      if (s.docs.isEmpty) return null;
      final dok = s.docs.first;
      return QrProfil.fromMap(dok.id, dok.data());
    });
  }

  /// Mengaktifkan QR. Hanya dipanggil setelah pemilik mencentang persetujuan.
  static Future<void> aktifkan({
    String? id,
    required String uid,
    required String nama,
    required String pesan,
    required String noWa,
  }) {
    final ref = id == null ? _koleksi.doc() : _koleksi.doc(id);
    final data =
        QrProfil(
          id: ref.id,
          ownerId: uid,
          aktif: true,
          persetujuan: true,
          persetujuanPada: DateTime.now(),
          nama: nama,
          pesan: pesan,
          noWa: noWa,
        ).toMap();
    return id == null ? ref.set(data) : ref.update(data);
  }

  /// Mencabut persetujuan: QR nonaktif dan seluruh data pribadi dikosongkan.
  static Future<void> nonaktifkan(String id) {
    return _koleksi.doc(id).update({
      'aktif': false,
      'persetujuan': false,
      'persetujuanPada': null,
      'nama': '',
      'pesan': '',
      'noWa': '',
    });
  }
}
