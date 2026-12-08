import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pesanan.dart';

/// Referensi dokumen pesanan.
typedef DocumentReferencePesanan = DocumentReference<Map<String, dynamic>>;

/// Penyimpanan permanen transaksi di Cloud Firestore (koleksi `orders`).
///
/// Firestore menyimpan salinan data di perangkat, sehingga riwayat tetap
/// tampil setelah aplikasi ditutup dan dibuka kembali.
class PesananService {
  PesananService._();

  static CollectionReference<Map<String, dynamic>> get _koleksi =>
      FirebaseFirestore.instance.collection('orders');

  /// Dokumen baru dengan ID otomatis (dibuat dulu agar nomor pesanan konsisten).
  static DocumentReferencePesanan dokumenBaru() => _koleksi.doc();

  static Future<void> simpan(DocumentReferencePesanan ref, Pesanan pesanan) {
    return ref.set(pesanan.toMap());
  }

  /// Riwayat milik satu pembeli saja.
  static Stream<List<Pesanan>> riwayatSaya(String uid) {
    return _koleksi
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map(_ubahKeDaftar);
  }

  /// Seluruh transaksi (hanya untuk admin).
  static Stream<List<Pesanan>> semua() {
    return _koleksi.snapshots().map(_ubahKeDaftar);
  }

  /// Memantau satu pesanan (null bila belum ada).
  static Stream<Pesanan?> pantau(String id) {
    return _koleksi.doc(id).snapshots().map((s) {
      final data = s.data();
      return data == null ? null : Pesanan.fromMap(s.id, data);
    });
  }

  /// Dipakai admin untuk verifikasi atau menolak pembayaran.
  static Future<void> ubahStatusBayar(String id, String statusBayar) {
    return _koleksi.doc(id).update({'statusBayar': statusBayar});
  }

  static Future<void> ubahStatus(String id, String status) {
    return _koleksi.doc(id).update({'status': status});
  }

  static List<Pesanan> _ubahKeDaftar(QuerySnapshot<Map<String, dynamic>> s) {
    final daftar = s.docs.map((d) => Pesanan.fromMap(d.id, d.data())).toList();
    daftar.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return daftar;
  }
}
