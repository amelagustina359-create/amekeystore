import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pengaturan_toko.dart';

/// Rekening dan WhatsApp toko, disimpan di Firestore agar admin dapat
/// mengubahnya langsung dari aplikasi.
class TokoService {
  TokoService._();

  static DocumentReference<Map<String, dynamic>> get _dokumen =>
      FirebaseFirestore.instance.collection('pengaturan').doc('toko');

  static Stream<PengaturanToko> pantau() {
    return _dokumen.snapshots().map((s) => PengaturanToko.fromMap(s.data()));
  }

  static Future<PengaturanToko> ambil() async {
    try {
      final dok = await _dokumen.get();
      return PengaturanToko.fromMap(dok.data());
    } catch (_) {
      return PengaturanToko.bawaan();
    }
  }

  static Future<void> simpan(PengaturanToko pengaturan) {
    return _dokumen.set(pengaturan.toMap());
  }
}
